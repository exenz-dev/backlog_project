import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/auth/auth_session.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/lists/lists_ports.dart';
import '../../../core/reviews/reviews_ports.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/app_state_views.dart';
import '../domain/game.dart';
import 'catalog_providers.dart';
import 'game_cover_image.dart';
import 'game_lists_bottom_sheet.dart';
import 'igdb_attribution_footer.dart';

class GameDetailScreen extends ConsumerWidget {
  const GameDetailScreen({
    super.key,
    required this.igdbId,
    this.initialGame,
  });

  final int igdbId;
  final Game? initialGame;

  Future<void> _shareGame(BuildContext context, Game game) async {
    final l10n = context.l10n;
    final platformsText = game.platforms.isEmpty
        ? l10n.gameDetailUnknownValue
        : game.platforms.map((GamePlatform p) => p.name).take(5).join(', ');
    final summaryLine = game.releaseYear != null
        ? l10n.gameDetailShareSummary(
            game.title,
            '${game.releaseYear}',
            platformsText,
          )
        : l10n.gameDetailShareNoYear(game.title, platformsText);
    final developer = game.developer?.trim();
    final fullText = developer != null && developer.isNotEmpty
        ? '$summaryLine\n${l10n.gameDetailDeveloperLabel}: $developer'
        : summaryLine;

    try {
      await SharePlus.instance.share(
        ShareParams(text: fullText, subject: game.title),
      );
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: fullText));
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(fullText)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final detailAsync = ref.watch(gameDetailProvider(igdbId));
    final visibleGame = detailAsync.asData?.value ?? initialGame;

    return Scaffold(
      appBar: AppBar(
        title: Text(visibleGame?.title ?? l10n.gameDetailTitle),
        actions: <Widget>[
          if (visibleGame != null)
            IconButton(
              key: const ValueKey<String>('game-detail-share-button'),
              tooltip: l10n.gameDetailShareTooltip,
              icon: const Icon(Icons.share_outlined),
              onPressed: () => _shareGame(context, visibleGame),
            ),
        ],
      ),
      body: detailAsync.when(
        loading: () {
          if (initialGame != null) {
            return _GameDetailContent(
              game: initialGame!,
              isRefreshing: true,
              onRefresh: () => ref.refresh(gameDetailProvider(igdbId).future),
            );
          }
          return const LoadingStateView();
        },
        error: (Object error, StackTrace _) {
          if (initialGame != null) {
            return _GameDetailContent(
              game: initialGame!,
              isRefreshing: false,
              onRefresh: () => ref.refresh(gameDetailProvider(igdbId).future),
            );
          }
          if (error is NetworkFailure) {
            return OfflineStateView(
              onRetry: () => ref.invalidate(gameDetailProvider(igdbId)),
            );
          }
          if (error is CatalogFailure &&
              error.code == CatalogFailureCode.notFound) {
            return EmptyStateView(
              icon: Icons.sports_esports_outlined,
              title: l10n.catalogErrorGameNotFound,
              subtitle: l10n.searchEmptyResultsSubtitle,
            );
          }
          return ErrorStateView(
            subtitle: localizedFailureMessage(error, l10n),
            onRetry: () => ref.invalidate(gameDetailProvider(igdbId)),
          );
        },
        data: (Game game) => _GameDetailContent(
          game: game,
          isRefreshing: false,
          onRefresh: () => ref.refresh(gameDetailProvider(igdbId).future),
        ),
      ),
    );
  }
}

class _GameDetailContent extends ConsumerWidget {
  const _GameDetailContent({
    required this.game,
    required this.isRefreshing,
    required this.onRefresh,
  });

  final Game game;
  final bool isRefreshing;
  final Future<void> Function() onRefresh;

  String _formatReleaseDate(DateTime? date, AppLocalizations l10n) {
    if (date == null) {
      return l10n.gameDetailUnknownValue;
    }
    return DateFormat.yMMMMd('es').format(date);
  }

