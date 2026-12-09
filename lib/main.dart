import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/composition/app_composition.dart';
import 'core/config/app_env.dart';
import 'core/config/supabase_provider.dart';
import 'features/settings/presentation/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();
  final env = AppEnv.fromEnvironment();
  final supabaseStatus = await initializeSupabase(env);

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        appEnvProvider.overrideWithValue(env),
        supabaseStatusProvider.overrideWithValue(supabaseStatus),
        ...buildFeatureCompositionOverrides(),
      ],
      child: const BacklogApp(),
    ),
  );
}
