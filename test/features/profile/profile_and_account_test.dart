import 'package:backlog_project/app.dart';
import 'package:backlog_project/core/auth/auth_session.dart';
import 'package:backlog_project/core/config/supabase_provider.dart';
import 'package:backlog_project/core/errors/app_failure.dart';
import 'package:backlog_project/features/profile/domain/avatar_file.dart';
import 'package:backlog_project/features/profile/domain/profile_repository.dart';
import 'package:backlog_project/features/profile/domain/user_profile.dart';
import 'package:backlog_project/features/profile/presentation/profile_controller.dart';
import 'package:backlog_project/features/settings/presentation/theme_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository(
    this.profile, {
    this.takenUsernames = const <String>{},
  });

  UserProfile profile;
  final Set<String> takenUsernames;
  bool throwNetworkError = false;
  int removeAvatarCalls = 0;
  int removeBannerCalls = 0;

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
    required String bio,
  }) async {
    if (takenUsernames.contains(username.toLowerCase())) {
      throw const AuthFailure(code: AuthFailureCode.usernameAlreadyTaken);
    }
    profile = profile.copyWith(
      username: username,
      displayName: displayName,
      bio: bio,
    );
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
    removeAvatarCalls++;
    profile = profile.copyWith(clearAvatarUrl: true);
    return profile;
  }

  @override
  Future<UserProfile> uploadBanner({
    required String userId,
    required AvatarFile file,
  }) async {
    profile = profile.copyWith(bannerUrl: 'https://example.com/banner.png');
    return profile;
  }

  @override
  Future<UserProfile> removeBanner({required String userId}) async {
    removeBannerCalls++;
    profile = profile.copyWith(clearBannerUrl: true);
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
  String? deletedWithPassword;
  String? changedPasswordTo;

  @override
  Future<void> signOut() async {
    signedOut = true;
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    changedPasswordTo = newPassword;
  }

  @override
  Future<String> exportMyData() async => '{"account":{"id":"u-1"}}';

  @override
  Future<void> deleteAccount({required String password}) async {
    deleted = true;
    deletedWithPassword = password;
  }
}

