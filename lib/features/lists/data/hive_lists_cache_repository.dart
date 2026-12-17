import 'dart:convert';

import 'package:hive_ce/hive_ce.dart';

import '../domain/game_list.dart';
import '../domain/local_lists_cache_repository.dart';

/// Implementación de caché local de listas con Hive CE (RNF-05).
class HiveListsCacheRepository implements LocalListsCacheRepository {
  const HiveListsCacheRepository(this._box);

  final Box<String> _box;

  String _keyForUser(String userId) => 'user_lists_$userId';

  @override
  Future<LibrarySnapshot?> loadCachedLists(String userId) async {
    final raw = _box.get(_keyForUser(userId));
    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      final rawLists = decoded['lists'];
      if (rawLists is! List) {
        return null;
      }

      final parsed = <UserGameList>[];
      for (final item in rawLists) {
        if (item is Map<String, dynamic>) {
          parsed.add(UserGameList.fromJson(item));
        } else if (item is Map) {
          parsed.add(UserGameList.fromJson(Map<String, dynamic>.from(item)));
        }
      }

      final cachedAtStr = decoded['cached_at'] as String?;
      final cachedAt = cachedAtStr != null
          ? DateTime.tryParse(cachedAtStr)
          : null;

      return LibrarySnapshot(
        lists: List<UserGameList>.unmodifiable(parsed),
        isFromOfflineCache: true,
        cachedAt: cachedAt,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveCachedLists(String userId, List<UserGameList> lists) async {
    final payload = <String, dynamic>{
      'cached_at': DateTime.now().toUtc().toIso8601String(),
      'lists': lists.map((UserGameList list) => list.toJson()).toList(),
    };
    await _box.put(_keyForUser(userId), jsonEncode(payload));
  }

  @override
  Future<void> clearCacheForUser(String userId) async {
    await _box.delete(_keyForUser(userId));
  }
}

/// Caché en memoria usada cuando no hay caja persistente inicializada (tests).
class InMemoryListsCacheRepository implements LocalListsCacheRepository {
  final Map<String, LibrarySnapshot> _store = <String, LibrarySnapshot>{};

  @override
  Future<LibrarySnapshot?> loadCachedLists(String userId) async {
    return _store[userId];
  }

  @override
  Future<void> saveCachedLists(String userId, List<UserGameList> lists) async {
    _store[userId] = LibrarySnapshot(
      lists: List<UserGameList>.unmodifiable(lists),
      isFromOfflineCache: true,
      cachedAt: DateTime.now().toUtc(),
    );
  }

  @override
  Future<void> clearCacheForUser(String userId) async {
    _store.remove(userId);
  }
}
