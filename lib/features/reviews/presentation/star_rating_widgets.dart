import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';

class StarRatingDisplay extends StatelessWidget {
  const StarRatingDisplay({
    super.key,
    required this.rating,
    this.iconSize,
  });

  final double rating;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final size = iconSize ?? context.spacing.iconSm;
    final color = context.colorScheme.primary;

    return Semantics(
      label: context.l10n.reviewsRatingValue(rating.toStringAsFixed(1)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List<Widget>.generate(5, (int index) {
          final starValue = index + 1;
          final IconData icon;
          if (rating >= starValue) {
            icon = Icons.star_rounded;
          } else if (rating >= starValue - 0.5) {
            icon = Icons.star_half_rounded;
          } else {
            icon = Icons.star_outline_rounded;
          }
          return Icon(icon, size: size, color: color);
        }),
      ),
    );
  }
}

/// Selector de puntuación de 1 a 5 estrellas en pasos de 0,5 (RF-11).
class HalfStarRatingSelector extends StatelessWidget {
  const HalfStarRatingSelector({
    super.key,
    required this.rating,
    required this.onChanged,
    this.enabled = true,
  });

  final double rating;
  final ValueChanged<double> onChanged;
  final bool enabled;

  void _step(double delta) {
    final next = ((rating + delta) * 2).round() / 2.0;
    final clamped = next.clamp(1.0, 5.0);
    if (clamped != rating) {
      HapticFeedback.selectionClick();
    }
    onChanged(clamped);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final formatted = rating.toStringAsFixed(1).replaceAll('.', ',');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                l10n.reviewsRatingLabel,
                style: context.textTheme.titleSmall,
              ),
            ),
            Text(
              l10n.reviewsRatingValue(formatted),
              key: const ValueKey<String>('review-rating-value-text'),
              style: context.textTheme.titleMedium?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        SizedBox(height: spacing.sm),
        Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                IconButton.outlined(
                  key: const ValueKey<String>('review-rating-decrease'),
                  onPressed: enabled && rating > 1.0 ? () => _step(-0.5) : null,
                  icon: const Icon(Icons.remove),
                  tooltip: '-0,5',
                ),
                SizedBox(width: spacing.sm),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List<Widget>.generate(5, (int index) {
                    final starNumber = index + 1;
                    final IconData icon;
                    if (rating >= starNumber) {
                      icon = Icons.star_rounded;
                    } else if (rating >= starNumber - 0.5) {
                      icon = Icons.star_half_rounded;
                    } else {
                      icon = Icons.star_outline_rounded;
                    }

                    return Semantics(
                      button: true,
                      label: '$starNumber',
                      child: GestureDetector(
                        key: ValueKey<String>('review-star-$starNumber'),
                        behavior: HitTestBehavior.opaque,
                        onTapUp: !enabled
                            ? null
                            : (TapUpDetails details) {
                                final starWidth = spacing.xl + spacing.xs;
                                final isLeftHalf =
                                    details.localPosition.dx < starWidth / 2;
                                final rawValue = isLeftHalf
                                    ? starNumber - 0.5
                                    : starNumber.toDouble();
                                final target = rawValue < 1.0 ? 1.0 : rawValue;
                                if (target != rating) {
                                  HapticFeedback.selectionClick();
                                }
                                onChanged(target);
                              },
                        child: SizedBox(
                          width: spacing.xl + spacing.xs,
                          height: spacing.xl + spacing.xs,
                          child: Icon(
                            icon,
                            size: spacing.iconLg,
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                SizedBox(width: spacing.sm),
                IconButton.outlined(
                  key: const ValueKey<String>('review-rating-increase'),
                  onPressed: enabled && rating < 5.0 ? () => _step(0.5) : null,
                  icon: const Icon(Icons.add),
                  tooltip: '+0,5',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
