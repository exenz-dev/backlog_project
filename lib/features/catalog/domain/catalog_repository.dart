import 'catalog_search_result.dart';
import 'game.dart';
import 'platform_filter.dart';

abstract interface class CatalogRepository {
  Future<CatalogSearchResult> searchGames({
    required String query,
    Set<CatalogPlatformFilter> platforms = const <CatalogPlatformFilter>{},
    int limit = 20,
    int offset = 0,
  });

  Future<Game> getGameById(int igdbId, {bool forceRefresh = false});
}
