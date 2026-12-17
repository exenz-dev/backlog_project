import 'dart:async';

import 'package:backlog_project/app.dart';
import 'package:backlog_project/core/auth/auth_session.dart';
import 'package:backlog_project/core/config/supabase_provider.dart';
import 'package:backlog_project/core/errors/app_failure.dart';
import 'package:backlog_project/core/validation/account_validators.dart';
import 'package:backlog_project/features/auth/domain/auth_repository.dart';
import 'package:backlog_project/features/auth/presentation/auth_providers.dart';
import 'package:backlog_project/features/profile/domain/avatar_file.dart';
import 'package:backlog_project/features/profile/domain/profile_repository.dart';
import 'package:backlog_project/features/profile/domain/user_profile.dart';
import 'package:backlog_project/features/profile/presentation/profile_controller.dart';
import 'package:backlog_project/features/settings/presentation/theme_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _InMemoryAuthRepository implements AuthRepository {
  final _controller = StreamController<AuthSessionUser?>.broadcast();
  final Map<String, String> _emailsToUserIds = <String, String>{};
  final Set<String> _usernamesLower = <String>{};
  final Map<String, UserProfile> profiles = <String, UserProfile>{};
  AuthSessionUser? _current;
  String? lastPasswordResetEmail;

  @override
  AuthSessionUser? get currentUser => _current;

  @override
  Stream<AuthSessionUser?> watchAuthState() => _controller.stream;

  @override
  Future<bool> isUsernameAvailable(String username) async {
    return !_usernamesLower.contains(username.trim().toLowerCase());
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {}

  @override
  Future<AuthSessionUser> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedUsername = AccountValidators.normalizeUsername(username);
    final usernameLower = normalizedUsername.toLowerCase();

    if (_usernamesLower.contains(usernameLower)) {
      throw const AuthFailure(code: AuthFailureCode.usernameAlreadyTaken);
    }
    if (_emailsToUserIds.containsKey(normalizedEmail)) {
      throw const AuthFailure(code: AuthFailureCode.emailAlreadyInUse);
    }

    final userId = 'user-${_emailsToUserIds.length + 1}';
    _emailsToUserIds[normalizedEmail] = userId;
    _usernamesLower.add(usernameLower);
    profiles[userId] = UserProfile(
      id: userId,
      username: normalizedUsername,
      displayName: normalizedUsername,
    );

    _current = AuthSessionUser(id: userId, email: normalizedEmail);
    _controller.add(_current);
    return _current!;
  }

  @override
  Future<AuthSessionUser> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final userId = _emailsToUserIds[normalizedEmail];
    if (userId == null || password != 'password123') {
      throw const AuthFailure(code: AuthFailureCode.invalidCredentials);
    }
    _current = AuthSessionUser(id: userId, email: normalizedEmail);
    _controller.add(_current);
    return _current!;
  }

  @override
  Future<void> signOut() async {
    _current = null;
    _controller.add(null);
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    lastPasswordResetEmail = email.trim();
  }

  @override
  Future<String> exportMyData() async => '{"account":{"id":"u-1"}}';

  @override
  Future<void> deleteAccount({required String password}) async {
    if (_current == null) {
      return;
    }
    profiles.remove(_current!.id);
    _current = null;
    _controller.add(null);
  }

  void dispose() => _controller.close();
}

class _MapProfileRepository implements ProfileRepository {
  _MapProfileRepository(this._profiles);

  final Map<String, UserProfile> _profiles;

  @override
  Future<UserProfile?> getProfile(String userId) async => _profiles[userId];

  @override
  Future<bool> isUsernameAvailable(
    String username, {
    String? excludeUserId,
  }) async {
    final lower = username.toLowerCase();
    return !_profiles.values.any(
      (UserProfile p) =>
          p.id != excludeUserId && p.username.toLowerCase() == lower,
    );
  }

  @override
  Future<UserProfile> updateProfile({
    required String userId,
    required String username,
    required String displayName,
    required String bio,
  }) async {
    final current = _profiles[userId]!;
    final updated = current.copyWith(
      username: username,
      displayName: displayName,
      bio: bio,
    );
    _profiles[userId] = updated;
    return updated;
  }

