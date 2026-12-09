import 'package:backlog_project/core/validation/account_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AccountValidators', () {
    test('validates email format', () {
      expect(AccountValidators.validateEmail(''), EmailValidationError.empty);
      expect(
        AccountValidators.validateEmail('invalid-email'),
        EmailValidationError.invalid,
      );
      expect(AccountValidators.validateEmail('user@example.com'), isNull);
    });

    test('validates password minimum length of 8 characters', () {
      expect(
        AccountValidators.validatePassword(''),
        PasswordValidationError.empty,
      );
      expect(
        AccountValidators.validatePassword('1234567'),
        PasswordValidationError.tooShort,
      );
      expect(AccountValidators.validatePassword('12345678'), isNull);
    });

    test('evaluates password strength levels', () {
      expect(
        AccountValidators.evaluatePasswordStrength('abc'),
        PasswordStrength.weak,
      );
      expect(
        AccountValidators.evaluatePasswordStrength('password'),
        PasswordStrength.weak,
      );
      expect(
        AccountValidators.evaluatePasswordStrength('Password1'),
        PasswordStrength.fair,
      );
      expect(
        AccountValidators.evaluatePasswordStrength('StrongPass123!'),
        PasswordStrength.strong,
      );
    });

    test('validates username rules (3-20 chars, alphanumeric + underscore)', () {
      expect(
        AccountValidators.validateUsername(''),
        UsernameValidationError.empty,
      );
      expect(
        AccountValidators.validateUsername('ab'),
        UsernameValidationError.invalidFormat,
      );
      expect(
        AccountValidators.validateUsername('a' * 21),
        UsernameValidationError.invalidFormat,
      );
      expect(
        AccountValidators.validateUsername('bad-name!'),
        UsernameValidationError.invalidFormat,
      );
      expect(AccountValidators.validateUsername('@Jugador_01'), isNull);
      expect(
        AccountValidators.normalizeUsername('  @Jugador_01  '),
        'Jugador_01',
      );
    });

    test('validates display name max length', () {
      expect(AccountValidators.validateDisplayName(''), isNull);
      expect(AccountValidators.validateDisplayName('Jugador Libre'), isNull);
      expect(
        AccountValidators.validateDisplayName('a' * 51),
        DisplayNameValidationError.tooLong,
      );
    });

    test('validates bio max length of 250 characters', () {
      expect(AccountValidators.validateBio(''), isNull);
      expect(AccountValidators.validateBio('a' * 250), isNull);
      expect(
        AccountValidators.validateBio('a' * 251),
        BioValidationError.tooLong,
      );
    });

    test('validates avatar format (JPG/PNG/WebP) and max 5 MB size', () {
      expect(
        AccountValidators.validateAvatar(
          sizeInBytes: 1024,
          fileName: 'photo.jpg',
        ),
        isNull,
      );
      expect(
        AccountValidators.validateAvatar(
          sizeInBytes: 2048,
          fileName: 'avatar.webp',
        ),
        isNull,
      );
      expect(
        AccountValidators.validateAvatar(
          sizeInBytes: 1024,
          fileName: 'anim.gif',
          declaredMimeType: 'image/gif',
        ),
        AvatarValidationError.invalidFormat,
      );
      expect(
        AccountValidators.validateAvatar(
          sizeInBytes: AccountValidators.maxAvatarSizeBytes + 1,
          fileName: 'huge.png',
          declaredMimeType: 'image/png',
        ),
        AvatarValidationError.tooLarge,
      );
    });
  });
}
