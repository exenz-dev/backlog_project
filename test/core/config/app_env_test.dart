import 'package:backlog_project/core/config/app_env.dart';
import 'package:backlog_project/core/config/supabase_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppEnv', () {
    test('detects missing keys when empty', () {
      const env = AppEnv(supabaseUrl: '', supabasePublishableKey: '');

      expect(env.hasAllKeys, isFalse);
      expect(
        env.missingKeys,
        equals(<String>[
          AppEnv.supabaseUrlKey,
          AppEnv.supabasePublishableKeyName,
        ]),
      );
      expect(env.isSupabaseConfigured, isFalse);
    });

    test('detects invalid URL scheme or missing host', () {
      const invalidScheme = AppEnv(
        supabaseUrl: 'ftp://example.com',
        supabasePublishableKey: 'publishable-key',
      );
      const missingHost = AppEnv(
        supabaseUrl: 'https://',
        supabasePublishableKey: 'publishable-key',
      );

      expect(invalidScheme.hasAllKeys, isTrue);
      expect(invalidScheme.hasValidSupabaseUrl, isFalse);
      expect(invalidScheme.isSupabaseConfigured, isFalse);

      expect(missingHost.hasValidSupabaseUrl, isFalse);
      expect(missingHost.isSupabaseConfigured, isFalse);
    });

    test('accepts valid HTTPS URL and non-empty key', () {
      const env = AppEnv(
        supabaseUrl: 'https://project.supabase.co',
        supabasePublishableKey: 'public-publishable-key',
      );

      expect(env.hasAllKeys, isTrue);
      expect(env.hasValidSupabaseUrl, isTrue);
      expect(env.isSupabaseConfigured, isTrue);
    });
  });

  group('initializeSupabase', () {
    test('returns missingConfig when keys are absent', () async {
      const env = AppEnv(supabaseUrl: '', supabasePublishableKey: '');

      final status = await initializeSupabase(env);

      expect(status.state, SupabaseConnectionState.missingConfig);
      expect(status.isConfigured, isFalse);
      expect(
        status.missingKeys,
        equals(<String>[
          AppEnv.supabaseUrlKey,
          AppEnv.supabasePublishableKeyName,
        ]),
      );
    });

    test('returns invalidConfig when URL is malformed', () async {
      const env = AppEnv(
        supabaseUrl: 'not-a-valid-url',
        supabasePublishableKey: 'public-publishable-key',
      );

      final status = await initializeSupabase(env);

      expect(status.state, SupabaseConnectionState.invalidConfig);
      expect(status.isConfigured, isFalse);
    });
  });
}
