import 'avatar_file.dart';
import 'user_profile.dart';

abstract interface class ProfileRepository {
  Future<UserProfile?> getProfile(String userId);

  Future<bool> isUsernameAvailable(String username, {String? excludeUserId});

  Future<UserProfile> updateProfile({
    required String userId,
    required String username,
    required String displayName,
    required String bio,
  });

  Future<UserProfile> uploadAvatar({
    required String userId,
    required AvatarFile file,
  });

  Future<UserProfile> removeAvatar({required String userId});

  Future<UserProfile> uploadBanner({
    required String userId,
    required AvatarFile file,
  });

  Future<UserProfile> removeBanner({required String userId});

  Future<void> updateThemePreference({
    required String userId,
    required String? themeId,
  });
}
