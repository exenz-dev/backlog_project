import 'catalog_search_result.dart';
import 'content_filters.dart';
import 'game.dart';
import 'platform_filter.dart';

abstract interface class CatalogRepository {
  Future<CatalogSearchResult> searchGames({
    required String query,
    Set<CatalogPlatformFilter> platforms = const <CatalogPlatformFilter>{},
    CatalogContentFilters contentFilters = CatalogContentFilters.defaults,
    int limit = 20,
    int offset = 0,
  });

  Future<Game> getGameById(int igdbId, {bool forceRefresh = false});
}
