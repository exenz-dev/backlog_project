import 'package:flutter/foundation.dart';

@immutable
class AppEnv {
  const AppEnv({required this.supabaseUrl, required this.supabaseAnonKey});

  factory AppEnv.fromEnvironment() {
    return const AppEnv(
      supabaseUrl: String.fromEnvironment(supabaseUrlKey),
      supabaseAnonKey: String.fromEnvironment(supabaseAnonKeyName),
    );
  }

  static const String supabaseUrlKey = 'SUPABASE_URL';
  static const String supabaseAnonKeyName = 'SUPABASE_ANON_KEY';

  final String supabaseUrl;
  final String supabaseAnonKey;

  List<String> get missingKeys {
    final missing = <String>[];
    if (supabaseUrl.trim().isEmpty) {
      missing.add(supabaseUrlKey);
    }
    if (supabaseAnonKey.trim().isEmpty) {
      missing.add(supabaseAnonKeyName);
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
