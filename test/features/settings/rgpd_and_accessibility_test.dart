import 'package:backlog_project/app.dart';
import 'package:backlog_project/core/auth/auth_session.dart';
import 'package:backlog_project/core/config/supabase_provider.dart';
import 'package:backlog_project/features/settings/presentation/theme_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeExportAccountActions implements AccountActionsPort {
  @override
  Future<void> signOut() async {}

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {}

  @override
  Future<String> exportMyData() async {
    return '{\n  "schema_version": 1,\n  "account": {\n    "email": "sergio@example.com"\n  },\n  "lists": []\n}';
  }

  @override
  Future<void> deleteAccount({required String password}) async {}
}

void main() {
  testWidgets(
    'exports user data as JSON and shows privacy policy & community guidelines (RNF-07, RNF-08)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      String? copiedText;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall call) async {
          if (call.method == 'Clipboard.setData') {
            copiedText = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(() {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        );
      });

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            supabaseStatusProvider.overrideWithValue(
              const SupabaseStatus.configured(),
            ),
            authSessionProvider.overrideWithValue(
              const AuthSessionUser(id: 'u-1', email: 'sergio@example.com'),
            ),
            accountActionsPortProvider.overrideWithValue(
              _FakeExportAccountActions(),
            ),
          ],
          child: const BacklogApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Abrir ajustes'));
      await tester.pumpAndSettle();

      // 1. Exportar mis datos (RGPD) y copiar JSON.
      final exportTile = find.byKey(
        const ValueKey<String>('settings-export-data-tile'),
      );
      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pumpAndSettle();
      await tester.ensureVisible(exportTile);
      await tester.tap(exportTile);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('export-data-dialog')),
        findsOneWidget,
      );
      expect(find.textContaining('"schema_version": 1'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('export-data-copy-button')),
      );
      await tester.pumpAndSettle();
      expect(copiedText, contains('sergio@example.com'));

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      // 2. Abrir Privacidad y normas de uso (RNF-07, RNF-08).
      final privacyTile = find.byKey(
        const ValueKey<String>('settings-privacy-policy-tile'),
      );
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      await tester.ensureVisible(privacyTile);
      await tester.tap(privacyTile);
      await tester.pumpAndSettle();

      expect(find.text('1. Datos que guardamos'), findsOneWidget);
      expect(find.text('3. Tus derechos (RGPD)'), findsOneWidget);
      expect(find.text('4. Normas de la comunidad'), findsOneWidget);
    },
  );

  testWidgets(
    'supports 1.8x large text scaling across tabs in light and dark themes without overflow (RNF-09)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      for (final themeId in <String>['light', 'dark']) {
        SharedPreferences.setMockInitialValues(<String, Object>{
          'app_theme_id': themeId,
        });
        final preferences = await SharedPreferences.getInstance();

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              textScaler: TextScaler.linear(1.8),
            ),
            child: ProviderScope(
              key: UniqueKey(),
              overrides: [
                sharedPreferencesProvider.overrideWithValue(preferences),
                supabaseStatusProvider.overrideWithValue(
                  const SupabaseStatus.configured(),
                ),
              ],
              child: const BacklogApp(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Buscar'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Perfil'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.byTooltip('Abrir ajustes'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    },
  );
}
