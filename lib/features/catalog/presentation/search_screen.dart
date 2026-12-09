import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_state_views.dart';
import '../domain/catalog_search_result.dart';
import '../domain/game.dart';
import '../domain/platform_filter.dart';
import 'catalog_providers.dart';
import 'game_cover_image.dart';
import 'igdb_attribution_footer.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = ref.read(catalogSearchControllerProvider).query;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _labelForPlatform(
    CatalogPlatformFilter filter,
    AppLocalizations l10n,
  ) {
    return switch (filter) {
      CatalogPlatformFilter.pc => l10n.platformFilterPc,
      CatalogPlatformFilter.playStation => l10n.platformFilterPlayStation,
      CatalogPlatformFilter.xbox => l10n.platformFilterXbox,
      CatalogPlatformFilter.nintendoSwitch => l10n.platformFilterSwitch,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final searchState = ref.watch(catalogSearchControllerProvider);
    final controller = ref.read(catalogSearchControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.searchTitle)),
      body: Column(
        children: <Widget>[
          Padding(
            padding: EdgeInsets.fromLTRB(
              spacing.md,
              spacing.sm,
              spacing.md,
              spacing.xs,
            ),
            child: TextField(
              key: const ValueKey<String>('catalog-search-field'),
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: controller.updateQuery,
              onSubmitted: controller.submitQuery,
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search_outlined),
                suffixIcon: searchState.query.isNotEmpty
                    ? IconButton(
                        key: const ValueKey<String>('catalog-search-clear'),
                        tooltip: l10n.searchClearTooltip,
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          controller.clearQuery();
                        },
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: spacing.xl + spacing.md,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: spacing.md),
              itemCount: CatalogPlatformFilter.values.length,
              separatorBuilder: (BuildContext _, int _) =>
                  SizedBox(width: spacing.sm),
              itemBuilder: (BuildContext context, int index) {
                final filter = CatalogPlatformFilter.values[index];
                final selected = searchState.selectedPlatforms.contains(filter);
                return FilterChip(
                  key: ValueKey<String>('platform-chip-${filter.apiKey}'),
                  label: Text(_labelForPlatform(filter, l10n)),
                  selected: selected,
                  onSelected: (_) => controller.togglePlatform(filter),
                );
              },
            ),
          ),
          const Divider(),
          Expanded(
            child: _SearchBody(
              searchState: searchState,
              onRetry: controller.retry,
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchBody extends StatelessWidget {
  const _SearchBody({required this.searchState, required this.onRetry});

  final CatalogSearchState searchState;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;

    if (!searchState.hasActiveCriteria) {
      return Column(
        children: <Widget>[
          Expanded(
            child: EmptyStateView(
              icon: Icons.sports_esports_outlined,
              title: l10n.searchPlaceholderTitle,
              subtitle: l10n.searchPlaceholderSubtitle,
            ),
          ),
          const IgdbAttributionFooter(),
        ],
      );
    }

    return searchState.results.when(
      loading: () => const LoadingStateView(),
      error: (Object error, StackTrace _) {
        if (error is NetworkFailure) {
          return OfflineStateView(onRetry: onRetry);
        }
        return ErrorStateView(
          subtitle: localizedFailureMessage(error, l10n),
          onRetry: onRetry,
        );
      },
      data: (CatalogSearchResult? result) {
        if (result == null || result.games.isEmpty) {
          return Column(
            children: <Widget>[
              Expanded(
                child: EmptyStateView(
                  icon: Icons.search_off_outlined,
                  title: l10n.searchEmptyResultsTitle,
                  subtitle: l10n.searchEmptyResultsSubtitle,
                ),
              ),
              const IgdbAttributionFooter(),
            ],
          );
        }

        return ListView.separated(
          padding: EdgeInsets.all(spacing.md),
          itemCount:
              result.games.length + (result.isStaleCache ? 2 : 1),
          separatorBuilder: (BuildContext _, int _) =>
              SizedBox(height: spacing.sm),
          itemBuilder: (BuildContext context, int index) {
            if (result.isStaleCache && index == 0) {
              return _StaleCacheBanner(message: l10n.searchStaleCacheNotice);
            }
            final gameIndex = result.isStaleCache ? index - 1 : index;
            if (gameIndex == result.games.length) {
              return const IgdbAttributionFooter();
            }
            final game = result.games[gameIndex];
            return _GameResultCard(
              game: game,
              onTap: () => context.push(
                AppRoutes.gameDetail(game.igdbId),
                extra: game,
              ),
            );
          },
        );
      },
    );
  }
}

class _StaleCacheBanner extends StatelessWidget {
  const _StaleCacheBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;

    return Container(
      padding: EdgeInsets.all(spacing.sm + spacing.xs),
      decoration: BoxDecoration(
        color: colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(spacing.radiusMd),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.cloud_off_outlined,
            size: spacing.iconSm,
            color: colorScheme.onTertiaryContainer,
          ),
          SizedBox(width: spacing.sm),
          Expanded(
            child: Text(
              message,
              style: context.textTheme.bodySmall?.copyWith(
                color: colorScheme.onTertiaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GameResultCard extends StatelessWidget {
  const _GameResultCard({required this.game, required this.onTap});

  final Game game;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final subtitleParts = <String>[
      if (game.releaseYear != null) '${game.releaseYear}',
      if (game.developer != null && game.developer!.isNotEmpty) game.developer!,
    ];

    final platformSummary = game.platforms
        .map((GamePlatform p) => p.displayLabel)
        .take(5)
        .join(' · ');

    return Card(
      key: ValueKey<String>('game-card-${game.igdbId}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(spacing.sm + spacing.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              GameCoverImage(
                coverUrl: game.coverUrl,
                width: spacing.xl * 2,
                height: spacing.xl * 2 + spacing.lg,
              ),
              SizedBox(width: spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      game.title,
                      style: context.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitleParts.isNotEmpty) ...<Widget>[
                      SizedBox(height: spacing.xs),
                      Text(
                        subtitleParts.join(' · '),
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (platformSummary.isNotEmpty) ...<Widget>[
                      SizedBox(height: spacing.sm),
                      Text(
                        platformSummary,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: colorScheme.primary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: spacing.xs),
              Icon(
                Icons.chevron_right,
                color: colorScheme.onSurfaceVariant,
                size: spacing.iconSm,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
