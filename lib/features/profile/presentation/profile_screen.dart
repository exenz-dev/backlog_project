import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/widgets/app_state_views.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileTitle),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.settingsOpenTooltip,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.go(AppRoutes.settings),
          ),
        ],
      ),
      body: EmptyStateView(
        icon: Icons.person_outline,
        title: l10n.profilePlaceholderTitle,
        subtitle: l10n.profilePlaceholderSubtitle,
        action: FilledButton.tonalIcon(
          onPressed: () => context.go(AppRoutes.settings),
          icon: const Icon(Icons.settings_outlined),
          label: Text(l10n.settingsTitle),
        ),
      ),
    );
  }
}
