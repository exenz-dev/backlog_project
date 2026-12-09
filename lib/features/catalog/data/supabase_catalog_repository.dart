import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import '../domain/catalog_repository.dart';
import '../domain/catalog_search_result.dart';
import '../domain/content_filters.dart';
import '../domain/game.dart';
import '../domain/platform_filter.dart';

class SupabaseCatalogRepository implements CatalogRepository {
  const SupabaseCatalogRepository(this._client);

  final SupabaseClient _client;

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
      return CatalogSearchResult(
        games: deduplicated,
        isStaleCache: data['stale'] == true,
        hasMore: data['hasMore'] == true,
        nextOffset: offset + deduplicated.length,
      );
    } on AppFailure {
      rethrow;
    } catch (error) {
      throw mapCatalogException(error);
    }
  }

  @override
  Future<Game> getGameById(int igdbId, {bool forceRefresh = false}) async {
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
        return Game.fromMap(rawGame);
      }
      if (rawGame is Map) {
        return Game.fromMap(Map<String, dynamic>.from(rawGame));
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
