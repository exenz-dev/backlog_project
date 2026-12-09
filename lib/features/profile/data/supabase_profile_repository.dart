import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/validation/account_validators.dart';
import '../domain/avatar_file.dart';
import '../domain/profile_repository.dart';
import '../domain/user_profile.dart';

class SupabaseProfileRepository implements ProfileRepository {
  const SupabaseProfileRepository(this._client);

  static const String _profilesTable = 'profiles';
  static const String _avatarsBucket = 'avatars';
  static const String _bannersBucket = 'banners';
  static const String _profileColumns =
      'id, username, display_name, bio, avatar_url, banner_url, theme, created_at, updated_at';

  final SupabaseClient _client;

  @override
  Future<UserProfile?> getProfile(String userId) async {
    try {
      final data = await _client
          .from(_profilesTable)
          .select(_profileColumns)
          .eq('id', userId)
          .maybeSingle();
      if (data == null) {
        return null;
      }
      return UserProfile.fromMap(data);
    } catch (error) {
      throw mapProfileException(error);
    }
  }

  @override
  Future<bool> isUsernameAvailable(
    String username, {
    String? excludeUserId,
  }) async {
    final normalized = AccountValidators.normalizeUsername(username);
    if (AccountValidators.validateUsername(normalized) != null) {
      return false;
    }

    try {
      var query = _client
          .from(_profilesTable)
          .select('id')
          .eq('username_lower', normalized.toLowerCase());
      if (excludeUserId != null) {
        query = query.neq('id', excludeUserId);
      }
      final existing = await query.maybeSingle();
      return existing == null;
    } catch (error) {
      throw mapProfileException(error);
    }
  }

  @override
  Future<UserProfile> updateProfile({
    required String userId,
    required String username,
    required String displayName,
    required String bio,
  }) async {
    final normalizedUsername = AccountValidators.normalizeUsername(username);
    final normalizedDisplayName = displayName.trim();
    final normalizedBio = bio.trim();

    if (AccountValidators.validateUsername(normalizedUsername) != null) {
      throw const AuthFailure(code: AuthFailureCode.invalidUsername);
    }
    if (AccountValidators.validateDisplayName(normalizedDisplayName) != null) {
      throw const ValidationFailure(message: 'display_name_too_long');
    }
    if (AccountValidators.validateBio(normalizedBio) != null) {
      throw const ValidationFailure(message: 'bio_too_long');
    }

    try {
      final available = await isUsernameAvailable(
        normalizedUsername,
        excludeUserId: userId,
      );
      if (!available) {
        throw const AuthFailure(code: AuthFailureCode.usernameAlreadyTaken);
      }

      final updated = await _client
          .from(_profilesTable)
          .update(<String, dynamic>{
            'username': normalizedUsername,
            'display_name': normalizedDisplayName,
            'bio': normalizedBio,
          })
          .eq('id', userId)
          .select(_profileColumns)
          .single();

      return UserProfile.fromMap(updated);
    } on AppFailure {
      rethrow;
    } catch (error) {
      throw mapProfileException(error);
    }
  }

  @override
  Future<UserProfile> uploadAvatar({
    required String userId,
    required AvatarFile file,
  }) {
    return _uploadProfileImage(
      userId: userId,
      file: file,
      bucket: _avatarsBucket,
      column: 'avatar_url',
      prefix: 'avatar',
    );
  }

  @override
  Future<UserProfile> removeAvatar({required String userId}) {
    return _removeProfileImage(
      userId: userId,
      bucket: _avatarsBucket,
      column: 'avatar_url',
    );
  }

  @override
  Future<UserProfile> uploadBanner({
    required String userId,
    required AvatarFile file,
  }) {
    return _uploadProfileImage(
      userId: userId,
      file: file,
      bucket: _bannersBucket,
      column: 'banner_url',
      prefix: 'banner',
    );
  }

  @override
  Future<UserProfile> removeBanner({required String userId}) {
    return _removeProfileImage(
      userId: userId,
      bucket: _bannersBucket,
      column: 'banner_url',
    );
  }

