import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/auth/auth_session.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/validation/account_validators.dart';
import '../domain/auth_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  const SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  AuthSessionUser? _mapUser(User? user) {
    if (user == null) {
      return null;
    }
    return AuthSessionUser(id: user.id, email: user.email ?? '');
  }

  @override
  AuthSessionUser? get currentUser => _mapUser(_client.auth.currentUser);

  @override
  Stream<AuthSessionUser?> watchAuthState() {
    return _client.auth.onAuthStateChange.map(
      (AuthState event) => _mapUser(event.session?.user),
    );
  }

  @override
  Future<bool> isUsernameAvailable(String username) async {
    final normalized = AccountValidators.normalizeUsername(username);
    if (AccountValidators.validateUsername(normalized) != null) {
      return false;
    }
    try {
      final existing = await _client
          .from('profiles')
          .select('id')
          .eq('username_lower', normalized.toLowerCase())
          .maybeSingle();
      return existing == null;
    } catch (error) {
      throw mapAuthException(error);
    }
  }

  @override
  Future<AuthSessionUser> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    final normalizedEmail = email.trim();
    final normalizedUsername = AccountValidators.normalizeUsername(username);

    if (AccountValidators.validateUsername(normalizedUsername) != null) {
      throw const AuthFailure(code: AuthFailureCode.invalidUsername);
    }

    try {
      final existing = await _client
          .from('profiles')
          .select('id')
          .eq('username_lower', normalizedUsername.toLowerCase())
          .maybeSingle();

      if (existing != null) {
        throw const AuthFailure(code: AuthFailureCode.usernameAlreadyTaken);
      }

      final response = await _client.auth.signUp(
        email: normalizedEmail,
        password: password,
        data: <String, dynamic>{
          'username': normalizedUsername,
          'display_name': normalizedUsername,
          'privacy_consent': true,
        },
      );

      final user = _mapUser(response.user);
      if (user == null) {
        throw const AuthFailure(code: AuthFailureCode.unknown);
      }
      return user;
    } on AppFailure {
      rethrow;
    } catch (error) {
      throw mapAuthException(error);
    }
  }

  @override
  Future<AuthSessionUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final user = _mapUser(response.user);
      if (user == null) {
        throw const AuthFailure(code: AuthFailureCode.invalidCredentials);
      }
      return user;
    } on AppFailure {
      rethrow;
    } catch (error) {
      throw mapAuthException(error);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (error) {
      throw mapAuthException(error);
    }
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _client.auth.resetPasswordForEmail(email.trim());
    } catch (error) {
      throw mapAuthException(error);
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _client.auth.currentUser;
    final email = user?.email;
    if (user == null || email == null || email.isEmpty) {
      throw const AuthFailure(code: AuthFailureCode.unauthenticated);
    }
    if (AccountValidators.validatePassword(newPassword) != null) {
      throw const AuthFailure(code: AuthFailureCode.weakPassword);
    }

    try {
      try {
        await _client.auth.signInWithPassword(
          email: email,
          password: currentPassword,
        );
      } on AuthException catch (authError) {
        final code = (authError.code ?? '').toLowerCase();
        final message = authError.message.toLowerCase();
        if (code == 'invalid_credentials' ||
            message.contains('invalid login credentials')) {
          throw const AuthFailure(code: AuthFailureCode.invalidPassword);
        }
        rethrow;
      }

      await _client.auth.updateUser(UserAttributes(password: newPassword));
    } on AppFailure {
      rethrow;
    } catch (error) {
      throw mapAuthException(error);
    }
  }

  @override
  Future<String> exportMyData() async {
    final session = _client.auth.currentSession;
    if (session == null) {
      throw const AuthFailure(code: AuthFailureCode.unauthenticated);
    }

    try {
      final response = await _client.functions.invoke(
        'export-my-data',
        method: HttpMethod.post,
      );

      if (response.status < 200 || response.status >= 300) {
        throw ServerFailure(
          message: 'export-my-data returned status ${response.status}',
        );
      }

      final payload = response.data is Map && (response.data as Map).containsKey('data')
          ? (response.data as Map)['data']
          : response.data;
      return const JsonEncoder.withIndent('  ').convert(payload);
    } on AppFailure {
      rethrow;
    } catch (error) {
      throw mapAuthException(error);
    }
  }

  @override
  Future<void> deleteAccount({required String password}) async {
    final session = _client.auth.currentSession;
    if (session == null) {
      throw const AuthFailure(code: AuthFailureCode.unauthenticated);
    }

    try {
      final response = await _client.functions.invoke(
        'delete-account',
        method: HttpMethod.post,
        body: <String, dynamic>{
          'password': password,
          'confirmation': AccountValidators.deleteAccountConfirmationPhrase,
        },
      );

      if (response.status == 403) {
        throw const AuthFailure(code: AuthFailureCode.invalidPassword);
      }

      if (response.status < 200 || response.status >= 300) {
        throw ServerFailure(
          message: 'delete-account returned status ${response.status}',
        );
      }

      try {
        await _client.auth.signOut(scope: SignOutScope.local);
      } catch (_) {
        // La cuenta ya fue borrada en el servidor; ignoramos errores al limpiar sesión local.
      }
    } on AppFailure {
      rethrow;
    } catch (error) {
      throw mapAuthException(error);
    }
  }
}

