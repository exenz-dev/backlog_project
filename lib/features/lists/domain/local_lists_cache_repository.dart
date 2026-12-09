import 'game_list.dart';

/// Caché local para consultar las listas propias sin internet (RNF-05).
abstract interface class LocalListsCacheRepository {
  Future<LibrarySnapshot?> loadCachedLists(String userId);

  Future<void> saveCachedLists(String userId, List<UserGameList> lists);

  Future<void> clearCacheForUser(String userId);
}
