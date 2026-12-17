import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/auth/auth_session.dart';
import '../../../core/config/shared_preferences_provider.dart';
import '../../../core/config/supabase_provider.dart';
import '../../../core/errors/app_failure.dart';
import '../data/shared_prefs_profile_cache.dart';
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

final profileLocalCacheProvider = Provider<ProfileLocalCache>((ref) {
  SharedPreferences? prefs;
  try {
    prefs = ref.watch(sharedPreferencesProvider);
  } catch (_) {
    prefs = null;
  }
  return ProfileLocalCache(prefs);
});

final imagePickerProvider = Provider<ImagePicker>((ref) => ImagePicker());

class MyProfileController extends AsyncNotifier<UserProfile?> {
  @override
  Future<UserProfile?> build() async {
    var disposed = false;
    ref.onDispose(() => disposed = true);

    ref.listen<AuthSessionUser?>(authSessionProvider, (
      AuthSessionUser? previous,
      AuthSessionUser? next,
    ) {
      if (previous != null && next == null) {
        ref.read(profileLocalCacheProvider).clear(previous.id);
      }
    });

    final session = ref.watch(authSessionProvider);
    if (session == null) {
      return null;
    }

    final repository = ref.watch(profileRepositoryProvider);
    if (repository == null) {
      throw const AuthFailure(code: AuthFailureCode.notConfigured);
    }

    final cache = ref.watch(profileLocalCacheProvider);
    final cached = cache.load(session.id);
    if (cached != null) {
      unawaited(
        _revalidateInBackground(
          userId: session.id,
          repository: repository,
          cache: cache,
          isDisposed: () => disposed,
        ),
      );
      return cached;
    }

    final remote = await repository.getProfile(session.id);
    if (remote != null) {
      await cache.save(remote);
    }
    return remote;
  }

  Future<void> _revalidateInBackground({
    required String userId,
    required ProfileRepository repository,
    required ProfileLocalCache cache,
    required bool Function() isDisposed,
  }) async {
    try {
      final fresh = await repository.getProfile(userId);
      if (isDisposed() || fresh == null) {
        return;
      }
      await cache.save(fresh);
      if (!isDisposed()) {
        state = AsyncData<UserProfile?>(fresh);
      }
    } catch (_) {
      // Mantiene la copia local en pantalla si falla la revalidación silenciosa.
    }
  }

  Future<void> refreshProfile() async {
    final session = ref.read(authSessionProvider);
    final repository = ref.read(profileRepositoryProvider);
    if (session == null) {
      state = const AsyncData<UserProfile?>(null);
      return;
    }
    if (repository == null) {
      return;
    }
    try {
      final fresh = await repository.getProfile(session.id);
      if (fresh != null) {
        await ref.read(profileLocalCacheProvider).save(fresh);
      }
      state = AsyncData<UserProfile?>(fresh);
    } catch (error, stackTrace) {
      state = AsyncError<UserProfile?>(error, stackTrace);
    }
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
    await ref.read(profileLocalCacheProvider).save(updated);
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
    await ref.read(profileLocalCacheProvider).save(updated);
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
    await ref.read(profileLocalCacheProvider).save(updated);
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
    await ref.read(profileLocalCacheProvider).save(updated);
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
    await ref.read(profileLocalCacheProvider).save(updated);
    state = AsyncData<UserProfile?>(updated);
    return updated;
  }
}

final myProfileProvider =
    AsyncNotifierProvider<MyProfileController, UserProfile?>(
      MyProfileController.new,
    );
