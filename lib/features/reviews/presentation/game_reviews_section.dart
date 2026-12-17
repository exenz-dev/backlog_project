import 'package:flutter/services.dart';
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
import '../../../core/widgets/app_network_image.dart';
import '../domain/game_review.dart';
import 'review_editor_sheet.dart';
import 'reviews_controller.dart';
import 'star_rating_widgets.dart';

enum _ReviewCardAction { edit, delete, report, block }

enum ReviewsSortOption { newest, highestRated, lowestRated }

List<GameReview> filterAndSortReviews(
  List<GameReview> reviews, {
  required ReviewsSortOption sortOption,
  required bool onlySpoilerFree,
  required bool onlyWithText,
}) {
  final filtered = reviews.where((GameReview r) {
    if (onlySpoilerFree && r.hasSpoilers) {
      return false;
    }
    if (onlyWithText && r.body.trim().isEmpty) {
      return false;
    }
    return true;
  }).toList(growable: true);

  switch (sortOption) {
    case ReviewsSortOption.newest:
      filtered.sort(
        (GameReview a, GameReview b) => b.createdAt.compareTo(a.createdAt),
      );
    case ReviewsSortOption.highestRated:
      filtered.sort((GameReview a, GameReview b) {
        final cmp = b.rating.compareTo(a.rating);
        return cmp != 0 ? cmp : b.createdAt.compareTo(a.createdAt);
      });
    case ReviewsSortOption.lowestRated:
      filtered.sort((GameReview a, GameReview b) {
        final cmp = a.rating.compareTo(b.rating);
        return cmp != 0 ? cmp : b.createdAt.compareTo(a.createdAt);
      });
  }
  return filtered;
}

/// Abre la hoja del editor de reseñas y muestra el mensaje de confirmación si procede.
Future<void> openGameReviewEditorSheet(
  BuildContext context, {
  required int igdbId,
  required String gameTitle,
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
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(resultMessage)));
  }
}

/// Sección de nota media y reseñas embebida en la ficha del juego (RF-11 a RF-16, RF-19).
class GameReviewsSection extends ConsumerStatefulWidget {
  const GameReviewsSection({
    super.key,
    required this.igdbId,
    required this.gameTitle,
    required this.isGameFinished,
  });

  final int igdbId;
  final String gameTitle;
  final bool isGameFinished;

  @override
  ConsumerState<GameReviewsSection> createState() => _GameReviewsSectionState();
}

class _GameReviewsSectionState extends ConsumerState<GameReviewsSection> {
  ReviewsSortOption _sortOption = ReviewsSortOption.newest;
  bool _onlySpoilerFree = false;
  bool _onlyWithText = false;

