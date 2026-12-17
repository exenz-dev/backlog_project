import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';

/// Estadísticas públicas rápidas mostradas bajo la tarjeta del perfil.
class ProfileStatsRow extends StatelessWidget {
  const ProfileStatsRow({
    super.key,
    required this.publicListsCount,
    required this.publicGamesCount,
    required this.reviewsCount,
  });

  final int publicListsCount;
  final int publicGamesCount;
  final int reviewsCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;

    return Wrap(
      key: const ValueKey<String>('profile-stats-row'),
      spacing: spacing.sm,
      runSpacing: spacing.xs,
      children: <Widget>[
        _StatChip(
          icon: Icons.collections_bookmark_outlined,
          label: l10n.profileStatsListsLabel(publicListsCount),
          backgroundColor: colorScheme.surfaceContainerHighest,
          foregroundColor: colorScheme.onSurface,
        ),
        _StatChip(
          icon: Icons.sports_esports_outlined,
          label: l10n.profileStatsGamesLabel(publicGamesCount),
          backgroundColor: colorScheme.primaryContainer,
          foregroundColor: colorScheme.onPrimaryContainer,
        ),
        _StatChip(
          icon: Icons.rate_review_outlined,
          label: l10n.profileStatsReviewsLabel(reviewsCount),
          backgroundColor: colorScheme.secondaryContainer,
          foregroundColor: colorScheme.onSecondaryContainer,
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: spacing.sm + spacing.xs,
        vertical: spacing.xs + spacing.xs / 2,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(spacing.radiusLg),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: spacing.md, color: foregroundColor),
          SizedBox(width: spacing.xs),
          Text(
            label,
            style: context.textTheme.labelMedium?.copyWith(
              color: foregroundColor,
            ),
          ),
        ],
      ),
    );
  }
}
