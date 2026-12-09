import 'package:backlog_project/core/config/supabase_provider.dart';
import 'package:backlog_project/core/l10n/l10n.dart';
import 'package:backlog_project/core/theme/theme.dart';
import 'package:backlog_project/core/widgets/app_state_views.dart';
import 'package:backlog_project/core/widgets/supabase_config_banner.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrapWithApp(Widget child, {SupabaseStatus? supabaseStatus}) {
  return ProviderScope(
    overrides: [
      if (supabaseStatus != null)
        supabaseStatusProvider.overrideWithValue(supabaseStatus),
    ],
    child: MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppThemes.buildLight(),
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  testWidgets('renders loading, empty, error and offline views in Spanish', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_wrapWithApp(const LoadingStateView()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Cargando…'), findsOneWidget);

    await tester.pumpWidget(
      _wrapWithApp(const EmptyStateView(icon: Icons.inbox_outlined)),
    );
    expect(find.text('No hay nada por aquí todavía'), findsOneWidget);

    var retryPressed = false;
    await tester.pumpWidget(
      _wrapWithApp(
        ErrorStateView(onRetry: () => retryPressed = true),
      ),
    );
    expect(find.text('Ha ocurrido un error'), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    expect(retryPressed, isTrue);

    var offlineRetryPressed = false;
    await tester.pumpWidget(
      _wrapWithApp(
        OfflineStateView(onRetry: () => offlineRetryPressed = true),
      ),
    );
    expect(find.text('Sin conexión a internet'), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    expect(offlineRetryPressed, isTrue);
  });

  testWidgets('SupabaseConfigBanner shows clear warning when unconfigured', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrapWithApp(
        const SupabaseConfigBanner(),
        supabaseStatus: const SupabaseStatus.missingConfig(<String>[
          'SUPABASE_URL',
          'SUPABASE_PUBLISHABLE_KEY',
        ]),
      ),
    );

    expect(find.text('Supabase no está configurado'), findsOneWidget);
    expect(
      find.textContaining('SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY'),
      findsOneWidget,
    );
  });

  testWidgets('SupabaseConfigBanner hides when configured', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _wrapWithApp(
        const SupabaseConfigBanner(),
        supabaseStatus: const SupabaseStatus.configured(),
      ),
    );

    expect(find.text('Supabase no está configurado'), findsNothing);
  });
}
