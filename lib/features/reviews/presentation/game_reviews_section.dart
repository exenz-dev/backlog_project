import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/auth_session.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/moderation/moderation_ports.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../domain/game_review.dart';
import 'review_editor_sheet.dart';
import 'reviews_controller.dart';
import 'star_rating_widgets.dart';

enum _ReviewCardAction { edit, delete, report, block }

/// Sección de nota media y reseñas embebida en la ficha del juego (RF-11 a RF-16, RF-19).
class GameReviewsSection extends ConsumerWidget {
  const GameReviewsSection({
    super.key,
    required this.igdbId,
    required this.gameTitle,
    required this.isGameFinished,
  });

  final int igdbId;
  final String gameTitle;
  final bool isGameFinished;

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openEditor(
    BuildContext context, {
    GameReview? existingReview,
  }) async {
    final resultMessage = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (BuildContext sheetContext) {
        return ReviewEditorSheet(
          gameId: igdbId,
          gameTitle: gameTitle,
          existingReview: existingReview,
        );
      },
    );

    if (resultMessage != null && context.mounted) {
      _showSnackBar(context, resultMessage);
    }
  }

  Future<void> _confirmDeleteReview(
    BuildContext context,
    WidgetRef ref,
    GameReview review,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.reviewsDeleteDialogTitle),
          content: Text(l10n.reviewsDeleteDialogMessage),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              key: const ValueKey<String>('confirm-delete-review-button'),
              style: FilledButton.styleFrom(
                backgroundColor: context.colorScheme.error,
                foregroundColor: context.colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.reviewsDeleteButton),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    try {
      await ref
          .read(gameReviewsProvider(igdbId).notifier)
          .deleteReview(reviewId: review.id);
      if (context.mounted) {
        _showSnackBar(context, l10n.reviewsDeletedMessage);
      }
    } catch (error) {
      if (context.mounted) {
        _showSnackBar(context, localizedFailureMessage(error, l10n));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final session = ref.watch(authSessionProvider);
    final reviewsAsync = ref.watch(gameReviewsProvider(igdbId));

    return reviewsAsync.when(
      loading: () => Card(
        child: Padding(
          padding: EdgeInsets.all(spacing.lg),
          child: const Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (Object error, StackTrace _) => Card(
        child: Padding(
          padding: EdgeInsets.all(spacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                error is NetworkFailure
                    ? l10n.stateOfflineTitle
                    : localizedFailureMessage(error, l10n),
                style: context.textTheme.bodyMedium,
              ),
              SizedBox(height: spacing.sm),
              TextButton.icon(
                onPressed: () =>
                    ref.read(gameReviewsProvider(igdbId).notifier).refresh(),
                icon: const Icon(Icons.refresh),
                label: Text(l10n.commonRetry),
              ),
            ],
          ),
        ),
      ),
      data: (GameReviewsSummary summary) {
        final myReview = summary.reviewByUser(session?.id);
        final avg = summary.averageRating;
        final formattedAvg = avg?.toStringAsFixed(1).replaceAll('.', ',');

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Card(
              key: const ValueKey<String>('game-reviews-summary-card'),
              child: Padding(
                padding: EdgeInsets.all(spacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        if (avg != null) ...<Widget>[
                          Text(
                            formattedAvg!,
                            key: const ValueKey<String>(
                              'game-average-rating-value',
                            ),
                            style: context.textTheme.headlineMedium?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: spacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                StarRatingDisplay(rating: avg),
                                SizedBox(height: spacing.xs),
                                Text(
                                  l10n.reviewsCountLabel(summary.count),
                                  style: context.textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ] else ...<Widget>[
                          Icon(
                            Icons.star_outline_rounded,
                            size: spacing.iconMd,
                            color: colorScheme.primary,
                          ),
                          SizedBox(width: spacing.sm),
                          Expanded(
                            child: Text(
                              l10n.gameDetailNoRatings,
                              style: context.textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: spacing.md),
                    if (session == null)
                      Wrap(
                        spacing: spacing.sm,
                        runSpacing: spacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Text(
                            l10n.reviewsSignInToReview,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.push(AppRoutes.login),
                            child: Text(l10n.authLoginTitle),
                          ),
                        ],
                      )
                    else if (myReview != null)
                      FilledButton.tonalIcon(
                        key: const ValueKey<String>('reviews-edit-mine-button'),
                        onPressed: () => _openEditor(
                          context,
                          existingReview: myReview,
                        ),
                        icon: const Icon(Icons.edit_outlined),
                        label: Text(l10n.reviewsEditMyReviewButton),
                      )
                    else if (isGameFinished)
                      FilledButton.icon(
                        key: const ValueKey<String>('reviews-write-button'),
                        onPressed: () => _openEditor(context),
                        icon: const Icon(Icons.rate_review_outlined),
                        label: Text(l10n.reviewsWriteButton),
                      )
                    else
                      Container(
                        key: const ValueKey<String>(
                          'reviews-requires-finished-banner',
                        ),
                        padding: EdgeInsets.all(spacing.sm),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(spacing.radiusSm),
                        ),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.info_outline,
                              size: spacing.iconSm,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            SizedBox(width: spacing.sm),
                            Expanded(
                              child: Text(
                                l10n.reviewsRequiresFinishedHint,
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (summary.reviews.isEmpty) ...<Widget>[
              SizedBox(height: spacing.sm),
              Card(
                child: Padding(
                  padding: EdgeInsets.all(spacing.md),
                  child: Text(
                    l10n.gameDetailReviewsEmptySubtitle,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ] else ...<Widget>[
              for (final review in summary.reviews) ...<Widget>[
                SizedBox(height: spacing.sm),
                _ReviewCard(
                  review: review,
                  isOwnReview: session?.id == review.userId,
                  canModerate: session != null && session.id != review.userId,
                  onOpenAuthorProfile: () {
                    if (session?.id == review.userId) {
                      context.go(AppRoutes.profile);
                    } else {
                      context.push(AppRoutes.publicProfile(review.userId));
                    }
                  },
                  onEdit: () => _openEditor(context, existingReview: review),
                  onDelete: () => _confirmDeleteReview(context, ref, review),
                  onReport: () async {
                    final uiPort = ref.read(moderationUiPortProvider);
                    if (uiPort == null) {
                      return;
                    }
                    await uiPort.showReportDialog(
                      context,
                      reviewId: review.id,
                      targetLabel: '@${review.authorUsername}',
                    );
                  },
                  onBlock: () async {
                    final uiPort = ref.read(moderationUiPortProvider);
                    if (uiPort == null) {
                      return;
                    }
                    await uiPort.showBlockUserDialog(
                      context,
                      userId: review.userId,
                      username: review.authorUsername,
                    );
                  },
                ),
              ],
            ],
          ],
        );
      },
    );
  }
}

class _ReviewCard extends StatefulWidget {
  const _ReviewCard({
    required this.review,
    required this.isOwnReview,
    required this.canModerate,
    required this.onOpenAuthorProfile,
    required this.onEdit,
    required this.onDelete,
    required this.onReport,
    required this.onBlock,
  });

  final GameReview review;
  final bool isOwnReview;
  final bool canModerate;
  final VoidCallback onOpenAuthorProfile;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onReport;
  final VoidCallback onBlock;

  @override
  State<_ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends State<_ReviewCard> {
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

    final avatarUrl = review.authorAvatarUrl?.trim();
    final hasAvatar = avatarUrl != null && avatarUrl.isNotEmpty;

    return Card(
      key: ValueKey<String>('review-card-${review.id}'),
      child: Padding(
        padding: EdgeInsets.all(spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                InkWell(
                  key: ValueKey<String>('review-author-link-${review.id}'),
                  borderRadius: BorderRadius.circular(spacing.radiusMd),
                  onTap: widget.onOpenAuthorProfile,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      CircleAvatar(
                        radius: spacing.md + spacing.xs,
                        backgroundColor: colorScheme.primaryContainer,
                        foregroundColor: colorScheme.onPrimaryContainer,
                        foregroundImage: hasAvatar
                            ? NetworkImage(avatarUrl)
                            : null,
                        onForegroundImageError: hasAvatar
                            ? (Object _, StackTrace? _) {}
                            : null,
                        child: Text(review.authorInitial),
                      ),
                      SizedBox(width: spacing.sm),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            review.effectiveAuthorName,
                            style: context.textTheme.titleSmall,
                          ),
                          Text(
                            '@${review.authorUsername} · $formattedDate',
                            style: context.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                if (widget.isOwnReview || widget.canModerate)
                  PopupMenuButton<_ReviewCardAction>(
                    key: ValueKey<String>('review-card-menu-${review.id}'),
                    onSelected: (_ReviewCardAction action) {
                      switch (action) {
                        case _ReviewCardAction.edit:
                          widget.onEdit();
                        case _ReviewCardAction.delete:
                          widget.onDelete();
                        case _ReviewCardAction.report:
                          widget.onReport();
                        case _ReviewCardAction.block:
                          widget.onBlock();
                      }
                    },
                    itemBuilder: (BuildContext context) {
                      if (widget.isOwnReview) {
                        return <PopupMenuEntry<_ReviewCardAction>>[
                          PopupMenuItem<_ReviewCardAction>(
                            value: _ReviewCardAction.edit,
                            child: Text(l10n.reviewsEditMyReviewButton),
                          ),
                          PopupMenuItem<_ReviewCardAction>(
                            value: _ReviewCardAction.delete,
                            child: Text(
                              l10n.reviewsDeleteButton,
                              style: TextStyle(color: colorScheme.error),
                            ),
                          ),
                        ];
                      }
                      return <PopupMenuEntry<_ReviewCardAction>>[
                        PopupMenuItem<_ReviewCardAction>(
                          value: _ReviewCardAction.report,
                          child: Text(l10n.moderationReportReviewAction),
                        ),
                        PopupMenuItem<_ReviewCardAction>(
                          value: _ReviewCardAction.block,
                          child: Text(
                            l10n.moderationBlockUserAction,
                            style: TextStyle(color: colorScheme.error),
                          ),
                        ),
                      ];
                    },
                  ),
              ],
            ),
            SizedBox(height: spacing.sm),
            Wrap(
              spacing: spacing.sm,
              runSpacing: spacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                StarRatingDisplay(rating: review.rating),
                Text(
                  review.rating.toStringAsFixed(1).replaceAll('.', ','),
                  style: context.textTheme.labelLarge,
                ),
                Chip(
                  visualDensity: VisualDensity.compact,
                  avatar: Icon(
                    review.hasSpoilers
                        ? Icons.visibility_off_outlined
                        : Icons.verified_outlined,
                    size: spacing.md,
                  ),
                  label: Text(
                    review.hasSpoilers
                        ? l10n.reviewsSpoilerBadge
                        : l10n.reviewsSpoilerFreeBadge,
                  ),
                ),
                if (review.isEdited)
                  Text(
                    l10n.reviewsEditedBadge,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            if (hasBody) ...<Widget>[
              SizedBox(height: spacing.md),
              if (hideBody)
                Container(
                  key: ValueKey<String>('review-spoiler-curtain-${review.id}'),
                  padding: EdgeInsets.all(spacing.md),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(spacing.radiusMd),
                  ),
                  child: Column(
                    children: <Widget>[
                      Icon(
                        Icons.visibility_off_outlined,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      SizedBox(height: spacing.xs),
                      Text(
                        l10n.reviewsSpoilerHiddenTitle,
                        style: context.textTheme.titleSmall,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: spacing.sm),
                      FilledButton.tonal(
                        key: ValueKey<String>(
                          'review-reveal-spoiler-${review.id}',
                        ),
                        onPressed: () =>
                            setState(() => _spoilerRevealed = true),
                        child: Text(l10n.reviewsSpoilerRevealButton),
                      ),
                    ],
                  ),
                )
              else ...<Widget>[
                Text(
                  review.body,
                  key: ValueKey<String>('review-body-text-${review.id}'),
                  style: context.textTheme.bodyMedium,
                ),
                if (review.hasSpoilers) ...<Widget>[
                  SizedBox(height: spacing.xs),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () =>
                          setState(() => _spoilerRevealed = false),
                      child: Text(l10n.reviewsSpoilerHideButton),
                    ),
                  ),
                ],
              ],
            ],
          ],
        ),
      ),
    );
  }
}