  Future<void> _handleAddToListsTap(BuildContext context, WidgetRef ref) {
    return showGameListsBottomSheet(context, ref, game);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final session = ref.watch(authSessionProvider);
    final membershipsAsync = session == null
        ? const AsyncData<List<GameListMembership>>(<GameListMembership>[])
        : ref.watch(gameMembershipsProvider(game.igdbId));
    final activeMemberships = (membershipsAsync.asData?.value ??
            const <GameListMembership>[])
        .where((GameListMembership m) => m.containsGame)
        .toList(growable: false);
    final isGameFinished = activeMemberships.any(
      (GameListMembership m) => m.kind == 'finished',
    );
    final hasReviewed = session != null &&
        ref.watch(hasCurrentUserReviewedGameProvider(game.igdbId));
    final openReviewEditor = ref.watch(openReviewEditorCallbackProvider);
    final reviewsSectionBuilder = ref.watch(gameReviewsSectionBuilderProvider);
    final hasCover = game.coverUrl?.trim().isNotEmpty == true;

    final developer = (game.developer != null && game.developer!.isNotEmpty)
        ? game.developer!
        : l10n.gameDetailUnknownValue;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: EdgeInsets.all(spacing.md),
        children: <Widget>[
          if (isRefreshing) ...<Widget>[
            const LinearProgressIndicator(),
            SizedBox(height: spacing.md),
          ],
          Card(
            child: Padding(
              padding: EdgeInsets.all(spacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  GestureDetector(
                    key: const ValueKey<String>('game-detail-cover-button'),
                    onTap: hasCover
                        ? () => _openCoverViewer(
                              context,
                              igdbId: game.igdbId,
                              coverUrl: game.coverUrl!.trim(),
                              title: game.title,
                            )
                        : null,
                    child: Tooltip(
                      message: hasCover ? l10n.gameDetailCoverViewerTooltip : '',
                      child: Hero(
                        tag: 'game-cover-${game.igdbId}',
                        child: GameCoverImage(
                          coverUrl: game.coverUrl,
                          width: spacing.xl * 3 + spacing.md,
                          height: spacing.xl * 4 + spacing.lg,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: spacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          game.title,
                          style: context.textTheme.titleLarge,
                        ),
                        SizedBox(height: spacing.md),
                        _MetadataLine(
                          label: l10n.gameDetailDeveloperLabel,
                          value: developer,
                        ),
                        SizedBox(height: spacing.sm),
                        _MetadataLine(
                          label: l10n.gameDetailReleaseDateLabel,
                          value: _formatReleaseDate(game.releaseDate, l10n),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: spacing.md),
          Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: <Widget>[
              FilledButton.icon(
                key: const ValueKey<String>('game-detail-add-to-lists-button'),
                onPressed: () => _handleAddToListsTap(context, ref),
                icon: Icon(
                  activeMemberships.isEmpty
                      ? Icons.playlist_add
                      : Icons.playlist_add_check,
                ),
                label: Text(
                  activeMemberships.isEmpty
                      ? l10n.gameDetailAddToListsButton
                      : l10n.gameDetailManageListsButton(
                          activeMemberships.length,
                        ),
                ),
              ),
              if (session != null &&
                  isGameFinished &&
                  !hasReviewed &&
                  openReviewEditor != null)
                FilledButton.tonalIcon(
                  key: const ValueKey<String>('game-detail-rate-now-button'),
                  onPressed: () => openReviewEditor(
                    context,
                    igdbId: game.igdbId,
                    gameTitle: game.title,
                  ),
                  icon: const Icon(Icons.rate_review_outlined),
                  label: Text(l10n.gameDetailRateNowButton),
                ),
            ],
          ),
          if (activeMemberships.isNotEmpty) ...<Widget>[
            SizedBox(height: spacing.sm),
            Wrap(
              spacing: spacing.xs,
              runSpacing: spacing.xs,
              children: <Widget>[
                for (final membership in activeMemberships)
                  ActionChip(
                    key: ValueKey<String>(
                      'game-detail-membership-chip-${membership.listId}',
                    ),
                    avatar: Icon(
                      iconForMembershipKind(membership.kind),
                      size: spacing.iconSm,
                    ),
                    label: Text(membership.listName),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _handleAddToListsTap(context, ref),
                  ),
              ],
            ),
          ],
          if (game.platforms.isNotEmpty) ...<Widget>[
            SizedBox(height: spacing.lg),
            _DetailSectionHeader(title: l10n.gameDetailPlatformsSection),
            SizedBox(height: spacing.sm),
            Wrap(
              spacing: spacing.sm,
              runSpacing: spacing.sm,
              children: <Widget>[
                for (final platform in game.platforms)
                  Chip(
                    label: Text(platform.name),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ],
          if (game.genres.isNotEmpty) ...<Widget>[
            SizedBox(height: spacing.lg),
            _DetailSectionHeader(title: l10n.gameDetailGenresSection),
            SizedBox(height: spacing.sm),
            Wrap(
              spacing: spacing.sm,
              runSpacing: spacing.sm,
              children: <Widget>[
                for (final genre in game.genres)
                  Chip(
                    label: Text(genre),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ],
          SizedBox(height: spacing.lg),
          _DetailSectionHeader(title: l10n.gameDetailSummarySection),
          SizedBox(height: spacing.sm),
          _ExpandableSummaryCard(summary: game.summary),
          SizedBox(height: spacing.lg),
          _DetailSectionHeader(title: l10n.gameDetailRatingSection),
          SizedBox(height: spacing.sm),
          if (reviewsSectionBuilder != null)
            reviewsSectionBuilder(
              context,
              igdbId: game.igdbId,
              gameTitle: game.title,
              isGameFinished: isGameFinished,
            )
          else
            Card(
              child: Padding(
                padding: EdgeInsets.all(spacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.star_outline_rounded,
                          size: spacing.iconMd,
                          color: colorScheme.primary,
                        ),
                        SizedBox(width: spacing.sm),
                        Text(
                          game.averageRating != null
                              ? game.averageRating!.toStringAsFixed(1)
                              : l10n.gameDetailNoRatings,
                          style: context.textTheme.titleMedium,
                        ),
                      ],
                    ),
                    SizedBox(height: spacing.sm),
                    Text(
                      l10n.gameDetailReviewsEmptySubtitle,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          SizedBox(height: spacing.md),
          const IgdbAttributionFooter(),
        ],
      ),
    );
  }
}

class _DetailSectionHeader extends StatelessWidget {
  const _DetailSectionHeader({required this.title});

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

class _MetadataLine extends StatelessWidget {
  const _MetadataLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: context.textTheme.labelSmall?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        SizedBox(height: context.spacing.xs),
        Text(value, style: context.textTheme.bodyMedium),
      ],
    );
  }
}

Future<void> _openCoverViewer(
  BuildContext context, {
  required int igdbId,
  required String coverUrl,
  required String title,
}) async {
  await Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      opaque: false,
      barrierDismissible: true,
      pageBuilder: (BuildContext _, Animation<double> _, Animation<double> _) {
        return _FullScreenCoverViewer(
          igdbId: igdbId,
          coverUrl: coverUrl,
          title: title,
        );
      },
      transitionsBuilder:
          (
            BuildContext _,
            Animation<double> animation,
            Animation<double> _,
            Widget child,
          ) {
            return FadeTransition(opacity: animation, child: child);
          },
    ),
  );
}

class _FullScreenCoverViewer extends StatelessWidget {
  const _FullScreenCoverViewer({
    required this.igdbId,
    required this.coverUrl,
    required this.title,
  });

  final int igdbId;
  final String coverUrl;
  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;

    return Scaffold(
      key: const ValueKey<String>('game-detail-cover-viewer'),
      backgroundColor: colorScheme.scrim.withValues(alpha: 0.92),
      appBar: AppBar(
        backgroundColor: colorScheme.scrim.withValues(alpha: 0.0),
        foregroundColor: colorScheme.surface,
        elevation: 0,
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        leading: IconButton(
          key: const ValueKey<String>('game-detail-close-cover-button'),
          tooltip: l10n.gameDetailCloseCoverTooltip,
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 1.0,
          maxScale: 4.0,
          child: Padding(
            padding: EdgeInsets.all(spacing.lg),
            child: Hero(
              tag: 'game-cover-$igdbId',
              child: AppNetworkImage(
                url: coverUrl,
                fit: BoxFit.contain,
                maxDecodeWidth: 640,
                errorWidget: Icon(
                  Icons.sports_esports_outlined,
                  size: spacing.xl * 2,
                  color: colorScheme.surface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExpandableSummaryCard extends StatefulWidget {
  const _ExpandableSummaryCard({required this.summary});

  final String summary;

  @override
  State<_ExpandableSummaryCard> createState() => _ExpandableSummaryCardState();
}

class _ExpandableSummaryCardState extends State<_ExpandableSummaryCard> {
  static const int _collapseThreshold = 220;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final trimmed = widget.summary.trim();
    final isCollapsible = trimmed.length > _collapseThreshold;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              child: Text(
                trimmed.isNotEmpty ? trimmed : l10n.gameDetailNoSummary,
                maxLines: isCollapsible && !_expanded ? 4 : null,
                overflow: isCollapsible && !_expanded
                    ? TextOverflow.ellipsis
                    : null,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: trimmed.isNotEmpty
                      ? colorScheme.onSurface
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (isCollapsible) ...<Widget>[
              SizedBox(height: spacing.xs),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  key: const ValueKey<String>('game-detail-summary-toggle'),
                  onPressed: () => setState(() => _expanded = !_expanded),
                  child: Text(
                    _expanded
                        ? l10n.gameDetailSummaryReadLess
                        : l10n.gameDetailSummaryReadMore,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
