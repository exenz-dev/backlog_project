import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/theme.dart';

enum UsernameAvailabilityState { idle, checking, available, taken }

class UsernameAvailabilitySuffix extends StatelessWidget {
  const UsernameAvailabilitySuffix({super.key, required this.status});

  final UsernameAvailabilityState status;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;

    return switch (status) {
      UsernameAvailabilityState.idle => const SizedBox.shrink(),
      UsernameAvailabilityState.checking => Padding(
        padding: EdgeInsets.all(spacing.sm + spacing.xs),
        child: SizedBox(
          width: spacing.iconSm,
          height: spacing.iconSm,
          child: const CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      UsernameAvailabilityState.available => Icon(
        Icons.check_circle_outline,
        key: const ValueKey<String>('username-available-icon'),
        color: colorScheme.primary,
      ),
      UsernameAvailabilityState.taken => Icon(
        Icons.cancel_outlined,
        key: const ValueKey<String>('username-taken-icon'),
        color: colorScheme.error,
      ),
    };
  }
}

class UsernameAvailabilityCaption extends StatelessWidget {
  const UsernameAvailabilityCaption({super.key, required this.status});

  final UsernameAvailabilityState status;

  @override
  Widget build(BuildContext context) {
    if (status == UsernameAvailabilityState.idle) {
      return const SizedBox.shrink();
    }

    final l10n = context.l10n;
    final colorScheme = context.colorScheme;
    final (String text, Color color) = switch (status) {
      UsernameAvailabilityState.checking => (
        l10n.usernameStatusChecking,
        colorScheme.onSurfaceVariant,
      ),
      UsernameAvailabilityState.available => (
        l10n.usernameStatusAvailable,
        colorScheme.primary,
      ),
      UsernameAvailabilityState.taken => (
        l10n.usernameStatusTaken,
        colorScheme.error,
      ),
      UsernameAvailabilityState.idle => ('', colorScheme.onSurfaceVariant),
    };

    return Semantics(
      liveRegion: true,
      child: Text(
        text,
        key: ValueKey<String>('username-status-${status.name}'),
        style: context.textTheme.labelSmall?.copyWith(color: color),
      ),
    );
  }
}
