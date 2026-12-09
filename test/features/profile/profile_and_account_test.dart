import 'package:backlog_project/app.dart';
import 'package:backlog_project/core/auth/auth_session.dart';
import 'package:backlog_project/core/config/supabase_provider.dart';
import 'package:backlog_project/core/errors/app_failure.dart';
import 'package:backlog_project/features/profile/domain/avatar_file.dart';
import 'package:backlog_project/features/profile/domain/profile_repository.dart';
import 'package:backlog_project/features/profile/domain/user_profile.dart';
import 'package:backlog_project/features/profile/presentation/profile_controller.dart';
import 'package:backlog_project/features/settings/presentation/theme_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository(this.profile, {this.takenUsernames = const <String>{}});

  UserProfile profile;
  final Set<String> takenUsernames;
  bool throwNetworkError = false;

  @override
  Future<UserProfile?> getProfile(String userId) async {
    if (throwNetworkError) {
      throw const NetworkFailure(message: 'offline');
    }
    return profile;
  }

  @override
  Future<bool> isUsernameAvailable(
    String username, {
    String? excludeUserId,
  }) async {
    return !takenUsernames.contains(username.toLowerCase());
  }

  @override
  Future<UserProfile> updateProfile({
    required String userId,
    required String username,
    required String displayName,
  }) async {
    if (takenUsernames.contains(username.toLowerCase())) {
      throw const AuthFailure(code: AuthFailureCode.usernameAlreadyTaken);
    }
    profile = profile.copyWith(username: username, displayName: displayName);
    return profile;
  }

  @override
  Future<UserProfile> uploadAvatar({
    required String userId,
    required AvatarFile file,
  }) async {
    profile = profile.copyWith(avatarUrl: 'https://example.com/avatar.png');
    return profile;
  }

  @override
  Future<UserProfile> removeAvatar({required String userId}) async {
    profile = profile.copyWith(clearAvatarUrl: true);
    return profile;
  }

  @override
  Future<void> updateThemePreference({
    required String userId,
    required String? themeId,
  }) async {}
}

class _FakeAccountActions implements AccountActionsPort {
  bool signedOut = false;
  bool deleted = false;

  @override
  Future<void> signOut() async {
    signedOut = true;
  }

  @override
  Future<void> deleteAccount() async {
    deleted = true;
  }
}

void main() {
  testWidgets(
    'edits profile display name & username and requires handle confirmation to delete account (RF-02, RF-03, RF-06)',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();
      final profileRepo = _FakeProfileRepository(
        const UserProfile(
          id: 'u-1',
          username: 'Exenz',
          displayName: 'Sergio',
        ),
        takenUsernames: <String>{'ocupado'},
      );
      final accountActions = _FakeAccountActions();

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
            profileRepositoryProvider.overrideWithValue(profileRepo),
            accountActionsPortProvider.overrideWithValue(accountActions),
            currentUsernameProvider.overrideWith((Ref ref) {
              return ref.watch(myProfileProvider).asData?.value?.username;
            }),
          ],
          child: const BacklogApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Abrir Perfil.
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();

      expect(find.text('Sergio'), findsOneWidget);
      expect(find.text('@Exenz'), findsOneWidget);

      // Abrir Editar perfil.
      await tester.tap(find.byKey(const ValueKey<String>('profile-edit-button')));
      await tester.pumpAndSettle();

      // Intentar cambiar a un @nombre ocupado (en mayúsculas distintas).
      final saveButton = find.byKey(
        const ValueKey<String>('edit-profile-save-button'),
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('edit-profile-username-field')),
        'OCUPADO',
      );
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(
        find.text('Ese @nombre ya está en uso. Prueba con otro.'),
        findsOneWidget,
      );

      // Cambiar a nombre libre y nuevo display_name.
      final displayNameField = find.byKey(
        const ValueKey<String>('edit-profile-display-name-field'),
      );
      await tester.ensureVisible(displayNameField);
      await tester.enterText(displayNameField, 'Sergio Gamer');
      await tester.enterText(
        find.byKey(const ValueKey<String>('edit-profile-username-field')),
        'Exenz_Dev',
      );
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(find.text('Sergio Gamer'), findsOneWidget);
      expect(find.text('@Exenz_Dev'), findsOneWidget);

      // Ir a Ajustes -> Eliminar cuenta y comprobar la confirmación con @nombre.
      await tester.tap(find.byTooltip('Abrir ajustes'));
      await tester.pumpAndSettle();

      final deleteTile = find.byKey(
        const ValueKey<String>('settings-delete-account-tile'),
      );
      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pumpAndSettle();
      await tester.ensureVisible(deleteTile);
      await tester.tap(deleteTile);
      await tester.pumpAndSettle();

      // El botón de eliminar empieza deshabilitado hasta escribir el @nombre.
      final confirmFinder = find.byKey(
        const ValueKey<String>('confirm-delete-account-button'),
      );
      expect(tester.widget<FilledButton>(confirmFinder).onPressed, isNull);

      await tester.enterText(
        find.byKey(const ValueKey<String>('delete-account-confirm-field')),
        'exenz_dev',
      );
      await tester.pumpAndSettle();

      expect(tester.widget<FilledButton>(confirmFinder).onPressed, isNotNull);
      await tester.tap(confirmFinder);
      await tester.pumpAndSettle();

      expect(accountActions.deleted, isTrue);
    },
  );

  testWidgets('shows offline state view when profile fails due to network', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final profileRepo = _FakeProfileRepository(
      const UserProfile(id: 'u-1', username: 'Exenz', displayName: 'Sergio'),
    )..throwNetworkError = true;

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
          profileRepositoryProvider.overrideWithValue(profileRepo),
        ],
        child: const BacklogApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    expect(find.text('Sin conexión a internet'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });
}
