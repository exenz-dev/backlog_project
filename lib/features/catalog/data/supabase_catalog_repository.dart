import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import '../domain/catalog_repository.dart';
import '../domain/catalog_search_result.dart';
import '../domain/content_filters.dart';
import '../domain/game.dart';
import '../domain/platform_filter.dart';

class _TimedCacheEntry<V> {
  const _TimedCacheEntry({required this.value, required this.expiresAt});

  final V value;
  final DateTime expiresAt;

  bool isExpired(DateTime now) => now.isAfter(expiresAt);
}

/// Caché en memoria LRU + TTL para evitar llamadas repetidas a Edge Functions
/// al reabrir fichas o alternar búsquedas recientes (0 ms en acierto).
class _MemoryLruCache<K, V> {
  _MemoryLruCache({
    required this.maxEntries,
    required this.ttl,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final int maxEntries;
  final Duration ttl;
  final DateTime Function() _clock;
  final LinkedHashMap<K, _TimedCacheEntry<V>> _store =
      LinkedHashMap<K, _TimedCacheEntry<V>>();

  V? get(K key) {
    final entry = _store.remove(key);
    if (entry == null) {
      return null;
    }
    if (entry.isExpired(_clock())) {
      return null;
    }
    // Promover a más reciente (LRU).
    _store[key] = entry;
    return entry.value;
  }

  void put(K key, V value) {
    _store.remove(key);
    _store[key] = _TimedCacheEntry<V>(
      value: value,
      expiresAt: _clock().add(ttl),
    );
    while (_store.length > maxEntries) {
      _store.remove(_store.keys.first);
    }
  }
}

class SupabaseCatalogRepository implements CatalogRepository {
  SupabaseCatalogRepository(
    this._client, {
    Duration searchCacheTtl = const Duration(minutes: 5),
    Duration detailCacheTtl = const Duration(minutes: 10),
  }) : _searchCache = _MemoryLruCache<String, CatalogSearchResult>(
         maxEntries: 40,
         ttl: searchCacheTtl,
       ),
       _detailCache = _MemoryLruCache<int, Game>(
         maxEntries: 60,
         ttl: detailCacheTtl,
       );

  final SupabaseClient _client;
  final _MemoryLruCache<String, CatalogSearchResult> _searchCache;
  final _MemoryLruCache<int, Game> _detailCache;

  String _searchCacheKey({
    required String query,
    required Set<CatalogPlatformFilter> platforms,
    required CatalogContentFilters contentFilters,
    required int limit,
    required int offset,
  }) {
    final sortedPlatforms = platforms.map((p) => p.apiKey).toList()..sort();
    return '${query.toLowerCase()}|${sortedPlatforms.join(',')}|'
        '${contentFilters.includeDlcs ? 1 : 0}'
        '${contentFilters.includeMods ? 1 : 0}'
        '${contentFilters.includeFangames ? 1 : 0}|$limit|$offset';
  }

  @override
  Future<CatalogSearchResult> searchGames({
    required String query,
    Set<CatalogPlatformFilter> platforms = const <CatalogPlatformFilter>{},
    CatalogContentFilters contentFilters = CatalogContentFilters.defaults,
    int limit = 20,
    int offset = 0,
  }) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty && platforms.isEmpty) {
      return const CatalogSearchResult(games: <Game>[]);
    }

    final cacheKey = _searchCacheKey(
      query: trimmedQuery,
      platforms: platforms,
      contentFilters: contentFilters,
      limit: limit,
      offset: offset,
    );
    final cached = _searchCache.get(cacheKey);
    if (cached != null) {
      return cached;
    }

    try {
      final response = await _client.functions.invoke(
        'igdb-search',
        method: HttpMethod.post,
        body: <String, dynamic>{
          'query': trimmedQuery,
          'platforms': platforms
              .map((CatalogPlatformFilter filter) => filter.apiKey)
              .toList(),
          'includeDlcs': contentFilters.includeDlcs,
          'includeMods': contentFilters.includeMods,
          'includeFangames': contentFilters.includeFangames,
          'limit': limit,
          'offset': offset,
        },
      );

      final data = _asMap(response.data);
      if (response.status < 200 || response.status >= 300) {
        throw _mapStatusFailure(response.status, data['error'] as String?);
      }

      final rawGames = data['games'];
      final parsedGames = <Game>[];
      if (rawGames is List) {
        for (final item in rawGames) {
          if (item is Map<String, dynamic>) {
            parsedGames.add(Game.fromMap(item));
          } else if (item is Map) {
            parsedGames.add(Game.fromMap(Map<String, dynamic>.from(item)));
          }
        }
      }

      final deduplicated = deduplicateGamesById(parsedGames);
      final result = CatalogSearchResult(
        games: deduplicated,
        isStaleCache: data['stale'] == true,
        hasMore: data['hasMore'] == true,
        nextOffset: offset + deduplicated.length,
      );
      if (!result.isStaleCache) {
        _searchCache.put(cacheKey, result);
      }
      return result;
    } on AppFailure {
      rethrow;
    } catch (error) {
      throw mapCatalogException(error);
    }
  }

  @override
  Future<Game> getGameById(int igdbId, {bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final cached = _detailCache.get(igdbId);
      if (cached != null) {
        return cached;
      }
    }

    try {
      final response = await _client.functions.invoke(
        'igdb-game',
        method: HttpMethod.post,
        body: <String, dynamic>{
          'igdbId': igdbId,
          'forceRefresh': forceRefresh,
        },
      );

      final data = _asMap(response.data);
      if (response.status < 200 || response.status >= 300) {
        throw _mapStatusFailure(response.status, data['error'] as String?);
      }

      final rawGame = data['game'];
      if (rawGame is Map<String, dynamic>) {
        final parsed = Game.fromMap(rawGame);
        _detailCache.put(igdbId, parsed);
        return parsed;
      }
      if (rawGame is Map) {
        final parsed = Game.fromMap(Map<String, dynamic>.from(rawGame));
        _detailCache.put(igdbId, parsed);
        return parsed;
      }

      throw const CatalogFailure(code: CatalogFailureCode.notFound);
    } on AppFailure {
      rethrow;
    } catch (error) {
      throw mapCatalogException(error);
    }
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return const <String, dynamic>{};
  }
}

AppFailure _mapStatusFailure(int status, String? errorCode) {
  final normalized = (errorCode ?? '').toLowerCase();
  if (status == 503 || normalized == 'igdb_not_configured') {
    return const CatalogFailure(code: CatalogFailureCode.serviceNotConfigured);
  }
  if (status == 502 || normalized == 'igdb_unavailable') {
    return const CatalogFailure(code: CatalogFailureCode.serviceUnavailable);
  }
  if (status == 404 || normalized == 'game_not_found') {
    return const CatalogFailure(code: CatalogFailureCode.notFound);
  }
  return CatalogFailure(
    code: CatalogFailureCode.unknown,
    message: errorCode ?? 'HTTP $status',
  );
}

AppFailure mapCatalogException(Object error) {
  if (error is AppFailure) {
    return error;
  }
  if (error is SocketException ||
      error is TimeoutException ||
      error.runtimeType.toString().contains('ClientException')) {
    return NetworkFailure(message: error.toString(), cause: error);
  }
  if (error is FunctionException) {
    String? errorCode;
    final details = error.details;
    if (details is Map) {
      errorCode = details['error']?.toString();
    }
    return _mapStatusFailure(error.status, errorCode);
  }
  return CatalogFailure(
    code: CatalogFailureCode.unknown,
    message: error.toString(),
    cause: error,
  );
}