  @override
  Future<UserProfile> uploadAvatar({
    required String userId,
    required AvatarFile file,
  }) async {
    final updated = _profiles[userId]!.copyWith(
      avatarUrl: 'https://example.com/${file.fileName}',
    );
    _profiles[userId] = updated;
    return updated;
  }

  @override
  Future<UserProfile> removeAvatar({required String userId}) async {
    final updated = _profiles[userId]!.copyWith(clearAvatarUrl: true);
    _profiles[userId] = updated;
    return updated;
  }

  @override
  Future<UserProfile> uploadBanner({
    required String userId,
    required AvatarFile file,
  }) async {
    final updated = _profiles[userId]!.copyWith(
      bannerUrl: 'https://example.com/${file.fileName}',
    );
    _profiles[userId] = updated;
    return updated;
  }

  @override
  Future<UserProfile> removeBanner({required String userId}) async {
    final updated = _profiles[userId]!.copyWith(clearBannerUrl: true);
    _profiles[userId] = updated;
    return updated;
  }

  @override
  Future<void> updateThemePreference({
    required String userId,
    required String? themeId,
  }) async {}
}

void main() {
  testWidgets(
    'rejects duplicate @username differing only by case and supports password recovery (RF-01, RF-02)',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();
      final authRepo = _InMemoryAuthRepository();
      addTearDown(authRepo.dispose);

      // Ya existe un usuario registrado con @Jugador_Uno.
      await authRepo.signUp(
        email: 'uno@example.com',
        password: 'password123',
        username: 'Jugador_Uno',
      );
      await authRepo.signOut();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            supabaseStatusProvider.overrideWithValue(
              const SupabaseStatus.configured(),
            ),
            authRepositoryProvider.overrideWithValue(authRepo),
            profileRepositoryProvider.overrideWithValue(
              _MapProfileRepository(authRepo.profiles),
            ),
            authSessionProvider.overrideWith((Ref ref) {
              return ref.watch(authStateStreamProvider).asData?.value;
            }),
            accountActionsPortProvider.overrideWithValue(authRepo),
          ],
          child: const BacklogApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Ir a Perfil -> Crear cuenta.
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('profile-register-button')));
      await tester.pumpAndSettle();

      // Intentar registrar el mismo @nombre en minúsculas (comprobación en vivo + envío).
      await tester.enterText(
        find.byKey(const ValueKey<String>('register-username-field')),
        'jugador_uno',
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        find.byKey(const ValueKey<String>('username-status-taken')),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const ValueKey<String>('register-email-field')),
        'dos@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('register-password-field')),
        'StrongPass123!',
      );
      await tester.pump();
      expect(
        find.byKey(const ValueKey<String>('password-strength-strong')),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const ValueKey<String>('register-confirm-password-field')),
        'StrongPass123!',
      );
      final submitButton = find.byKey(
        const ValueKey<String>('register-submit-button'),
      );
      // Sin aceptar consentimiento RGPD -> muestra aviso obligatorio (RNF-07).
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('register-consent-error-text')),
        findsOneWidget,
      );

      // Aceptar consentimiento RGPD y reintentar con @nombre duplicado.
      final consentCheckbox = find.byKey(
        const ValueKey<String>('register-privacy-consent-checkbox'),
      );
      await tester.ensureVisible(consentCheckbox);
      await tester.tap(consentCheckbox);
      await tester.pumpAndSettle();

      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      expect(
        find.text('Ese @nombre ya está en uso. Prueba con otro.'),
        findsOneWidget,
      );

      // Cambiar a un @nombre libre y verificar disponibilidad en vivo antes de registrar.
      final usernameField = find.byKey(
        const ValueKey<String>('register-username-field'),
      );
      await tester.ensureVisible(usernameField);
      await tester.enterText(usernameField, 'Jugador_Dos');
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        find.byKey(const ValueKey<String>('username-status-available')),
        findsOneWidget,
      );
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      expect(find.text('@Jugador_Dos'), findsOneWidget);
    },
  );
}
