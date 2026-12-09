import 'package:backlog_project/app.dart';
import 'package:backlog_project/core/config/supabase_provider.dart';
import 'package:backlog_project/core/theme/theme.dart';
import 'package:backlog_project/features/settings/data/shared_prefs_theme_repository.dart';
import 'package:backlog_project/features/settings/presentation/theme_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'starts in system theme and persists chosen theme across restarts (RF-21)',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();

      Widget buildApp(Key scopeKey) {
        return ProviderScope(
          key: scopeKey,
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            supabaseStatusProvider.overrideWithValue(
              const SupabaseStatus.configured(),
            ),
          ],
          child: const BacklogApp(),
        );
      }

      await tester.pumpWidget(buildApp(const ValueKey<String>('first-launch')));
      await tester.pumpAndSettle();

      MaterialApp appWidget() =>
          tester.widget<MaterialApp>(find.byType(MaterialApp));

      // Arranca con el tema del sistema cuando no hay elección guardada.
      expect(appWidget().themeMode, ThemeMode.system);

      // Navegar a Perfil -> Ajustes y seleccionar tema oscuro.
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Abrir ajustes'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey<String>('theme-option-dark')));
      await tester.pumpAndSettle();

      expect(appWidget().themeMode, ThemeMode.dark);
      expect(
        preferences.getString(SharedPrefsThemeRepository.themeKey),
        AppThemeIds.dark,
      );

      // Simular reinicio completo con un ProviderScope nuevo.
      await tester.pumpWidget(
        buildApp(const ValueKey<String>('second-launch')),
      );
      await tester.pumpAndSettle();

      expect(appWidget().themeMode, ThemeMode.dark);

      // Cambiar a tema claro y volver a reiniciar.
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Abrir ajustes'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('theme-option-light')),
      );
      await tester.pumpAndSettle();

      expect(appWidget().themeMode, ThemeMode.light);

      await tester.pumpWidget(buildApp(const ValueKey<String>('third-launch')));
      await tester.pumpAndSettle();

      expect(appWidget().themeMode, ThemeMode.light);

      // Volver a Sistema limpia la preferencia guardada.
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Abrir ajustes'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('theme-option-system')),
      );
      await tester.pumpAndSettle();

      expect(appWidget().themeMode, ThemeMode.system);
      expect(preferences.getString(SharedPrefsThemeRepository.themeKey), isNull);
    },
  );
}