  void _showSnackBar(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openEditor({GameReview? existingReview}) {
    return openGameReviewEditorSheet(
      context,
      igdbId: widget.igdbId,
      gameTitle: widget.gameTitle,
      existingReview: existingReview,
    );
  }

  String _sortLabel(ReviewsSortOption option, AppLocalizations l10n) {
    return switch (option) {
      ReviewsSortOption.newest => l10n.reviewsSortNewest,
      ReviewsSortOption.highestRated => l10n.reviewsSortHighest,
      ReviewsSortOption.lowestRated => l10n.reviewsSortLowest,
    };
  }

  Future<void> _confirmDeleteReview(GameReview review) async {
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

    if (confirmed != true || !mounted) {
      return;
    }

    try {
      await ref
          .read(gameReviewsProvider(widget.igdbId).notifier)
          .deleteReview(reviewId: review.id);
      _showSnackBar(l10n.reviewsDeletedMessage);
    } catch (error) {
      _showSnackBar(localizedFailureMessage(error, l10n));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final session = ref.watch(authSessionProvider);
    final reviewsAsync = ref.watch(gameReviewsProvider(widget.igdbId));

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
                onPressed: () => ref
                    .read(gameReviewsProvider(widget.igdbId).notifier)
                    .refresh(),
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
        final visibleReviews = filterAndSortReviews(
          summary.reviews,
          sortOption: _sortOption,
          onlySpoilerFree: _onlySpoilerFree,
          onlyWithText: _onlyWithText,
        );
        final hasFiltersActive = _onlySpoilerFree || _onlyWithText;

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
                    if (summary.reviews.isNotEmpty) ...<Widget>[
                      SizedBox(height: spacing.md),
                      _RatingHistogram(reviews: summary.reviews),
                    ],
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
                        onPressed: () => _openEditor(existingReview: myReview),
                        icon: const Icon(Icons.edit_outlined),
                        label: Text(l10n.reviewsEditMyReviewButton),
                      )
                    else if (widget.isGameFinished)
                      FilledButton.icon(
                        key: const ValueKey<String>('reviews-write-button'),
                        onPressed: () => _openEditor(),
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
              SizedBox(height: spacing.sm),
              Wrap(
                spacing: spacing.xs,
                runSpacing: spacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: <Widget>[
                  Wrap(
                    spacing: spacing.xs,
                    runSpacing: spacing.xs,
                    children: <Widget>[
                      FilterChip(
                        key: const ValueKey<String>(
                          'reviews-filter-spoiler-free',
                        ),
                        label: Text(l10n.reviewsFilterSpoilerFree),
                        selected: _onlySpoilerFree,
                        visualDensity: VisualDensity.compact,
                        onSelected: (bool value) {
                          setState(() => _onlySpoilerFree = value);
                        },
                      ),
                      FilterChip(
                        key: const ValueKey<String>('reviews-filter-with-text'),
                        label: Text(l10n.reviewsFilterWithText),
                        selected: _onlyWithText,
                        visualDensity: VisualDensity.compact,
                        onSelected: (bool value) {
                          setState(() => _onlyWithText = value);
                        },
                      ),
                    ],
                  ),
                  PopupMenuButton<ReviewsSortOption>(
                    key: const ValueKey<String>('reviews-sort-button'),
                    tooltip: l10n.reviewsSortTooltip,
                    initialValue: _sortOption,
                    onSelected: (ReviewsSortOption option) {
                      setState(() => _sortOption = option);
                    },
                    itemBuilder: (BuildContext _) {
                      return <PopupMenuEntry<ReviewsSortOption>>[
                        for (final option in ReviewsSortOption.values)
                          PopupMenuItem<ReviewsSortOption>(
                            key: ValueKey<String>(
                              'reviews-sort-option-${option.name}',
                            ),
                            value: option,
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  option == _sortOption
                                      ? Icons.check
                                      : Icons.sort_outlined,
                                  size: spacing.iconSm,
                                  color: option == _sortOption
                                      ? colorScheme.primary
                                      : colorScheme.onSurfaceVariant,
                                ),
                                SizedBox(width: spacing.sm),
                                Text(_sortLabel(option, l10n)),
                              ],
                            ),
                          ),
                      ];
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: spacing.sm,
                        vertical: spacing.xs,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.sort_outlined,
                            size: spacing.iconSm,
                            color: colorScheme.primary,
                          ),
                          SizedBox(width: spacing.xs),
                          Text(
                            _sortLabel(_sortOption, l10n),
                            style: context.textTheme.labelMedium?.copyWith(
                              color: colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (visibleReviews.isEmpty) ...<Widget>[
                SizedBox(height: spacing.sm),
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(spacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.reviewsFilteredEmptyMessage,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (hasFiltersActive) ...<Widget>[
                          SizedBox(height: spacing.sm),
                          TextButton(
                            key: const ValueKey<String>(
                              'reviews-clear-filters-button',
                            ),
                            onPressed: () {
                              setState(() {
                                _onlySpoilerFree = false;
                                _onlyWithText = false;
                              });
                            },
                            child: Text(l10n.reviewsClearFiltersButton),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ] else ...<Widget>[
                for (final review in visibleReviews) ...<Widget>[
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
                    onEdit: () => _openEditor(existingReview: review),
                    onDelete: () => _confirmDeleteReview(review),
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
          ],
        );
      },
    );
  }
}

class _RatingHistogram extends StatelessWidget {
  const _RatingHistogram({required this.reviews});

  final List<GameReview> reviews;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final total = reviews.length;
    final counts = <int, int>{5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    for (final review in reviews) {
      final bucket = review.rating.floor().clamp(1, 5);
      counts[bucket] = (counts[bucket] ?? 0) + 1;
    }

    return Column(
      key: const ValueKey<String>('reviews-rating-histogram'),
      children: <Widget>[
        for (var star = 5; star >= 1; star--)
          Padding(
            padding: EdgeInsets.symmetric(vertical: spacing.xs / 2),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: spacing.lg + spacing.xs,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        '$star',
                        style: context.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      SizedBox(width: spacing.xs / 2),
                      Icon(
                        Icons.star_rounded,
                        size: spacing.sm + spacing.xs,
                        color: colorScheme.primary,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: spacing.xs),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(spacing.radiusSm),
                    child: LinearProgressIndicator(
                      value: total == 0 ? 0 : (counts[star] ?? 0) / total,
                      minHeight: spacing.sm,
                      backgroundColor: colorScheme.surfaceContainerHighest,
                    ),
                  ),
                ),
                SizedBox(width: spacing.sm),
                SizedBox(
                  width: spacing.lg,
                  child: Text(
                    '${counts[star] ?? 0}',
                    textAlign: TextAlign.end,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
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
                            ? cachedResizedImageProvider(
                                context,
                                url: avatarUrl,
                                logicalWidth: 36,
                              )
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
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          setState(() => _spoilerRevealed = true);
                        },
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
