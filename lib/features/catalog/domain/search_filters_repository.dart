import 'content_filters.dart';

abstract interface class SearchFiltersRepository {
  CatalogContentFilters loadContentFilters();

  Future<void> saveContentFilters(CatalogContentFilters filters);
}