  Future<UserProfile> _uploadProfileImage({
    required String userId,
    required AvatarFile file,
    required String bucket,
    required String column,
    required String prefix,
  }) async {
    final validationError = AccountValidators.validateAvatar(
      sizeInBytes: file.bytes.length,
      fileName: file.fileName,
      declaredMimeType: file.mimeType,
    );
    if (validationError != null) {
      throw ValidationFailure(message: validationError.name);
    }

    final resolvedMime = AccountValidators.resolveAvatarMimeType(
      fileName: file.fileName,
      declaredMimeType: file.mimeType,
    )!;
    final extension = AccountValidators.extensionForMimeType(resolvedMime);
    final objectPath =
        '$userId/${prefix}_${DateTime.now().millisecondsSinceEpoch}.$extension';

    try {
      final existingFiles = await _client.storage
          .from(bucket)
          .list(path: userId);

      await _client.storage.from(bucket).uploadBinary(
            objectPath,
            file.bytes,
            fileOptions: FileOptions(
              contentType: resolvedMime,
              cacheControl: '3600',
              upsert: true,
            ),
          );

      final publicUrl = _client.storage.from(bucket).getPublicUrl(objectPath);

      final updated = await _client
          .from(_profilesTable)
          .update(<String, dynamic>{column: publicUrl})
          .eq('id', userId)
          .select(_profileColumns)
          .single();

      final stalePaths = existingFiles
          .map((FileObject item) => '$userId/${item.name}')
          .where((String path) => path != objectPath)
          .toList();
      if (stalePaths.isNotEmpty) {
        try {
          await _client.storage.from(bucket).remove(stalePaths);
        } catch (_) {
          // No bloqueamos la actualización si falla la limpieza de archivos previos.
        }
      }

      return UserProfile.fromMap(updated);
    } on AppFailure {
      rethrow;
    } catch (error) {
      throw mapProfileException(error);
    }
  }

  Future<UserProfile> _removeProfileImage({
    required String userId,
    required String bucket,
    required String column,
  }) async {
    try {
      final existingFiles = await _client.storage
          .from(bucket)
          .list(path: userId);
      final paths = existingFiles
          .map((FileObject item) => '$userId/${item.name}')
          .toList();
      if (paths.isNotEmpty) {
        await _client.storage.from(bucket).remove(paths);
      }

      final updated = await _client
          .from(_profilesTable)
          .update(<String, dynamic>{column: null})
          .eq('id', userId)
          .select(_profileColumns)
          .single();

      return UserProfile.fromMap(updated);
    } on AppFailure {
      rethrow;
    } catch (error) {
      throw mapProfileException(error);
    }
  }

  @override
  Future<void> updateThemePreference({
    required String userId,
    required String? themeId,
  }) async {
    try {
      await _client
          .from(_profilesTable)
          .update(<String, dynamic>{'theme': themeId})
          .eq('id', userId);
    } catch (error) {
      throw mapProfileException(error);
    }
  }
}

AppFailure mapProfileException(Object error) {
  if (error is AppFailure) {
    return error;
  }
  if (error is SocketException ||
      error is TimeoutException ||
      error.runtimeType.toString().contains('ClientException')) {
    return NetworkFailure(message: error.toString(), cause: error);
  }
  if (error is PostgrestException) {
    if (error.code == '23505') {
      return AuthFailure(
        code: AuthFailureCode.usernameAlreadyTaken,
        message: error.message,
        cause: error,
      );
    }
    if (error.code == '23514' && error.message.contains('username')) {
      return AuthFailure(
        code: AuthFailureCode.invalidUsername,
        message: error.message,
        cause: error,
      );
    }
    return ServerFailure(message: error.message, cause: error);
  }
  if (error is StorageException) {
    return StorageFailure(message: error.message, cause: error);
  }
  return UnknownFailure(message: error.toString(), cause: error);
}