AppFailure mapAuthException(Object error) {
  if (error is AppFailure) {
    return error;
  }
  if (error is SocketException ||
      error is TimeoutException ||
      error.runtimeType.toString().contains('ClientException')) {
    return NetworkFailure(message: error.toString(), cause: error);
  }
  if (error is AuthRetryableFetchException) {
    return NetworkFailure(message: error.message, cause: error);
  }
  if (error is AuthException) {
    final code = (error.code ?? '').toLowerCase();
    final message = error.message.toLowerCase();

    if (code == 'user_already_exists' ||
        code == 'email_exists' ||
        message.contains('already registered') ||
        message.contains('already exists')) {
      return AuthFailure(
        code: AuthFailureCode.emailAlreadyInUse,
        message: error.message,
        cause: error,
      );
    }
    if (code == 'invalid_credentials' ||
        message.contains('invalid login credentials')) {
      return AuthFailure(
        code: AuthFailureCode.invalidCredentials,
        message: error.message,
        cause: error,
      );
    }
    if (code == 'weak_password' || message.contains('password should be')) {
      return AuthFailure(
        code: AuthFailureCode.weakPassword,
        message: error.message,
        cause: error,
      );
    }
    if (code == 'over_request_rate_limit' ||
        code == 'over_email_send_rate_limit' ||
        error.statusCode == '429' ||
        message.contains('rate limit')) {
      return AuthFailure(
        code: AuthFailureCode.rateLimited,
        message: error.message,
        cause: error,
      );
    }
    if (message.contains('profiles_username_lower_unique') ||
        message.contains('duplicate key') ||
        message.contains('database error saving new user')) {
      return AuthFailure(
        code: AuthFailureCode.usernameAlreadyTaken,
        message: error.message,
        cause: error,
      );
    }
    if (message.contains('invalid_username')) {
      return AuthFailure(
        code: AuthFailureCode.invalidUsername,
        message: error.message,
        cause: error,
      );
    }
    return AuthFailure(
      code: AuthFailureCode.unknown,
      message: error.message,
      cause: error,
    );
  }
  if (error is PostgrestException) {
    if (error.code == '23505') {
      return AuthFailure(
        code: AuthFailureCode.usernameAlreadyTaken,
        message: error.message,
        cause: error,
      );
    }
    return ServerFailure(message: error.message, cause: error);
  }
  if (error is FunctionException) {
    if (error.status == 401) {
      return AuthFailure(
        code: AuthFailureCode.unauthenticated,
        message: error.reasonPhrase ?? 'Unauthorized',
        cause: error,
      );
    }
    if (error.status == 403) {
      return AuthFailure(
        code: AuthFailureCode.invalidPassword,
        message: error.reasonPhrase ?? 'Invalid password',
        cause: error,
      );
    }
    return ServerFailure(
      message: error.reasonPhrase ?? 'Function error',
      cause: error,
    );
  }
  return UnknownFailure(message: error.toString(), cause: error);
}
