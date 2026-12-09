import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_env.dart';

enum SupabaseConnectionState {
  configured,
  missingConfig,
  invalidConfig,
  initializationError,
}

@immutable
class SupabaseStatus {
  const SupabaseStatus({
    required this.state,
    this.missingKeys = const <String>[],
    this.error,
  });

  const SupabaseStatus.configured() : this(state: SupabaseConnectionState.configured);

  const SupabaseStatus.missingConfig(List<String> missingKeys)
    : this(
        state: SupabaseConnectionState.missingConfig,
        missingKeys: missingKeys,
      );

  const SupabaseStatus.invalidConfig()
    : this(state: SupabaseConnectionState.invalidConfig);

  const SupabaseStatus.initializationError(Object error)
    : this(
        state: SupabaseConnectionState.initializationError,
        error: error,
      );

  final SupabaseConnectionState state;
  final List<String> missingKeys;
  final Object? error;

  bool get isConfigured => state == SupabaseConnectionState.configured;
}

Future<SupabaseStatus> initializeSupabase(AppEnv env) async {
  if (!env.hasAllKeys) {
    return SupabaseStatus.missingConfig(env.missingKeys);
  }
  if (!env.hasValidSupabaseUrl) {
    return const SupabaseStatus.invalidConfig();
  }

  try {
    await Supabase.initialize(
      url: env.supabaseUrl.trim(),
      publishableKey: env.supabasePublishableKey.trim(),
    );
    return const SupabaseStatus.configured();
  } catch (error) {
    return SupabaseStatus.initializationError(error);
  }
}

final appEnvProvider = Provider<AppEnv>((ref) => AppEnv.fromEnvironment());

final supabaseStatusProvider = Provider<SupabaseStatus>((ref) {
  final env = ref.watch(appEnvProvider);
  if (!env.hasAllKeys) {
    return SupabaseStatus.missingConfig(env.missingKeys);
  }
  if (!env.hasValidSupabaseUrl) {
    return const SupabaseStatus.invalidConfig();
  }
  return const SupabaseStatus.configured();
});

final supabaseClientProvider = Provider<SupabaseClient?>((ref) {
  final status = ref.watch(supabaseStatusProvider);
  if (!status.isConfigured) {
    return null;
  }
  return Supabase.instance.client;
});
