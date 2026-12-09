import 'package:material_ui/material_ui.dart';

import 'app_theme_definition.dart';
import 'app_themes.dart';

@immutable
class ResolvedAppThemes {
  const ResolvedAppThemes({
    required this.lightTheme,
    required this.darkTheme,
    required this.themeMode,
  });

  final ThemeData lightTheme;
  final ThemeData darkTheme;
  final ThemeMode themeMode;
}

class AppThemeRegistry {
  AppThemeRegistry(List<AppThemeDefinition> definitions)
    : _definitions = List<AppThemeDefinition>.unmodifiable(definitions) {
    assert(
      _definitions.any((theme) => theme.brightness == Brightness.light),
      'AppThemeRegistry requiere al menos un tema claro.',
    );
    assert(
      _definitions.any((theme) => theme.brightness == Brightness.dark),
      'AppThemeRegistry requiere al menos un tema oscuro.',
    );
  }

  factory AppThemeRegistry.standard() {
    return AppThemeRegistry(<AppThemeDefinition>[
      const AppThemeDefinition(
        id: AppThemeIds.light,
        brightness: Brightness.light,
        builder: AppThemes.buildLight,
      ),
      const AppThemeDefinition(
        id: AppThemeIds.dark,
        brightness: Brightness.dark,
        builder: AppThemes.buildDark,
      ),
    ]);
  }

  final List<AppThemeDefinition> _definitions;

  List<AppThemeDefinition> get all => _definitions;

  AppThemeDefinition? findById(String id) {
    for (final definition in _definitions) {
      if (definition.id == id) {
        return definition;
      }
    }
    return null;
  }

  bool contains(String id) => findById(id) != null;

  AppThemeDefinition get defaultLight =>
      _definitions.firstWhere((theme) => theme.brightness == Brightness.light);

  AppThemeDefinition get defaultDark =>
      _definitions.firstWhere((theme) => theme.brightness == Brightness.dark);

  ResolvedAppThemes resolve(String? selectedThemeId) {
    final lightFallback = defaultLight.buildTheme();
    final darkFallback = defaultDark.buildTheme();

    if (selectedThemeId == null) {
      return ResolvedAppThemes(
        lightTheme: lightFallback,
        darkTheme: darkFallback,
        themeMode: ThemeMode.system,
      );
    }

    final selected = findById(selectedThemeId);
    if (selected == null) {
      return ResolvedAppThemes(
        lightTheme: lightFallback,
        darkTheme: darkFallback,
        themeMode: ThemeMode.system,
      );
    }

    final built = selected.buildTheme();
    if (selected.brightness == Brightness.dark) {
      return ResolvedAppThemes(
        lightTheme: lightFallback,
        darkTheme: built,
        themeMode: ThemeMode.dark,
      );
    }

    return ResolvedAppThemes(
      lightTheme: built,
      darkTheme: darkFallback,
      themeMode: ThemeMode.light,
    );
  }
}
