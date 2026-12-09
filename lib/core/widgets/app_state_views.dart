import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/theme.dart';

class LoadingStateView extends StatelessWidget {
  const LoadingStateView({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final label = message ?? context.l10n.stateLoading;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(spacing.lg),
        child: Semantics(
          liveRegion: true,
          label: label,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const CircularProgressIndicator(),
              SizedBox(height: spacing.md),
              Text(
                label,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.icon,
    this.title,
    this.subtitle,
    this.action,
  });

  final IconData icon;
  final String? title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _StateMessageLayout(
      icon: icon,
      iconColor: context.colorScheme.primary,
      title: title ?? l10n.stateEmptyTitle,
      subtitle: subtitle ?? l10n.stateEmptySubtitle,
      action: action,
    );
  }
}

class ErrorStateView extends StatelessWidget {
  const ErrorStateView({
    super.key,
    this.title,
    this.subtitle,
    this.onRetry,
  });

  final String? title;
  final String? subtitle;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _StateMessageLayout(
      icon: Icons.error_outline,
      iconColor: context.colorScheme.error,
      title: title ?? l10n.stateErrorTitle,
      subtitle: subtitle ?? l10n.stateErrorSubtitle,
      action: onRetry == null
          ? null
          : FilledButton.tonal(
              onPressed: onRetry,
              child: Text(l10n.actionRetry),
            ),
    );
  }
}

class OfflineStateView extends StatelessWidget {
  const OfflineStateView({
    super.key,
    this.title,
    this.subtitle,
    this.onRetry,
  });

  final String? title;
  final String? subtitle;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _StateMessageLayout(
      icon: Icons.wifi_off_outlined,
      iconColor: context.colorScheme.onSurfaceVariant,
      title: title ?? l10n.stateOfflineTitle,
      subtitle: subtitle ?? l10n.stateOfflineSubtitle,
      action: onRetry == null
          ? null
          : FilledButton.tonal(
              onPressed: onRetry,
              child: Text(l10n.actionRetry),
            ),
    );
  }
}

class _StateMessageLayout extends StatelessWidget {
  const _StateMessageLayout({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.action,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(spacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: spacing.iconLg, color: iconColor),
              SizedBox(height: spacing.md),
              Text(
                title,
                style: context.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: spacing.sm),
              Text(
                subtitle,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              if (action != null) ...<Widget>[
                SizedBox(height: spacing.lg),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
