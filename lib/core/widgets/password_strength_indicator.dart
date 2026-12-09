import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/theme.dart';
import '../validation/account_validators.dart';

class PasswordStrengthIndicator extends StatelessWidget {
  const PasswordStrengthIndicator({super.key, required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) {
      return const SizedBox.shrink();
    }

    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final strength = AccountValidators.evaluatePasswordStrength(password);

    final (double progress, Color color, String label) = switch (strength) {
      PasswordStrength.weak => (
        0.33,
        colorScheme.error,
        l10n.passwordStrengthWeak,
      ),
      PasswordStrength.fair => (
        0.66,
        colorScheme.tertiary,
        l10n.passwordStrengthFair,
      ),
      PasswordStrength.strong => (
        1.0,
        colorScheme.primary,
        l10n.passwordStrengthStrong,
      ),
    };

    return Semantics(
      liveRegion: true,
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(spacing.xs),
            child: LinearProgressIndicator(
              value: progress,
              color: color,
              backgroundColor: colorScheme.surfaceContainerHighest,
              minHeight: spacing.xs + 2,
            ),
          ),
          SizedBox(height: spacing.xs),
          Text(
            label,
            key: ValueKey<String>('password-strength-${strength.name}'),
            style: context.textTheme.labelSmall?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
