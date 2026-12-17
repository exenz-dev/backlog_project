import 'package:backlog_project/app.dart';
import 'package:backlog_project/core/auth/auth_session.dart';
import 'package:backlog_project/core/config/supabase_provider.dart';
import 'package:backlog_project/core/errors/app_failure.dart';
import 'package:backlog_project/features/feedback/domain/feedback_models.dart';
import 'package:backlog_project/features/feedback/domain/feedback_repository.dart';
import 'package:backlog_project/features/feedback/presentation/feedback_providers.dart';
import 'package:backlog_project/features/settings/presentation/theme_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeFeedbackRepository implements FeedbackRepository {
  FeedbackSubmission? lastSubmission;
  AppFailure? nextError;

  @override
  Future<void> submitFeedback(FeedbackSubmission submission) async {
    if (nextError != null) {
      throw nextError!;
    }
    lastSubmission = submission;
  }
}

class _FakeMetadataProvider implements DeviceMetadataProvider {
  const _FakeMetadataProvider(this.metadata);

  final FeedbackDeviceMetadata metadata;

  @override
  Future<FeedbackDeviceMetadata> loadMetadata() async => metadata;
}

void main() {
  const sampleMetadata = FeedbackDeviceMetadata(
    appVersion: '1.0.0+1',
    os: 'Android 16 (API 36)',
    device: 'POCO 23122PCD1G',
  );

  testWidgets('prompts guest to sign in when opening feedback from Settings', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          supabaseStatusProvider.overrideWithValue(
            const SupabaseStatus.configured(),
          ),
          authSessionProvider.overrideWithValue(null),
        ],
        child: const BacklogApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Abrir ajustes'));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('settings-feedback-tile')));
    await tester.pumpAndSettle();

    expect(find.text('Inicia sesión para enviar feedback'), findsOneWidget);
  });

  testWidgets(
    'shows attached device metadata, validates description, handles offline/limit and confirms submission (RF-22 a RF-24, CU-09)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();
      final feedbackRepo = _FakeFeedbackRepository();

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
            feedbackRepositoryProvider.overrideWithValue(feedbackRepo),
            deviceMetadataProviderProvider.overrideWithValue(
              const _FakeMetadataProvider(sampleMetadata),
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

      await tester.drag(find.byType(ListView), const Offset(0, -450));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('settings-feedback-tile')),
      );
      await tester.pumpAndSettle();

      // RF-23: avisa y muestra los datos técnicos que se adjuntarán.
      expect(find.text('Datos técnicos que se adjuntarán'), findsOneWidget);
      expect(find.text('1.0.0+1'), findsOneWidget);
      expect(find.text('Android 16 (API 36)'), findsOneWidget);
      expect(find.text('POCO 23122PCD1G'), findsOneWidget);

      // CU-09: descripción vacía -> error de validación.
      final submitBtn = find.byKey(
        const ValueKey<String>('feedback-submit-button'),
      );
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();
      expect(
        find.text('Escribe una descripción antes de enviar.'),
        findsOneWidget,
      );

      // Elegir Sugerencia y escribir descripción.
      await tester.tap(find.text('Sugerencia'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey<String>('feedback-description-field')),
        'Sería genial añadir estadísticas anuales de juegos terminados.',
      );

      // CU-09: error sin conexión.
      feedbackRepo.nextError = const NetworkFailure(message: 'offline');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('feedback-error-banner')),
        findsOneWidget,
      );

      // Límite de 5 al día.
      feedbackRepo.nextError = const FeedbackFailure(
        code: FeedbackFailureCode.dailyLimitReached,
      );
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Has alcanzado el límite de 5 envíos de feedback en las últimas 24 horas. Inténtalo más tarde.',
        ),
        findsOneWidget,
      );

      // Envío correcto -> confirmación clara.
      feedbackRepo.nextError = null;
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('¡Feedback enviado!'), findsOneWidget);
      expect(feedbackRepo.lastSubmission, isNotNull);
      expect(feedbackRepo.lastSubmission!.type, FeedbackType.suggestion);
      expect(
        feedbackRepo.lastSubmission!.description,
        'Sería genial añadir estadísticas anuales de juegos terminados.',
      );
      expect(feedbackRepo.lastSubmission!.metadata, sampleMetadata);
    },
  );
}
