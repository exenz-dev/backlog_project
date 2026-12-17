import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/auth_session.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/lists/lists_ports.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/router/tab_reselect_notifier.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_state_views.dart';
import '../domain/catalog_search_result.dart';
import '../domain/catalog_sort_option.dart';
import '../domain/game.dart';
import '../domain/platform_filter.dart';
import 'catalog_providers.dart';
import 'game_cover_image.dart';
import 'game_lists_bottom_sheet.dart';
import 'igdb_attribution_footer.dart';
import 'search_results_skeleton.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final _resultsScrollController = ScrollController();
  bool _showRecentSearches = false;
  bool _showScrollToTop = false;

  @override
  void initState() {
    super.initState();
    _searchController.text = ref.read(catalogSearchControllerProvider).query;
    _searchFocusNode.addListener(_handleFocusChange);
    _resultsScrollController.addListener(_handleResultsScroll);
  }

  @override
  void dispose() {
    _searchFocusNode.removeListener(_handleFocusChange);
    _searchFocusNode.dispose();
    _resultsScrollController.removeListener(_handleResultsScroll);
    _resultsScrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _handleResultsScroll() {
    if (!mounted || !_resultsScrollController.hasClients) {
      return;
    }
    final shouldShow = _resultsScrollController.offset > 320;
    if (shouldShow != _showScrollToTop) {
      setState(() {
        _showScrollToTop = shouldShow;
      });
    }
  }

  Future<void> _scrollToTop() async {
    if (!_resultsScrollController.hasClients) {
      return;
    }
    await _resultsScrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _handleFocusChange() {
    if (!mounted) {
      return;
    }
    if (_searchFocusNode.hasFocus) {
      final history = ref.read(searchHistoryProvider);
      if (history.isNotEmpty) {
        setState(() {
          _showRecentSearches = true;
        });
      }
    } else if (_showRecentSearches) {
      setState(() {
        _showRecentSearches = false;
      });
    }
  }

  void _onQueryChanged(String value) {
    if (_showRecentSearches) {
      setState(() {
        _showRecentSearches = false;
      });
    }
    ref.read(catalogSearchControllerProvider.notifier).updateQuery(value);
  }

  void _onQuerySubmitted(String value) {
    setState(() {
      _showRecentSearches = false;
    });
    _searchFocusNode.unfocus();
    ref.read(catalogSearchControllerProvider.notifier).submitQuery(value);
  }

  void _onSelectRecentQuery(String query) {
    setState(() {
      _showRecentSearches = false;
    });
    _searchController.text = query;
    _searchController.selection = TextSelection.collapsed(offset: query.length);
    _searchFocusNode.unfocus();
    ref.read(catalogSearchControllerProvider.notifier).submitQuery(query);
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

  Future<void> _showContentFiltersSheet(BuildContext context) async {
    _searchFocusNode.unfocus();
    if (_showRecentSearches) {
      setState(() {
        _showRecentSearches = false;
      });
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (BuildContext sheetContext) {
        return const _ContentFiltersSheet();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final hasQuery = ref.watch(
      catalogSearchControllerProvider.select(
        (CatalogSearchState s) => s.query.isNotEmpty,
      ),
    );
    final history = ref.watch(searchHistoryProvider);
    final controller = ref.read(catalogSearchControllerProvider.notifier);

    ref.listen<int>(
      tabReselectProvider.select((TabReselectState s) => s.searchTick),
      (int? previous, int next) {
        if (previous != null && next != previous) {
          if (_resultsScrollController.hasClients &&
              _resultsScrollController.offset > 0) {
            _scrollToTop();
          }
          _searchFocusNode.requestFocus();
        }
      },
    );

    final showingHistory = _showRecentSearches && history.isNotEmpty;

    return ScaffoldMessenger(
      key: _messengerKey,
      child: Builder(
        builder: (BuildContext scaffoldContext) => Scaffold(
          appBar: AppBar(
            title: Text(l10n.searchTitle),
            actions: <Widget>[
              _FiltersActionButton(
                onPressed: () => _showContentFiltersSheet(scaffoldContext),
              ),
            ],
          ),
          floatingActionButton: !showingHistory && _showScrollToTop
              ? FloatingActionButton.small(
                  key: const ValueKey<String>('search-scroll-to-top-button'),
                  tooltip: l10n.searchScrollToTopTooltip,
                  onPressed: _scrollToTop,
                  child: const Icon(Icons.arrow_upward),
                )
              : null,
          body: Column(
            children: <Widget>[
              Padding(
                padding: EdgeInsets.fromLTRB(
                  spacing.md,
                  spacing.sm,
                  spacing.md,
                  spacing.sm,
                ),
                child: TextField(
                  key: const ValueKey<String>('catalog-search-field'),
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  textInputAction: TextInputAction.search,
                  onTap: () {
                    if (history.isNotEmpty && !_showRecentSearches) {
                      setState(() {
                        _showRecentSearches = true;
                      });
                    }
                  },
                  onChanged: _onQueryChanged,
                  onSubmitted: _onQuerySubmitted,
                  decoration: InputDecoration(
                    hintText: l10n.searchHint,
                    prefixIcon: const Icon(Icons.search_outlined),
                    suffixIcon: hasQuery
                        ? IconButton(
                            key: const ValueKey<String>('catalog-search-clear'),
                            tooltip: l10n.searchClearTooltip,
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchController.clear();
                              controller.clearQuery();
                              if (history.isNotEmpty &&
                                  _searchFocusNode.hasFocus) {
                                setState(() {
                                  _showRecentSearches = true;
                                });
                              }
                            },
                          )
                        : null,
                  ),
                ),
              ),
              _PlatformFiltersRow(
                labelForPlatform: (CatalogPlatformFilter filter) =>
                    _labelForPlatform(filter, l10n),
                onTogglePlatform: (CatalogPlatformFilter filter) {
                  if (_showRecentSearches) {
                    setState(() {
                      _showRecentSearches = false;
                    });
                  }
                  controller.togglePlatform(filter);
                },
              ),
              const Divider(),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: showingHistory
                      ? _RecentSearchesList(
                          key: const ValueKey<String>('search-history-pane'),
                          history: history,
                          onSelect: _onSelectRecentQuery,
                          onRemove: (String query) => ref
                              .read(searchHistoryProvider.notifier)
                              .remove(query),
                          onClearAll: () {
                            setState(() {
                              _showRecentSearches = false;
                            });
                            ref.read(searchHistoryProvider.notifier).clear();
                          },
                        )
                      : _SearchBody(
                          key: const ValueKey<String>('search-results-pane'),
                          scrollController: _resultsScrollController,
                          onRetry: controller.retry,
                          onRefresh: controller.retry,
                          onClearFilters: controller.clearPlatforms,
                          onSortChanged: controller.setSortOption,
                          onLoadMore: controller.loadMore,
                          onQuickAdd: (Game game) => showGameListsBottomSheet(
                            scaffoldContext,
                            ref,
                            game,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FiltersActionButton extends ConsumerWidget {
  const _FiltersActionButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final nonDefaultFilters = ref.watch(
      catalogSearchControllerProvider.select(
        (CatalogSearchState s) => s.contentFilters.nonDefaultCount,
      ),
    );

    return Padding(
      padding: EdgeInsets.only(right: spacing.xs),
      child: TextButton.icon(
        key: const ValueKey<String>('catalog-filters-button'),
        onPressed: onPressed,
        icon: Badge(
          isLabelVisible: nonDefaultFilters > 0,
          label: Text('$nonDefaultFilters'),
          child: const Icon(Icons.tune_outlined),
        ),
        label: Text(l10n.searchFiltersButton),
      ),
    );
  }
}

class _PlatformFiltersRow extends ConsumerWidget {
  const _PlatformFiltersRow({
    required this.labelForPlatform,
    required this.onTogglePlatform,
  });

  final String Function(CatalogPlatformFilter) labelForPlatform;
  final ValueChanged<CatalogPlatformFilter> onTogglePlatform;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.spacing;
    final selectedPlatforms = ref.watch(
      catalogSearchControllerProvider.select(
        (CatalogSearchState s) => s.selectedPlatforms,
      ),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: spacing.sm + spacing.xs),
      child: SizedBox(
        height: spacing.xl + spacing.sm,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: spacing.md),
          itemCount: CatalogPlatformFilter.values.length,
          separatorBuilder: (BuildContext _, int _) =>
              SizedBox(width: spacing.sm),
          itemBuilder: (BuildContext context, int index) {
            final filter = CatalogPlatformFilter.values[index];
            final selected = selectedPlatforms.contains(filter);
            return FilterChip(
              key: ValueKey<String>('platform-chip-${filter.apiKey}'),
              label: Text(labelForPlatform(filter)),
              selected: selected,
              onSelected: (_) => onTogglePlatform(filter),
            );
          },
        ),
      ),
    );
  }
}

class _RecentSearchesList extends StatelessWidget {
  const _RecentSearchesList({
    super.key,
    required this.history,
    required this.onSelect,
    required this.onRemove,
    required this.onClearAll,
  });

  final List<String> history;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onRemove;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;

    return ListView(
      key: const ValueKey<String>('recent-searches-list'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.symmetric(vertical: spacing.sm),
      children: <Widget>[
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: spacing.md,
            vertical: spacing.xs,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.searchRecentTitle,
                    style: context.textTheme.titleSmall?.copyWith(
                      color: context.colorScheme.primary,
                    ),
                  ),
                ),
              ),
              TextButton(
                key: const ValueKey<String>('clear-search-history-button'),
                onPressed: onClearAll,
                child: Text(l10n.searchClearHistory),
              ),
            ],
          ),
        ),
        for (final entry in history)
          ListTile(
            key: ValueKey<String>('recent-search-item-$entry'),
            leading: const Icon(Icons.history),
            title: Text(entry, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: IconButton(
              key: ValueKey<String>('recent-search-remove-$entry'),
              tooltip: l10n.searchRemoveRecentTooltip,
              icon: const Icon(Icons.close),
              onPressed: () => onRemove(entry),
            ),
            onTap: () => onSelect(entry),
          ),
      ],
    );
  }
}

class _SearchBody extends ConsumerWidget {
  const _SearchBody({
    super.key,
    required this.scrollController,
    required this.onRetry,
    required this.onRefresh,
    required this.onClearFilters,
    required this.onSortChanged,
    required this.onLoadMore,
    required this.onQuickAdd,
  });

  final ScrollController scrollController;
  final VoidCallback onRetry;
  final Future<void> Function() onRefresh;
  final VoidCallback onClearFilters;
  final ValueChanged<CatalogSortOption> onSortChanged;
  final VoidCallback onLoadMore;
  final ValueChanged<Game> onQuickAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final hasActiveCriteria = ref.watch(
      catalogSearchControllerProvider.select(
        (CatalogSearchState s) => s.hasActiveCriteria,
      ),
    );
    final results = ref.watch(
      catalogSearchControllerProvider.select(
        (CatalogSearchState s) => s.results,
      ),
    );
    final hasPlatformFilters = ref.watch(
      catalogSearchControllerProvider.select(
        (CatalogSearchState s) => s.selectedPlatforms.isNotEmpty,
      ),
    );
    final sortOption = ref.watch(
      catalogSearchControllerProvider.select(
        (CatalogSearchState s) => s.sortOption,
      ),
    );
    final isLoadingMore = ref.watch(
      catalogSearchControllerProvider.select(
        (CatalogSearchState s) => s.isLoadingMore,
      ),
    );

    if (!hasActiveCriteria) {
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

    return results.when(
      loading: () => const SearchResultsSkeleton(),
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
                  action: hasPlatformFilters
                      ? FilledButton.tonalIcon(
                          key: const ValueKey<String>(
                            'empty-clear-filters-button',
                          ),
                          onPressed: onClearFilters,
                          icon: const Icon(Icons.filter_alt_off_outlined),
                          label: Text(l10n.searchClearFilters),
                        )
                      : null,
                ),
              ),
              const IgdbAttributionFooter(),
            ],
          );
        }

        final games = sortCatalogGames(result.games, sortOption);
        final headerItems = 1 + (result.isStaleCache ? 1 : 0);
        final footerItems = 1 + (result.hasMore ? 1 : 0);

        return RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView.separated(
            key: const ValueKey<String>('catalog-results-list'),
            controller: scrollController,
            scrollCacheExtent: const ScrollCacheExtent.pixels(600),
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.all(spacing.md),
            itemCount: headerItems + games.length + footerItems,
            separatorBuilder: (BuildContext _, int _) =>
                SizedBox(height: spacing.sm),
            itemBuilder: (BuildContext context, int index) {
              if (index == 0) {
                return _ResultsControlBar(
                  count: games.length,
                  hasActiveFilters: hasPlatformFilters,
                  sortOption: sortOption,
                  onClearFilters: onClearFilters,
                  onSortChanged: onSortChanged,
                );
              }
              if (result.isStaleCache && index == 1) {
                return _StaleCacheBanner(message: l10n.searchStaleCacheNotice);
              }

              final gameIndex = index - headerItems;
              if (gameIndex < games.length) {
                final game = games[gameIndex];
                return _GameResultCard(
                  game: game,
                  onTap: () => context.push(
                    AppRoutes.gameDetail(game.igdbId),
                    extra: game,
                  ),
                  onQuickAdd: () => onQuickAdd(game),
                );
              }

              if (result.hasMore && gameIndex == games.length) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: spacing.sm),
                    child: FilledButton.tonal(
                      key: const ValueKey<String>('catalog-load-more-button'),
                      onPressed: isLoadingMore ? null : onLoadMore,
                      child: isLoadingMore
                          ? SizedBox(
                              width: spacing.iconSm,
                              height: spacing.iconSm,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : Text(l10n.searchLoadMore),
                    ),
                  ),
                );
              }

              return const IgdbAttributionFooter();
            },
          ),
        );
      },
    );
  }
}

