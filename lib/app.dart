import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n/l10n.dart';
import 'core/router/app_router.dart';
import 'features/profile/domain/user_profile.dart';
import 'features/profile/presentation/profile_controller.dart';
import 'features/settings/presentation/theme_controller.dart';

class BacklogApp extends ConsumerWidget {
  const BacklogApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AsyncValue<UserProfile?>>(myProfileProvider, (
      AsyncValue<UserProfile?>? previous,
      AsyncValue<UserProfile?> next,
    ) {
      final previousUserId = previous?.asData?.value?.id;
      final profile = next.asData?.value;
      if (profile != null &&
          profile.id != previousUserId &&
          profile.theme != null) {
        ref
            .read(themeControllerProvider.notifier)
            .applyRemoteTheme(profile.theme);
      }
    });

    final router = ref.watch(appRouterProvider);
    final selectedThemeId = ref.watch(themeControllerProvider);
    final registry = ref.watch(themeRegistryProvider);
    final resolvedThemes = registry.resolve(selectedThemeId);

    return MaterialApp.router(
      onGenerateTitle: (BuildContext context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('es'),
      theme: resolvedThemes.lightTheme,
      darkTheme: resolvedThemes.darkTheme,
      themeMode: resolvedThemes.themeMode,
      routerConfig: router,
    );
  }
}
