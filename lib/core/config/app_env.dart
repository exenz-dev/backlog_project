import 'package:flutter/foundation.dart';

@immutable
class AppEnv {
  const AppEnv({
    required this.supabaseUrl,
    required this.supabasePublishableKey,
  });

  factory AppEnv.fromEnvironment() {
    const publishableKey = String.fromEnvironment(supabasePublishableKeyName);
    const legacyAnonKey = String.fromEnvironment(legacySupabaseAnonKeyName);
    return AppEnv(
      supabaseUrl: const String.fromEnvironment(supabaseUrlKey),
      supabasePublishableKey:
          publishableKey.isNotEmpty ? publishableKey : legacyAnonKey,
    );
  }

  static const String supabaseUrlKey = 'SUPABASE_URL';
  static const String supabasePublishableKeyName = 'SUPABASE_PUBLISHABLE_KEY';
  static const String legacySupabaseAnonKeyName = 'SUPABASE_ANON_KEY';

  final String supabaseUrl;
  final String supabasePublishableKey;

  List<String> get missingKeys {
    final missing = <String>[];
    if (supabaseUrl.trim().isEmpty) {
      missing.add(supabaseUrlKey);
    }
    if (supabasePublishableKey.trim().isEmpty) {
      missing.add(supabasePublishableKeyName);
    }
    return List<String>.unmodifiable(missing);
  }

  bool get hasAllKeys => missingKeys.isEmpty;

  bool get hasValidSupabaseUrl {
    final uri = Uri.tryParse(supabaseUrl.trim());
    if (uri == null) {
      return false;
    }
    final validScheme = uri.scheme == 'https' || uri.scheme == 'http';
    return validScheme && uri.host.isNotEmpty;
  }

  bool get isSupabaseConfigured => hasAllKeys && hasValidSupabaseUrl;
}