class _ResultsControlBar extends StatelessWidget {
  const _ResultsControlBar({
    required this.count,
    required this.hasActiveFilters,
    required this.sortOption,
    required this.onClearFilters,
    required this.onSortChanged,
  });

  final int count;
  final bool hasActiveFilters;
  final CatalogSortOption sortOption;
  final VoidCallback onClearFilters;
  final ValueChanged<CatalogSortOption> onSortChanged;

  String _sortLabel(CatalogSortOption option, AppLocalizations l10n) {
    return switch (option) {
      CatalogSortOption.relevance => l10n.searchSortRelevance,
      CatalogSortOption.newestFirst => l10n.searchSortNewest,
      CatalogSortOption.oldestFirst => l10n.searchSortOldest,
      CatalogSortOption.titleAsc => l10n.searchSortTitleAsc,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: spacing.sm,
      runSpacing: spacing.xs,
      children: <Widget>[
        Text(
          l10n.searchResultsCount(count),
          key: const ValueKey<String>('catalog-results-count'),
          style: context.textTheme.labelLarge?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (hasActiveFilters)
              TextButton.icon(
                key: const ValueKey<String>('bar-clear-filters-button'),
                onPressed: onClearFilters,
                icon: Icon(Icons.filter_alt_off_outlined, size: spacing.iconSm),
                label: Text(l10n.searchClearFilters),
              ),
            PopupMenuButton<CatalogSortOption>(
              key: const ValueKey<String>('catalog-sort-button'),
              tooltip: l10n.searchSortLabel,
              initialValue: sortOption,
              onSelected: onSortChanged,
              itemBuilder: (BuildContext _) {
                return <PopupMenuEntry<CatalogSortOption>>[
                  for (final option in CatalogSortOption.values)
                    PopupMenuItem<CatalogSortOption>(
                      key: ValueKey<String>('sort-option-${option.name}'),
                      value: option,
                      child: Row(
                        children: <Widget>[
                          Icon(
                            option == sortOption
                                ? Icons.check
                                : Icons.sort_outlined,
                            size: spacing.iconSm,
                            color: option == sortOption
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
                      _sortLabel(sortOption, l10n),
                      style: context.textTheme.labelLarge?.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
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

class _GameResultCard extends ConsumerWidget {
  const _GameResultCard({
    required this.game,
    required this.onTap,
    required this.onQuickAdd,
  });

  final Game game;
  final VoidCallback onTap;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final session = ref.watch(authSessionProvider);
    final memberships = session == null
        ? const <GameListMembership>[]
        : (ref
                  .watch(gameMembershipsProvider(game.igdbId))
                  .asData
                  ?.value
                  .where((GameListMembership m) => m.containsGame)
                  .toList(growable: false) ??
              const <GameListMembership>[]);
    final inLibrary = memberships.isNotEmpty;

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
        onLongPress: onQuickAdd,
        child: Padding(
          padding: EdgeInsets.all(spacing.sm + spacing.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Hero(
                tag: 'game-cover-${game.igdbId}',
                child: GameCoverImage(
                  coverUrl: game.coverUrl,
                  width: spacing.xl * 2,
                  height: spacing.xl * 2 + spacing.lg,
                ),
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
                    if (inLibrary) ...<Widget>[
                      SizedBox(height: spacing.sm),
                      _LibraryMembershipBadges(
                        igdbId: game.igdbId,
                        memberships: memberships,
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                key: ValueKey<String>('search-quick-add-${game.igdbId}'),
                tooltip: l10n.searchQuickAddTooltip,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  inLibrary
                      ? Icons.bookmark_added_outlined
                      : Icons.bookmark_add_outlined,
                  color: inLibrary
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
                onPressed: onQuickAdd,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LibraryMembershipBadges extends StatelessWidget {
  const _LibraryMembershipBadges({
    required this.igdbId,
    required this.memberships,
  });

  final int igdbId;
  final List<GameListMembership> memberships;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;

    GameListMembership? exclusive;
    var isFavorite = false;
    var customCount = 0;
    for (final membership in memberships) {
      if (membership.isExclusive) {
        exclusive = membership;
      } else if (membership.kind == 'favorites') {
        isFavorite = true;
      } else {
        customCount++;
      }
    }

    return Wrap(
      key: ValueKey<String>('game-card-library-badge-$igdbId'),
      spacing: spacing.xs,
      runSpacing: spacing.xs,
      children: <Widget>[
        if (exclusive != null)
          _CompactBadge(
            icon: iconForMembershipKind(exclusive.kind),
            label: exclusive.listName,
            backgroundColor: colorScheme.primaryContainer,
            foregroundColor: colorScheme.onPrimaryContainer,
          ),
        if (isFavorite)
          _CompactBadge(
            icon: Icons.favorite,
            label: l10n.listsFixedKindFavorites,
            backgroundColor: colorScheme.secondaryContainer,
            foregroundColor: colorScheme.onSecondaryContainer,
          ),
        if (exclusive == null && !isFavorite && customCount > 0)
          _CompactBadge(
            icon: Icons.collections_bookmark_outlined,
            label: l10n.searchInLibraryListsCount(customCount),
            backgroundColor: colorScheme.surfaceContainerHighest,
            foregroundColor: colorScheme.onSurface,
          ),
      ],
    );
  }
}

class _CompactBadge extends StatelessWidget {
  const _CompactBadge({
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
        horizontal: spacing.sm,
        vertical: spacing.xs / 2,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(spacing.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: spacing.sm + spacing.xs, color: foregroundColor),
          SizedBox(width: spacing.xs),
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(
              color: foregroundColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _ContentFiltersSheet extends ConsumerWidget {
  const _ContentFiltersSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final filters = ref.watch(
      catalogSearchControllerProvider.select(
        (CatalogSearchState state) => state.contentFilters,
      ),
    );
    final controller = ref.read(catalogSearchControllerProvider.notifier);

    return SingleChildScrollView(
      key: const ValueKey<String>('catalog-filters-sheet'),
      padding: EdgeInsets.fromLTRB(
        spacing.md,
        0,
        spacing.md,
        spacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.searchFiltersSheetTitle,
                    style: context.textTheme.titleMedium,
                  ),
                ),
              ),
              TextButton(
                key: const ValueKey<String>('catalog-filters-reset-button'),
                onPressed: filters.isDefault
                    ? null
                    : controller.resetContentFilters,
                child: Text(l10n.searchFiltersReset),
              ),
            ],
          ),
          SizedBox(height: spacing.xs),
          const Divider(),
          SwitchListTile(
            key: const ValueKey<String>('filter-switch-dlcs'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.searchFilterIncludeDlcsTitle),
            subtitle: Text(l10n.searchFilterIncludeDlcsSubtitle),
            value: filters.includeDlcs,
            onChanged: (bool value) {
              controller.updateContentFilters(
                filters.copyWith(includeDlcs: value),
              );
            },
          ),
          SwitchListTile(
            key: const ValueKey<String>('filter-switch-mods'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.searchFilterIncludeModsTitle),
            subtitle: Text(l10n.searchFilterIncludeModsSubtitle),
            value: filters.includeMods,
            onChanged: (bool value) {
              controller.updateContentFilters(
                filters.copyWith(includeMods: value),
              );
            },
          ),
          SwitchListTile(
            key: const ValueKey<String>('filter-switch-fangames'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.searchFilterIncludeFangamesTitle),
            subtitle: Text(l10n.searchFilterIncludeFangamesSubtitle),
            value: filters.includeFangames,
            onChanged: (bool value) {
              controller.updateContentFilters(
                filters.copyWith(includeFangames: value),
              );
            },
          ),
        ],
      ),
    );
  }
}