void main() {
  testWidgets(
    'edits profile display name, username & bio and enforces full delete confirmation (RF-02, RF-03, RF-06)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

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
            currentAvatarUrlProvider.overrideWith((Ref ref) {
              return ref.watch(myProfileProvider).asData?.value?.avatarUrl;
            }),
          ],
          child: const BacklogApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Sin foto de perfil, el menú inferior muestra el icono por defecto.
      expect(
        find.byKey(const ValueKey<String>('nav-profile-avatar')),
        findsNothing,
      );

      // Abrir Perfil.
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();

      expect(find.text('Sergio'), findsOneWidget);
      expect(find.text('@Exenz'), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('profile-bio-text')), findsNothing);

      String? copiedClipboardText;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall call) async {
          if (call.method == 'Clipboard.setData') {
            copiedClipboardText = (call.arguments as Map)['text'] as String?;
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

      // Copiar @nombre con un toque en la tarjeta del perfil.
      final copyBtn = find.byKey(
        const ValueKey<String>('profile-copy-username-button'),
      );
      await tester.ensureVisible(copyBtn);
      await tester.tap(copyBtn);
      await tester.pumpAndSettle();
      expect(copiedClipboardText, '@Exenz');
      expect(find.text('@Exenz copiado al portapapeles.'), findsOneWidget);

      // Dejar que se cierre el SnackBar antes de interactuar con botones inferiores.
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      // Abrir Editar perfil.
      final editBtn = find.byKey(const ValueKey<String>('profile-edit-button'));
      await tester.ensureVisible(editBtn);
      await tester.tap(editBtn);
      await tester.pumpAndSettle();

      // Intentar cambiar a un @nombre ocupado (comprobación en vivo + al guardar).
      final saveButton = find.byKey(
        const ValueKey<String>('edit-profile-save-button'),
      );
      final usernameField = find.byKey(
        const ValueKey<String>('edit-profile-username-field'),
      );
      await tester.ensureVisible(usernameField);
      await tester.enterText(usernameField, 'OCUPADO');
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        find.byKey(const ValueKey<String>('username-status-taken')),
        findsOneWidget,
      );
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(
        find.text('Ese @nombre ya está en uso. Prueba con otro.'),
        findsOneWidget,
      );

      // Cambiar nombre de perfil, @nombre libre y descripción, comprobando vista previa live.
      final displayNameField = find.byKey(
        const ValueKey<String>('edit-profile-display-name-field'),
      );
      final bioField = find.byKey(
        const ValueKey<String>('edit-profile-bio-field'),
      );
      await tester.ensureVisible(displayNameField);
      await tester.enterText(displayNameField, 'Sergio Gamer');
      await tester.ensureVisible(usernameField);
      await tester.enterText(usernameField, 'Exenz_Dev');
      await tester.ensureVisible(bioField);
      await tester.enterText(
        bioField,
        'Fan de los RPG y los metroidvania clásicos.',
      );
      await tester.pumpAndSettle();

      // La tarjeta de vista previa ya refleja la descripción antes de pulsar Guardar.
      expect(
        find.byKey(const ValueKey<String>('profile-bio-text')),
        findsOneWidget,
      );

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(find.text('Sergio Gamer'), findsOneWidget);
      expect(find.text('@Exenz_Dev'), findsOneWidget);
      expect(
        find.text('Fan de los RPG y los metroidvania clásicos.'),
        findsOneWidget,
      );

      // Ir a Ajustes -> comprobar sesión activa, cambio de contraseña y eliminación.
      await tester.tap(find.byTooltip('Abrir ajustes'));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('settings-active-account-tile')),
        findsOneWidget,
      );
      expect(find.text('sergio@example.com'), findsOneWidget);

      // Cambiar contraseña desde Ajustes.
      final changePwdTile = find.byKey(
        const ValueKey<String>('settings-change-password-tile'),
      );
      await tester.ensureVisible(changePwdTile);
      await tester.tap(changePwdTile);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey<String>('change-password-current-field')),
        'ClaveActual123',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('change-password-new-field')),
        'NuevaClaveSegura1!',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('change-password-confirm-field')),
        'NuevaClaveSegura1!',
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('confirm-change-password-button')),
      );
      await tester.pumpAndSettle();

      expect(accountActions.changedPasswordTo, 'NuevaClaveSegura1!');
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      final deleteTile = find.byKey(
        const ValueKey<String>('settings-delete-account-tile'),
      );
      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pumpAndSettle();
      await tester.ensureVisible(deleteTile);
      await tester.tap(deleteTile);
      await tester.pumpAndSettle();

      final confirmFinder = find.byKey(
        const ValueKey<String>('confirm-delete-account-button'),
      );
      expect(tester.widget<FilledButton>(confirmFinder).onPressed, isNull);

      // 1. Solo @nombre -> sigue deshabilitado.
      await tester.enterText(
        find.byKey(const ValueKey<String>('delete-account-confirm-field')),
        'exenz_dev',
      );
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(confirmFinder).onPressed, isNull);

      // 2. @nombre + contraseña -> sigue deshabilitado sin la frase.
      await tester.enterText(
        find.byKey(const ValueKey<String>('delete-account-password-field')),
        'MiClaveSegura123',
      );
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(confirmFinder).onPressed, isNull);

      // 3. Con "ELIMINAR MI CUENTA" -> habilitado y envía la contraseña.
      await tester.enterText(
        find.byKey(const ValueKey<String>('delete-account-phrase-field')),
        'ELIMINAR MI CUENTA',
      );
      await tester.pumpAndSettle();

      expect(tester.widget<FilledButton>(confirmFinder).onPressed, isNotNull);
      await tester.tap(confirmFinder);
      await tester.pumpAndSettle();

      expect(accountActions.deleted, isTrue);
      expect(accountActions.deletedWithPassword, 'MiClaveSegura123');
    },
  );

  testWidgets(
    'shows profile avatar in bottom navigation bar and banner background when configured',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();
      final profileRepo = _FakeProfileRepository(
        const UserProfile(
          id: 'u-1',
          username: 'Exenz',
          displayName: 'Sergio',
          bio: 'Coleccionista de JRPG',
          avatarUrl: 'https://example.com/avatar.png',
          bannerUrl: 'https://example.com/banner.png',
        ),
      );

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
            currentAvatarUrlProvider.overrideWith((Ref ref) {
              return ref.watch(myProfileProvider).asData?.value?.avatarUrl;
            }),
          ],
          child: const BacklogApp(),
        ),
      );
      await tester.pumpAndSettle();

      // La barra de navegación muestra el avatar del usuario cuando existe.
      expect(
        find.byKey(const ValueKey<String>('nav-profile-avatar')),
        findsOneWidget,
      );

      // En la pestaña Perfil aparece la imagen de banner como fondo de la tarjeta.
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('profile-banner-image')),
        findsOneWidget,
      );
      expect(find.text('Coleccionista de JRPG'), findsOneWidget);
    },
  );

  testWidgets('prompts before discarding unsaved edits in EditProfileScreen', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final profileRepo = _FakeProfileRepository(
      const UserProfile(id: 'u-1', username: 'Exenz', displayName: 'Sergio'),
    );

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
    await tester.tap(find.byKey(const ValueKey<String>('profile-edit-button')));
    await tester.pumpAndSettle();

    final displayNameField = find.byKey(
      const ValueKey<String>('edit-profile-display-name-field'),
    );
    await tester.ensureVisible(displayNameField);
    await tester.enterText(displayNameField, 'Cambio sin guardar');
    await tester.pumpAndSettle();

    // Pulsar atrás con cambios sin guardar abre el diálogo de confirmación.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('¿Descartar cambios?'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey<String>('confirm-discard-profile-button')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sergio'), findsOneWidget);
  });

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

  testWidgets(
    'stages avatar and banner removal until saving and supports discarding (RF-04)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();
      final profileRepo = _FakeProfileRepository(
        const UserProfile(
          id: 'u-1',
          username: 'Exenz',
          displayName: 'Sergio',
          avatarUrl: 'https://example.com/avatar.png',
          bannerUrl: 'https://example.com/banner.png',
        ),
      );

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
      await tester.tap(find.byKey(const ValueKey<String>('profile-edit-button')));
      await tester.pumpAndSettle();

      // 1. Quitar foto y banner solo actualiza el borrador; no llama aún al repositorio.
      final removePhotoBtn = find.byKey(
        const ValueKey<String>('edit-profile-remove-photo-button'),
      );
      final removeBannerBtn = find.byKey(
        const ValueKey<String>('edit-profile-remove-banner-button'),
      );
      await tester.ensureVisible(removePhotoBtn);
      await tester.tap(removePhotoBtn);
      await tester.pumpAndSettle();

      await tester.ensureVisible(removeBannerBtn);
      await tester.tap(removeBannerBtn);
      await tester.pumpAndSettle();

      expect(profileRepo.removeAvatarCalls, 0);
      expect(profileRepo.removeBannerCalls, 0);
      expect(removePhotoBtn, findsNothing);
      expect(removeBannerBtn, findsNothing);

      // 2. Volver atrás pide confirmación y al descartar conserva foto y banner.
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('¿Descartar cambios?'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('confirm-discard-profile-button')),
      );
      await tester.pumpAndSettle();

      expect(profileRepo.removeAvatarCalls, 0);
      expect(profileRepo.removeBannerCalls, 0);
      expect(profileRepo.profile.avatarUrl, isNotNull);
      expect(profileRepo.profile.bannerUrl, isNotNull);

      // 3. Volver a Editar perfil, quitar foto y banner y confirmar con Guardar cambios.
      await tester.tap(find.byKey(const ValueKey<String>('profile-edit-button')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(removePhotoBtn);
      await tester.tap(removePhotoBtn);
      await tester.pumpAndSettle();

      await tester.ensureVisible(removeBannerBtn);
      await tester.tap(removeBannerBtn);
      await tester.pumpAndSettle();

      final saveButton = find.byKey(
        const ValueKey<String>('edit-profile-save-button'),
      );
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(profileRepo.removeAvatarCalls, 1);
      expect(profileRepo.removeBannerCalls, 1);
      expect(profileRepo.profile.avatarUrl, isNull);
      expect(profileRepo.profile.bannerUrl, isNull);
    },
  );
}
