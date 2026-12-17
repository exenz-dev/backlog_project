import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

@immutable
class AuthSessionUser {
  const AuthSessionUser({required this.id, required this.email});

  final String id;
  final String email;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AuthSessionUser && other.id == id && other.email == email;
  }

  @override
  int get hashCode => Object.hash(id, email);
}

/// Contrato de sesión actual expuesto a otros módulos sin acoplar con
/// los detalles internos de `features/auth`.
final authSessionProvider = Provider<AuthSessionUser?>((ref) => null);

/// `@nombre` del usuario autenticado (cuando el perfil está cargado),
/// expuesto como contrato de solo lectura para módulos como `settings`.
final currentUsernameProvider = Provider<String?>((ref) => null);

/// URL de la foto de perfil del usuario autenticado (si ha establecido una),
/// expuesto como contrato de solo lectura para la barra de navegación.
final currentAvatarUrlProvider = Provider<String?>((ref) => null);

/// Puerto desacoplado para que otros módulos (como `settings`) ejecuten
/// acciones de cuenta sin importar implementaciones internas de `auth`.
abstract interface class AccountActionsPort {
  Future<void> signOut();
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
  Future<String> exportMyData();
  Future<void> deleteAccount({required String password});
}

final accountActionsPortProvider = Provider<AccountActionsPort?>((ref) => null);

/// Puerto desacoplado para sincronizar el tema elegido con el perfil remoto
/// cuando hay sesión iniciada, sin acoplar `settings` con `profile`.
abstract interface class RemoteThemeSyncPort {
  Future<void> syncTheme(String? themeId);
}

final remoteThemeSyncPortProvider = Provider<RemoteThemeSyncPort?>(
  (ref) => null,
);
