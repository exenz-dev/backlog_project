import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/reviews/reviews_ports.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_network_image.dart';

/// Sección de reseñas publicadas por un usuario en su perfil (propio o público).
/// Consume exclusivamente el puerto `reviewsByUserProvider` de `core/` (RNF-01).
class ProfileReviewsSection extends ConsumerWidget {
  const ProfileReviewsSection({
    super.key,
    required this.userId,
    required this.isOwnProfile,
  });

  final String userId;
  final bool isOwnProfile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final reviewsAsync = ref.watch(reviewsByUserProvider(userId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            l10n.profileReviewsSection,
            style: context.textTheme.titleSmall?.copyWith(
              color: colorScheme.primary,
            ),
          ),
        ),
        SizedBox(height: spacing.sm),
        reviewsAsync.when(
          loading: () => Padding(
            padding: EdgeInsets.symmetric(vertical: spacing.md),
            child: const Center(child: CircularProgressIndicator()),
          ),
          error: (Object _, StackTrace _) => const SizedBox.shrink(),
          data: (List<UserReviewSummary> reviews) {
            if (reviews.isEmpty) {
              return Card(
                key: const ValueKey<String>('profile-reviews-empty-card'),
                child: Padding(
                  padding: EdgeInsets.all(spacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.profileReviewsEmptyTitle,
                        style: context.textTheme.titleSmall,
                      ),
                      SizedBox(height: spacing.xs),
                      Text(
                        isOwnProfile
                            ? l10n.profileReviewsEmptySubtitle
                            : l10n.publicProfileReviewsEmptySubtitle,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Column(
              key: const ValueKey<String>('profile-reviews-list'),
              children: <Widget>[
                for (final review in reviews)
                  Padding(
                    padding: EdgeInsets.only(bottom: spacing.sm),
                    child: _ProfileReviewCard(review: review),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ProfileReviewCard extends StatefulWidget {
  const _ProfileReviewCard({required this.review});

  final UserReviewSummary review;

  @override
  State<_ProfileReviewCard> createState() => _ProfileReviewCardState();
}

class _ProfileReviewCardState extends State<_ProfileReviewCard> {
  bool _spoilerRevealed = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final review = widget.review;
    final formattedDate = DateFormat.yMMMd('es').format(review.createdAt);
    final hasBody = review.body.isNotEmpty;
    final hideBody = review.hasSpoilers && hasBody && !_spoilerRevealed;
    final coverUrl = review.gameCoverUrl?.trim();
    final hasCover = coverUrl != null && coverUrl.isNotEmpty;

    return Card(
      key: ValueKey<String>('profile-review-card-${review.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.gameDetail(review.gameId)),
        child: Padding(
          padding: EdgeInsets.all(spacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(spacing.radiusSm),
                    child: Container(
                      width: spacing.xl + spacing.sm,
                      height: spacing.xl + spacing.lg,
                      color: colorScheme.surfaceContainerHighest,
                      child: hasCover
                          ? AppNetworkImage(
                              url: coverUrl,
                              width: spacing.xl + spacing.sm,
                              height: spacing.xl + spacing.lg,
                              fit: BoxFit.cover,
                              errorWidget: Icon(
                                Icons.sports_esports_outlined,
                                size: spacing.iconSm,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            )
                          : Icon(
                              Icons.sports_esports_outlined,
                              size: spacing.iconSm,
                              color: colorScheme.onSurfaceVariant,
                            ),
                    ),
                  ),
                  SizedBox(width: spacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          review.gameTitle,
                          style: context.textTheme.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: spacing.xs),
                        Wrap(
                          spacing: spacing.sm,
                          runSpacing: spacing.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            _CompactStarRow(rating: review.rating),
                            Text(
                              formattedDate,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (hasBody) ...<Widget>[
                SizedBox(height: spacing.sm),
                if (hideBody)
                  Container(
                    key: ValueKey<String>(
                      'profile-review-spoiler-curtain-${review.id}',
                    ),
                    width: double.infinity,
                    padding: EdgeInsets.all(spacing.sm),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(spacing.radiusSm),
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.visibility_off_outlined,
                          size: spacing.iconSm,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        SizedBox(width: spacing.sm),
                        Expanded(
                          child: Text(
                            l10n.reviewsSpoilerHiddenTitle,
                            style: context.textTheme.bodySmall,
                          ),
                        ),
                        TextButton(
                          key: ValueKey<String>(
                            'profile-review-reveal-${review.id}',
                          ),
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            setState(() => _spoilerRevealed = true);
                          },
                          child: Text(l10n.reviewsSpoilerRevealButton),
                        ),
                      ],
                    ),
                  )
                else
                  Text(
                    review.body,
                    style: context.textTheme.bodyMedium,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactStarRow extends StatelessWidget {
  const _CompactStarRow({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final color = context.colorScheme.primary;
    return Row(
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
        return Icon(icon, size: spacing.md, color: color);
      }),
    );
  }
}
