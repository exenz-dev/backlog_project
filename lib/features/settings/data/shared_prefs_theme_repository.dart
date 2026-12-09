import 'package:shared_preferences/shared_preferences.dart';

import '../domain/theme_preference_repository.dart';

class SharedPrefsThemeRepository implements ThemePreferenceRepository {
  const SharedPrefsThemeRepository(this._preferences);

  static const String themeKey = 'selected_theme_id';

  final SharedPreferences _preferences;

  @override
  String? loadThemeId() => _preferences.getString(themeKey);

  @override
  Future<void> saveThemeId(String? themeId) async {
    if (themeId == null) {
      await _preferences.remove(themeKey);
      return;
    }
    await _preferences.setString(themeKey, themeId);
  }
}
