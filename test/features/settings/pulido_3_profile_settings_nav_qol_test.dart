import 'package:backlog_project/app.dart';
import 'package:backlog_project/core/auth/auth_session.dart';
import 'package:backlog_project/core/config/shared_preferences_provider.dart';
import 'package:backlog_project/core/config/supabase_provider.dart';
import 'package:backlog_project/core/lists/lists_ports.dart';
import 'package:backlog_project/core/network/connectivity_status.dart';
import 'package:backlog_project/core/reviews/reviews_ports.dart';
import 'package:backlog_project/features/feedback/domain/feedback_models.dart';
import 'package:backlog_project/features/feedback/presentation/feedback_providers.dart';
import 'package:backlog_project/features/profile/domain/avatar_file.dart';
import 'package:backlog_project/features/profile/domain/profile_repository.dart';
import 'package:backlog_project/features/profile/domain/user_profile.dart';
import 'package:backlog_project/features/profile/presentation/profile_controller.dart';
import 'package:backlog_project/features/settings/presentation/settings_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeProfileRepo implements ProfileRepository {
  _FakeProfileRepo(this.profile);

  final UserProfile profile;

  @override
  Future<UserProfile?> getProfile(String userId) async => profile;

  @override
  Future<bool> isUsernameAvailable(
    String username, {
    String? excludeUserId,
  }) async => true;

  @override
  Future<UserProfile> updateProfile({
    required String userId,
    required String displayName,
    required String username,
    required String bio,
  }) async => profile;

  @override
  Future<UserProfile> uploadAvatar({
    required String userId,
    required AvatarFile file,
  }) async => profile;

  @override
  Future<UserProfile> removeAvatar({required String userId}) async => profile;

  @override
  Future<UserProfile> uploadBanner({
    required String userId,
    required AvatarFile file,
  }) async => profile;

  @override
  Future<UserProfile> removeBanner({required String userId}) async => profile;

  @override
  Future<void> updateThemePreference({
    required String userId,
    required String? themeId,
  }) async {}
}

void main() {
  testWidgets(
    'Profile shows quick stats & reorder shortcut, and Settings shows copyable version footer',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      String? copiedText;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (
            MethodCall call,
          ) async {
            if (call.method == 'Clipboard.setData') {
              copiedText = (call.arguments as Map)['text'] as String?;
            }
            return null;
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      const user = AuthSessionUser(id: 'me-1', email: 'me@example.com');
      const profile = UserProfile(
        id: 'me-1',
        username: 'gamer',
        displayName: 'Gamer Pro',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            supabaseStatusProvider.overrideWithValue(
              const SupabaseStatus.configured(),
            ),
            authSessionProvider.overrideWithValue(user),
            profileRepositoryProvider.overrideWithValue(
              _FakeProfileRepo(profile),
            ),
            myPublicListsProvider.overrideWithValue(
              const AsyncData<List<GameListSummary>>(<GameListSummary>[
                GameListSummary(
                  id: 'l1',
                  name: 'Jugando',
                  kind: 'playing',
                  isPublic: true,
                  position: 0,
                  gameCount: 2,
                ),
                GameListSummary(
                  id: 'l2',
                  name: 'Terminados',
                  kind: 'finished',
                  isPublic: true,
                  position: 1,
                  gameCount: 5,
                ),
              ]),
            ),
            reviewsByUserProvider.overrideWith((Ref ref, String userId) async {
              return <UserReviewSummary>[
                UserReviewSummary(
                  id: 'rev-1',
                  gameId: 100,
                  gameTitle: 'Hades',
                  rating: 5.0,
                  body: 'Excelente.',
                  hasSpoilers: false,
                  createdAt: DateTime.utc(2026, 12, 16),
                ),
              ];
            }),
            settingsAppVersionProvider.overrideWith((Ref ref) async => '1.2.3+45'),
          ],
          child: const BacklogApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('profile-stats-row')),
        findsOneWidget,
      );
      expect(find.text('2 listas públicas'), findsOneWidget);
      expect(find.text('7 juegos'), findsOneWidget);
      expect(find.text('1 reseña'), findsOneWidget);

      // Open Settings and check version footer + copy on tap.
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();

      final versionFooter = find.byKey(
        const ValueKey<String>('settings-app-version-footer'),
      );
      await tester.scrollUntilVisible(versionFooter, 300);
      await tester.pumpAndSettle();
      expect(find.text('Backlog Project · Versión 1.2.3+45'), findsOneWidget);

      await tester.tap(versionFooter);
      await tester.pumpAndSettle();
      expect(copiedText, '1.2.3+45');
    },
  );

  testWidgets(
    'Feedback screen confirms before discarding a drafted message',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      const user = AuthSessionUser(id: 'me-1', email: 'me@example.com');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            supabaseStatusProvider.overrideWithValue(
              const SupabaseStatus.configured(),
            ),
            authSessionProvider.overrideWithValue(user),
            feedbackDeviceMetadataProvider.overrideWith(
              (Ref ref) async => const FeedbackDeviceMetadata(
                appVersion: '1.0.0',
                os: 'Android',
                device: 'TestPhone',
              ),
            ),
            settingsAppVersionProvider.overrideWith((Ref ref) async => '1.0.0'),
          ],
          child: const BacklogApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();

      final feedbackTile = find.byKey(
        const ValueKey<String>('settings-feedback-tile'),
      );
      await tester.scrollUntilVisible(feedbackTile, 300);
      await tester.pumpAndSettle();
      await tester.tap(feedbackTile);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey<String>('feedback-description-field')),
        'Borrador de error importante',
      );
      await tester.pumpAndSettle();

      // Press back button -> discard dialog appears.
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('¿Descartar mensaje?'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('feedback-confirm-discard-button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ajustes'), findsOneWidget);
    },
  );

  testWidgets(
    'Global offline banner reflects connectivity state and reselecting Search focuses input',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          supabaseStatusProvider.overrideWithValue(
            const SupabaseStatus.configured(),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const BacklogApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Initially online: global offline banner hidden.
      expect(
        find.byKey(const ValueKey<String>('global-offline-banner')),
        findsNothing,
      );

      // Mark offline -> banner appears.
      container.read(connectivityStatusProvider.notifier).markOffline();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('global-offline-banner')),
        findsOneWidget,
      );

      // Mark online -> banner hides again.
      container.read(connectivityStatusProvider.notifier).markOnline();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('global-offline-banner')),
        findsNothing,
      );

      // Switch to Search tab, then tap Search tab again to focus the search input.
      await tester.tap(find.text('Buscar'));
      await tester.pumpAndSettle();
      final searchField = tester.widget<TextField>(
        find.byKey(const ValueKey<String>('catalog-search-field')),
      );
      expect(searchField.focusNode!.hasFocus, isFalse);

      await tester.tap(find.text('Buscar').last);
      await tester.pumpAndSettle();
      expect(searchField.focusNode!.hasFocus, isTrue);
    },
  );
}
