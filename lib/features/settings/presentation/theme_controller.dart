import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/auth/auth_session.dart';
import '../../../core/theme/theme.dart';
import '../data/shared_prefs_theme_repository.dart';
import '../domain/theme_preference_repository.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider debe sobreescribirse en ProviderScope.',
  );
});

final themeRegistryProvider = Provider<AppThemeRegistry>(
  (ref) => AppThemeRegistry.standard(),
);

final themePreferenceRepositoryProvider = Provider<ThemePreferenceRepository>((
  ref,
) {
  final preferences = ref.watch(sharedPreferencesProvider);
  return SharedPrefsThemeRepository(preferences);
});

class ThemeController extends Notifier<String?> {
  @override
  String? build() {
    final repository = ref.watch(themePreferenceRepositoryProvider);
    final registry = ref.watch(themeRegistryProvider);
    final savedThemeId = repository.loadThemeId();
    if (savedThemeId == null || !registry.contains(savedThemeId)) {
      return null;
    }
    return savedThemeId;
  }

  Future<void> selectTheme(String? themeId) async {
    final registry = ref.read(themeRegistryProvider);
    if (themeId != null && !registry.contains(themeId)) {
      return;
    }
    state = themeId;
    await ref.read(themePreferenceRepositoryProvider).saveThemeId(themeId);

    final remoteSync = ref.read(remoteThemeSyncPortProvider);
    if (remoteSync != null) {
      try {
        await remoteSync.syncTheme(themeId);
      } catch (_) {
        // La preferencia local ya quedó guardada; no interrumpimos si falla la red.
      }
    }
  }

  Future<void> applyRemoteTheme(String? themeId) async {
    if (themeId == null || themeId == state) {
      return;
    }
    final registry = ref.read(themeRegistryProvider);
    if (!registry.contains(themeId)) {
      return;
    }
    state = themeId;
    await ref.read(themePreferenceRepositoryProvider).saveThemeId(themeId);
  }
}

final themeControllerProvider = NotifierProvider<ThemeController, String?>(
  ThemeController.new,
);
