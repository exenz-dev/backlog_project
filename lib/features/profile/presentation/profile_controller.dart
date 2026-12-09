import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/auth/auth_session.dart';
import '../../../core/config/supabase_provider.dart';
import '../../../core/errors/app_failure.dart';
import '../data/supabase_profile_repository.dart';
import '../domain/avatar_file.dart';
import '../domain/profile_repository.dart';
import '../domain/user_profile.dart';

final profileRepositoryProvider = Provider<ProfileRepository?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) {
    return null;
  }
  return SupabaseProfileRepository(client);
});

final imagePickerProvider = Provider<ImagePicker>((ref) => ImagePicker());

class MyProfileController extends AsyncNotifier<UserProfile?> {
  @override
  Future<UserProfile?> build() async {
    final session = ref.watch(authSessionProvider);
    if (session == null) {
      return null;
    }

    final repository = ref.watch(profileRepositoryProvider);
    if (repository == null) {
      throw const AuthFailure(code: AuthFailureCode.notConfigured);
    }

    return repository.getProfile(session.id);
  }

  Future<void> refreshProfile() async {
    ref.invalidateSelf();
    await future;
  }

  Future<UserProfile> updateProfile({
    required String username,
    required String displayName,
    required String bio,
  }) async {
    final session = ref.read(authSessionProvider);
    final repository = ref.read(profileRepositoryProvider);
    if (session == null) {
      throw const AuthFailure(code: AuthFailureCode.unauthenticated);
    }
    if (repository == null) {
      throw const AuthFailure(code: AuthFailureCode.notConfigured);
    }

    final updated = await repository.updateProfile(
      userId: session.id,
      username: username,
      displayName: displayName,
      bio: bio,
    );
    state = AsyncData<UserProfile?>(updated);
    return updated;
  }

  Future<UserProfile> uploadAvatar(AvatarFile file) async {
    final session = ref.read(authSessionProvider);
    final repository = ref.read(profileRepositoryProvider);
    if (session == null) {
      throw const AuthFailure(code: AuthFailureCode.unauthenticated);
    }
    if (repository == null) {
      throw const AuthFailure(code: AuthFailureCode.notConfigured);
    }

    final updated = await repository.uploadAvatar(
      userId: session.id,
      file: file,
    );
    state = AsyncData<UserProfile?>(updated);
    return updated;
  }

  Future<UserProfile> removeAvatar() async {
    final session = ref.read(authSessionProvider);
    final repository = ref.read(profileRepositoryProvider);
    if (session == null) {
      throw const AuthFailure(code: AuthFailureCode.unauthenticated);
    }
    if (repository == null) {
      throw const AuthFailure(code: AuthFailureCode.notConfigured);
    }

    final updated = await repository.removeAvatar(userId: session.id);
    state = AsyncData<UserProfile?>(updated);
    return updated;
  }

  Future<UserProfile> uploadBanner(AvatarFile file) async {
    final session = ref.read(authSessionProvider);
    final repository = ref.read(profileRepositoryProvider);
    if (session == null) {
      throw const AuthFailure(code: AuthFailureCode.unauthenticated);
    }
    if (repository == null) {
      throw const AuthFailure(code: AuthFailureCode.notConfigured);
    }

    final updated = await repository.uploadBanner(
      userId: session.id,
      file: file,
    );
    state = AsyncData<UserProfile?>(updated);
    return updated;
  }

  Future<UserProfile> removeBanner() async {
    final session = ref.read(authSessionProvider);
    final repository = ref.read(profileRepositoryProvider);
    if (session == null) {
      throw const AuthFailure(code: AuthFailureCode.unauthenticated);
    }
    if (repository == null) {
      throw const AuthFailure(code: AuthFailureCode.notConfigured);
    }

    final updated = await repository.removeBanner(userId: session.id);
    state = AsyncData<UserProfile?>(updated);
    return updated;
  }
}

final myProfileProvider =
    AsyncNotifierProvider<MyProfileController, UserProfile?>(
      MyProfileController.new,
    );
