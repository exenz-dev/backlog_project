import 'package:backlog_project/core/theme/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppThemeRegistry', () {
    test('standard registry provides light and dark themes', () {
      final registry = AppThemeRegistry.standard();

      expect(registry.contains(AppThemeIds.light), isTrue);
      expect(registry.contains(AppThemeIds.dark), isTrue);
      expect(registry.defaultLight.brightness, Brightness.light);
      expect(registry.defaultDark.brightness, Brightness.dark);
    });

    test('resolves null selection to ThemeMode.system', () {
      final registry = AppThemeRegistry.standard();

      final resolved = registry.resolve(null);

      expect(resolved.themeMode, ThemeMode.system);
      expect(resolved.lightTheme.brightness, Brightness.light);
      expect(resolved.darkTheme.brightness, Brightness.dark);
      expect(resolved.lightTheme.extension<AppSpacing>(), isNotNull);
      expect(resolved.darkTheme.extension<AppSpacing>(), isNotNull);
    });

    test('resolves explicit light and dark themes', () {
      final registry = AppThemeRegistry.standard();

      final lightResolved = registry.resolve(AppThemeIds.light);
      final darkResolved = registry.resolve(AppThemeIds.dark);

      expect(lightResolved.themeMode, ThemeMode.light);
      expect(darkResolved.themeMode, ThemeMode.dark);
    });

    test('falls back to ThemeMode.system for unknown theme id', () {
      final registry = AppThemeRegistry.standard();

      final resolved = registry.resolve('non-existent');

      expect(resolved.themeMode, ThemeMode.system);
    });

    test('supports registering an extra theme without changing screens', () {
      final customRegistry = AppThemeRegistry(<AppThemeDefinition>[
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
        AppThemeDefinition(
          id: 'high_contrast_dark',
          brightness: Brightness.dark,
          builder: () => ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.teal,
              brightness: Brightness.dark,
            ),
          ),
        ),
      ]);

      final resolved = customRegistry.resolve('high_contrast_dark');

      expect(customRegistry.contains('high_contrast_dark'), isTrue);
      expect(resolved.themeMode, ThemeMode.dark);
      expect(resolved.darkTheme.brightness, Brightness.dark);
    });
  });
}
