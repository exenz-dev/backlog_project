import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/supabase_provider.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';
import 'theme_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final selectedThemeId = ref.watch(themeControllerProvider);
    final registry = ref.watch(themeRegistryProvider);
    final supabaseStatus = ref.watch(supabaseStatusProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: EdgeInsets.all(spacing.md),
        children: <Widget>[
          _SectionHeader(title: l10n.settingsAppearanceSection),
          SizedBox(height: spacing.sm),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    spacing.md,
                    spacing.md,
                    spacing.md,
                    spacing.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.settingsThemeTitle,
                        style: context.textTheme.titleMedium,
                      ),
                      SizedBox(height: spacing.xs),
                      Text(
                        l10n.settingsThemeDescription,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                _ThemeOptionTile(
                  key: const ValueKey<String>('theme-option-system'),
                  icon: Icons.brightness_auto_outlined,
                  title: l10n.themeOptionSystem,
                  subtitle: l10n.themeOptionSystemSubtitle,
                  selected: selectedThemeId == null,
                  onTap: () => ref
                      .read(themeControllerProvider.notifier)
                      .selectTheme(null),
                ),
                for (final definition in registry.all) ...<Widget>[
                  const Divider(),
                  _ThemeOptionTile(
                    key: ValueKey<String>('theme-option-${definition.id}'),
                    icon: _iconForTheme(definition),
                    title: _titleForTheme(definition.id, l10n),
                    subtitle: _subtitleForTheme(definition.id, l10n),
                    selected: selectedThemeId == definition.id,
                    onTap: () => ref
                        .read(themeControllerProvider.notifier)
                        .selectTheme(definition.id),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: spacing.lg),
          _SectionHeader(title: l10n.supabaseStatusSection),
          SizedBox(height: spacing.sm),
          Card(
            child: ListTile(
              leading: Icon(
                supabaseStatus.isConfigured
                    ? Icons.cloud_done_outlined
                    : Icons.cloud_off_outlined,
                color: supabaseStatus.isConfigured
                    ? context.colorScheme.primary
                    : context.colorScheme.error,
              ),
              title: Text(
                supabaseStatus.isConfigured
                    ? l10n.supabaseStatusConnected
                    : switch (supabaseStatus.state) {
                        SupabaseConnectionState.missingConfig =>
                          l10n.supabaseMissingConfigTitle,
                        SupabaseConnectionState.invalidConfig =>
                          l10n.supabaseInvalidConfigTitle,
                        SupabaseConnectionState.initializationError =>
                          l10n.supabaseInitErrorTitle,
                        SupabaseConnectionState.configured =>
                          l10n.supabaseStatusConnected,
                      },
              ),
              subtitle: supabaseStatus.isConfigured
                  ? null
                  : Text(
                      switch (supabaseStatus.state) {
                        SupabaseConnectionState.missingConfig =>
                          l10n.supabaseMissingConfigMessage(
                            supabaseStatus.missingKeys.join(', '),
                          ),
                        SupabaseConnectionState.invalidConfig =>
                          l10n.supabaseInvalidConfigMessage,
                        SupabaseConnectionState.initializationError =>
                          l10n.supabaseInitErrorMessage,
                        SupabaseConnectionState.configured => '',
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconForTheme(AppThemeDefinition definition) {
    return switch (definition.brightness) {
      Brightness.light => Icons.light_mode_outlined,
      Brightness.dark => Icons.dark_mode_outlined,
    };
  }

  String _titleForTheme(String id, AppLocalizations l10n) {
    return switch (id) {
      AppThemeIds.light => l10n.themeOptionLight,
      AppThemeIds.dark => l10n.themeOptionDark,
      _ => id,
    };
  }

  String? _subtitleForTheme(String id, AppLocalizations l10n) {
    return switch (id) {
      AppThemeIds.light => l10n.themeOptionLightSubtitle,
      AppThemeIds.dark => l10n.themeOptionDarkSubtitle,
      _ => null,
    };
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        title,
        style: context.textTheme.titleSmall?.copyWith(
          color: context.colorScheme.primary,
        ),
      ),
    );
  }
}

class _ThemeOptionTile extends StatelessWidget {
  const _ThemeOptionTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: Icon(
          selected ? Icons.check_circle : Icons.radio_button_unchecked,
          color: selected
              ? context.colorScheme.primary
              : context.colorScheme.onSurfaceVariant,
        ),
        selected: selected,
        onTap: onTap,
      ),
    );
  }
}
