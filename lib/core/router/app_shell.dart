import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_session.dart';
import '../l10n/l10n.dart';
import '../theme/theme.dart';
import '../widgets/app_network_image.dart';
import '../widgets/offline_status_banner.dart';
import '../widgets/supabase_config_banner.dart';
import 'tab_reselect_notifier.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onDestinationSelected(WidgetRef ref, int index) {
    final isCurrent = index == navigationShell.currentIndex;
    navigationShell.goBranch(
      index,
      initialLocation: isCurrent,
    );
    if (isCurrent) {
      ref.read(tabReselectProvider.notifier).notifyReselect(index);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final avatarUrl = ref.watch(currentAvatarUrlProvider)?.trim();
    final hasAvatar = avatarUrl != null && avatarUrl.isNotEmpty;

    return Scaffold(
      body: Column(
        children: <Widget>[
          const SupabaseConfigBanner(),
          const OfflineStatusBanner(),
          Expanded(child: navigationShell),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (int index) =>
            _onDestinationSelected(ref, index),
        destinations: <NavigationDestination>[
          NavigationDestination(
            icon: const Icon(Icons.collections_bookmark_outlined),
            selectedIcon: const Icon(Icons.collections_bookmark),
            label: l10n.navLibrary,
          ),
          NavigationDestination(
            icon: const Icon(Icons.search_outlined),
            selectedIcon: const Icon(Icons.search),
            label: l10n.navSearch,
          ),
          NavigationDestination(
            icon: hasAvatar
                ? _NavProfileAvatar(avatarUrl: avatarUrl, selected: false)
                : const Icon(Icons.person_outline),
            selectedIcon: hasAvatar
                ? _NavProfileAvatar(avatarUrl: avatarUrl, selected: true)
                : const Icon(Icons.person),
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}

class _NavProfileAvatar extends StatelessWidget {
  const _NavProfileAvatar({required this.avatarUrl, required this.selected});

  final String avatarUrl;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final size = context.spacing.iconMd;
    final colorScheme = context.colorScheme;

    return Container(
      key: const ValueKey<String>('nav-profile-avatar'),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: selected
            ? Border.all(color: colorScheme.primary, width: 2)
            : null,
      ),
      child: ClipOval(
        child: AppNetworkImage(
          url: avatarUrl,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorWidget: Icon(
            selected ? Icons.person : Icons.person_outline,
            size: context.spacing.iconSm,
          ),
        ),
      ),
    );
  }
}
