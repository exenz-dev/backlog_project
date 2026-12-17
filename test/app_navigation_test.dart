import 'package:backlog_project/app.dart';
import 'package:backlog_project/core/config/supabase_provider.dart';
import 'package:backlog_project/features/settings/presentation/theme_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'navigates across the three main tabs and settings, showing missing config warning',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            supabaseStatusProvider.overrideWithValue(
              const SupabaseStatus.missingConfig(<String>[
                'SUPABASE_URL',
                'SUPABASE_PUBLISHABLE_KEY',
              ]),
            ),
          ],
          child: const BacklogApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Aviso claro al arrancar sin variables de entorno.
      expect(find.text('Supabase no está configurado'), findsOneWidget);

      // Pestaña inicial: Mi biblioteca (sin sesión: estado invitado).
      expect(
        find.text('Tu biblioteca de videojuegos'),
        findsOneWidget,
      );

      // Cambiar a pestaña Buscar.
      await tester.tap(find.text('Buscar'));
      await tester.pumpAndSettle();
      expect(
        find.text('Explora el catálogo de videojuegos'),
        findsOneWidget,
      );

      // Cambiar a pestaña Perfil (sin sesión: estado invitado).
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      expect(
        find.text('Inicia sesión para gestionar tu perfil'),
        findsOneWidget,
      );

      // Abrir Ajustes desde Perfil.
      await tester.tap(find.byTooltip('Abrir ajustes'));
      await tester.pumpAndSettle();
      expect(find.text('Apariencia'), findsOneWidget);
      expect(find.text('Sistema'), findsOneWidget);
      expect(find.text('Claro'), findsOneWidget);
      expect(find.text('Oscuro'), findsOneWidget);
    },
  );
}
