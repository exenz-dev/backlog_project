abstract interface class ThemePreferenceRepository {
  String? loadThemeId();
  Future<void> saveThemeId(String? themeId);
}
