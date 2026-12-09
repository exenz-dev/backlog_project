import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_state_views.dart';
import '../domain/game.dart';
import 'catalog_providers.dart';
import 'game_cover_image.dart';
import 'igdb_attribution_footer.dart';

class GameDetailScreen extends ConsumerWidget {
  const GameDetailScreen({
    super.key,
    required this.igdbId,
    this.initialGame,
  });

  final int igdbId;
  final Game? initialGame;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final detailAsync = ref.watch(gameDetailProvider(igdbId));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          detailAsync.asData?.value.title ??
              initialGame?.title ??
              l10n.gameDetailTitle,
        ),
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

class _GameDetailContent extends StatelessWidget {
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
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
                  GameCoverImage(
                    coverUrl: game.coverUrl,
                    width: spacing.xl * 3 + spacing.md,
                    height: spacing.xl * 4 + spacing.lg,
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
          Card(
            child: Padding(
              padding: EdgeInsets.all(spacing.md),
              child: Text(
                game.summary.isNotEmpty
                    ? game.summary
                    : l10n.gameDetailNoSummary,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: game.summary.isNotEmpty
                      ? colorScheme.onSurface
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          SizedBox(height: spacing.lg),
          _DetailSectionHeader(title: l10n.gameDetailRatingSection),
          SizedBox(height: spacing.sm),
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
