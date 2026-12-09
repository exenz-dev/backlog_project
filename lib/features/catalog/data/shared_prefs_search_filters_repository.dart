import 'package:shared_preferences/shared_preferences.dart';

import '../domain/content_filters.dart';
import '../domain/search_filters_repository.dart';

class SharedPrefsSearchFiltersRepository implements SearchFiltersRepository {
  const SharedPrefsSearchFiltersRepository(this._preferences);

  static const String _includeDlcsKey = 'catalog_filter_include_dlcs';
  static const String _includeModsKey = 'catalog_filter_include_mods';
  static const String _includeFangamesKey = 'catalog_filter_include_fangames';

  final SharedPreferences _preferences;

  @override
  CatalogContentFilters loadContentFilters() {
    return CatalogContentFilters(
      includeDlcs:
          _preferences.getBool(_includeDlcsKey) ??
          CatalogContentFilters.defaults.includeDlcs,
      includeMods:
          _preferences.getBool(_includeModsKey) ??
          CatalogContentFilters.defaults.includeMods,
      includeFangames:
          _preferences.getBool(_includeFangamesKey) ??
          CatalogContentFilters.defaults.includeFangames,
    );
  }

  @override
  Future<void> saveContentFilters(CatalogContentFilters filters) async {
    await _preferences.setBool(_includeDlcsKey, filters.includeDlcs);
    await _preferences.setBool(_includeModsKey, filters.includeMods);
    await _preferences.setBool(_includeFangamesKey, filters.includeFangames);
  }
}
