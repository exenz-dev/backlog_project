import '../../../core/auth/auth_session.dart';

abstract interface class AuthRepository implements AccountActionsPort {
  Stream<AuthSessionUser?> watchAuthState();

  AuthSessionUser? get currentUser;

  Future<bool> isUsernameAvailable(String username);

  Future<AuthSessionUser> signUp({
    required String email,
    required String password,
    required String username,
  });

  Future<AuthSessionUser> signIn({
    required String email,
    required String password,
  });

  @override
  Future<void> signOut();

  Future<void> sendPasswordResetEmail({required String email});

  @override
  Future<void> deleteAccount({required String password});
}
