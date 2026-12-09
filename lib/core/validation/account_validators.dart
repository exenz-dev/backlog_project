enum EmailValidationError { empty, invalid }

enum PasswordValidationError { empty, tooShort }

enum PasswordStrength { weak, fair, strong }

enum UsernameValidationError { empty, invalidFormat }

enum DisplayNameValidationError { tooLong }

enum BioValidationError { tooLong }

enum AvatarValidationError { invalidFormat, tooLarge }

abstract final class AccountValidators {
  static const int minUsernameLength = 3;
  static const int maxUsernameLength = 20;
  static const int minPasswordLength = 8;
  static const int maxDisplayNameLength = 50;
  static const int maxBioLength = 250;
  static const int maxAvatarSizeBytes = 5 * 1024 * 1024;
  static const String deleteAccountConfirmationPhrase = 'ELIMINAR MI CUENTA';

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static final RegExp _usernameRegex = RegExp(r'^[A-Za-z0-9_]{3,20}$');

  static const Map<String, String> allowedAvatarMimeTypes = <String, String>{
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
  };

  static String normalizeUsername(String raw) {
    final trimmed = raw.trim();
    if (trimmed.startsWith('@')) {
      return trimmed.substring(1).trim();
    }
    return trimmed;
  }

  static EmailValidationError? validateEmail(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return EmailValidationError.empty;
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return EmailValidationError.invalid;
    }
    return null;
  }

  static PasswordValidationError? validatePassword(String raw) {
    if (raw.isEmpty) {
      return PasswordValidationError.empty;
    }
    if (raw.length < minPasswordLength) {
      return PasswordValidationError.tooShort;
    }
    return null;
  }

  static PasswordStrength evaluatePasswordStrength(String raw) {
    if (raw.length < minPasswordLength) {
      return PasswordStrength.weak;
    }
    var categories = 0;
    if (RegExp(r'[a-z]').hasMatch(raw)) {
      categories++;
    }
    if (RegExp(r'[A-Z]').hasMatch(raw)) {
      categories++;
    }
    if (RegExp(r'[0-9]').hasMatch(raw)) {
      categories++;
    }
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(raw)) {
      categories++;
    }
    if ((raw.length >= 10 && categories >= 3) ||
        (raw.length >= 14 && categories >= 2)) {
      return PasswordStrength.strong;
    }
    if (categories >= 2 || raw.length >= 12) {
      return PasswordStrength.fair;
    }
    return PasswordStrength.weak;
  }

  static UsernameValidationError? validateUsername(String raw) {
    final normalized = normalizeUsername(raw);
    if (normalized.isEmpty) {
      return UsernameValidationError.empty;
    }
    if (!_usernameRegex.hasMatch(normalized)) {
      return UsernameValidationError.invalidFormat;
    }
    return null;
  }

  static DisplayNameValidationError? validateDisplayName(String raw) {
    if (raw.trim().length > maxDisplayNameLength) {
      return DisplayNameValidationError.tooLong;
    }
    return null;
  }

  static BioValidationError? validateBio(String raw) {
    if (raw.trim().length > maxBioLength) {
      return BioValidationError.tooLong;
    }
    return null;
  }

  static String? resolveAvatarMimeType({
    required String fileName,
    String? declaredMimeType,
  }) {
    final normalizedMime = declaredMimeType?.toLowerCase().trim();
    if (normalizedMime != null &&
        allowedAvatarMimeTypes.values.contains(normalizedMime)) {
      return normalizedMime;
    }

    final dotIndex = fileName.lastIndexOf('.');
    if (dotIndex == -1 || dotIndex == fileName.length - 1) {
      return null;
    }
    final extension = fileName.substring(dotIndex + 1).toLowerCase();
    return allowedAvatarMimeTypes[extension];
  }

  static String extensionForMimeType(String mimeType) {
    return switch (mimeType.toLowerCase()) {
      'image/jpeg' => 'jpg',
      'image/png' => 'png',
      'image/webp' => 'webp',
      _ => 'jpg',
    };
  }

  static AvatarValidationError? validateAvatar({
    required int sizeInBytes,
    required String fileName,
    String? declaredMimeType,
  }) {
    final resolvedMime = resolveAvatarMimeType(
      fileName: fileName,
      declaredMimeType: declaredMimeType,
    );
    if (resolvedMime == null) {
      return AvatarValidationError.invalidFormat;
    }
    if (sizeInBytes <= 0 || sizeInBytes > maxAvatarSizeBytes) {
      return AvatarValidationError.tooLarge;
    }
    return null;
  }
}
