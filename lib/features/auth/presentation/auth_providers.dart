import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_session.dart';
import '../../../core/config/supabase_provider.dart';
import '../../../core/errors/app_failure.dart';
import '../data/supabase_auth_repository.dart';
import '../domain/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) {
    return null;
  }
  return SupabaseAuthRepository(client);
});

final authStateStreamProvider = StreamProvider<AuthSessionUser?>((ref) async* {
  final repository = ref.watch(authRepositoryProvider);
  if (repository == null) {
    yield null;
    return;
  }
  yield repository.currentUser;
  yield* repository.watchAuthState();
});

class AuthController extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData<void>(null);

  AuthRepository _requireRepository() {
    final repository = ref.read(authRepositoryProvider);
    if (repository == null) {
      throw const AuthFailure(code: AuthFailureCode.notConfigured);
    }
    return repository;
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading<void>();
    try {
      await _requireRepository().signIn(email: email, password: password);
      state = const AsyncData<void>(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError<void>(error, stackTrace);
      return false;
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String username,
  }) async {
    state = const AsyncLoading<void>();
    try {
      await _requireRepository().signUp(
        email: email,
        password: password,
        username: username,
      );
      state = const AsyncData<void>(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError<void>(error, stackTrace);
      return false;
    }
  }

  Future<bool> sendPasswordResetEmail({required String email}) async {
    state = const AsyncLoading<void>();
    try {
      await _requireRepository().sendPasswordResetEmail(email: email);
      state = const AsyncData<void>(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError<void>(error, stackTrace);
      return false;
    }
  }

  void clearError() {
    if (state.hasError) {
      state = const AsyncData<void>(null);
    }
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AsyncValue<void>>(AuthController.new);
