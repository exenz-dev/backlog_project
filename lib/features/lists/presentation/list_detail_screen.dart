import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/lists/lists_ports.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_state_views.dart';
import '../domain/game_list.dart';
import '../domain/list_kind.dart';
import 'list_detail_preferences.dart';
import 'list_entry_cover.dart';
import 'list_kind_ui.dart';
import 'lists_controller.dart';

enum _EntryMenuAction { move, remove }

class ListDetailScreen extends ConsumerStatefulWidget {
  const ListDetailScreen({super.key, required this.listId});

  final String listId;

  @override
  ConsumerState<ListDetailScreen> createState() => _ListDetailScreenState();
}

class _ListDetailScreenState extends ConsumerState<ListDetailScreen> {
  final _filterController = TextEditingController();
  String _filterQuery = '';
  ListDetailSortOption _sortOption = ListDetailSortOption.addedNewest;
  final Set<int> _quickMoveBusyIds = <int>{};

  List<ListGameEntry>? _memoSourceEntries;
  String? _memoQuery;
  ListDetailSortOption? _memoSortOption;
  List<ListGameEntry> _memoResult = const <ListGameEntry>[];

  List<ListGameEntry> _getFilteredEntries(List<ListGameEntry> entries) {
    if (identical(_memoSourceEntries, entries) &&
        _memoQuery == _filterQuery &&
        _memoSortOption == _sortOption) {
      return _memoResult;
    }
    _memoSourceEntries = entries;
    _memoQuery = _filterQuery;
    _memoSortOption = _sortOption;
    _memoResult = filterAndSortListEntries(
      entries,
      query: _filterQuery,
      sortOption: _sortOption,
    );
    return _memoResult;
  }

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  void _showSnackBar(
    String message, {
    SnackBarAction? action,
  }) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: action,
        ),
      );
  }

  Future<void> _toggleVisibility(UserGameList list) async {
    final l10n = context.l10n;
    try {
      await ref.read(myListsProvider.notifier).updateListVisibility(
            listId: list.id,
            isPublic: !list.isPublic,
          );
      _showSnackBar(l10n.listsVisibilityUpdatedMessage);
    } catch (error) {
      _showSnackBar(localizedFailureMessage(error, l10n));
    }
  }

  Future<void> _removeEntry(
    UserGameList list,
    ListGameEntry entry,
  ) async {
    final l10n = context.l10n;
    final listTitle = displayListName(
      kind: list.kind,
      rawName: list.name,
      l10n: l10n,
    );
    final entrySnapshot = GameListEntrySnapshot(
      igdbId: entry.gameId,
      title: entry.title,
      coverUrl: entry.coverUrl,
      developer: entry.developer,
      releaseDate: entry.releaseDate,
    );
    try {
      await ref.read(myListsProvider.notifier).setGameInList(
            igdbId: entry.gameId,
            listId: list.id,
            include: false,
          );
      _showSnackBar(
        l10n.listsEntryRemovedMessage(listTitle),
        action: SnackBarAction(
          label: l10n.commonUndo,
          onPressed: () {
            _restoreEntry(
              list: list,
              listTitle: listTitle,
              snapshot: entrySnapshot,
            );
          },
        ),
      );
    } catch (error) {
      _showSnackBar(localizedFailureMessage(error, l10n));
    }
  }

  Future<void> _restoreEntry({
    required UserGameList list,
    required String listTitle,
    required GameListEntrySnapshot snapshot,
  }) async {
    final l10n = context.l10n;
    try {
      if (list.isExclusive) {
        await ref.read(myListsProvider.notifier).setGameExclusiveList(
              igdbId: snapshot.igdbId,
              targetListId: list.id,
              gameSnapshot: snapshot,
            );
      } else {
        await ref.read(myListsProvider.notifier).setGameInList(
              igdbId: snapshot.igdbId,
              listId: list.id,
              include: true,
              gameSnapshot: snapshot,
            );
      }
      _showSnackBar(l10n.listsEntryRestoredMessage(listTitle));
    } catch (error) {
      _showSnackBar(localizedFailureMessage(error, l10n));
    }
  }

  UserGameList? _quickAdvanceTarget(
    UserGameList currentList,
    List<UserGameList> allLists,
  ) {
    final GameListKind? targetKind = switch (currentList.kind) {
      GameListKind.backlog => GameListKind.playing,
      GameListKind.playing => GameListKind.finished,
      _ => null,
    };
    if (targetKind == null) {
      return null;
    }
    for (final candidate in allLists) {
      if (candidate.kind == targetKind) {
        return candidate;
      }
    }
    return null;
  }

  Future<void> _quickAdvanceEntry(
    ListGameEntry entry,
    UserGameList targetList,
  ) async {
    if (_quickMoveBusyIds.contains(entry.gameId)) {
      return;
    }
    final l10n = context.l10n;
    setState(() => _quickMoveBusyIds.add(entry.gameId));
    try {
      final outcome = await ref
          .read(myListsProvider.notifier)
          .setGameExclusiveList(
            igdbId: entry.gameId,
            targetListId: targetList.id,
            gameSnapshot: GameListEntrySnapshot(
              igdbId: entry.gameId,
              title: entry.title,
              coverUrl: entry.coverUrl,
              developer: entry.developer,
              releaseDate: entry.releaseDate,
            ),
          );
      if (outcome.wasMoved) {
        _showSnackBar(
          l10n.listsEntryMovedMessage(
            outcome.previousListName!,
            outcome.targetListName,
          ),
        );
      } else {
        _showSnackBar(l10n.listsEntryAddedMessage(outcome.targetListName));
      }
    } catch (error) {
      _showSnackBar(localizedFailureMessage(error, l10n));
    } finally {
      if (mounted) {
        setState(() => _quickMoveBusyIds.remove(entry.gameId));
      }
    }
  }

  Future<void> _openMoveSheet(ListGameEntry entry) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (BuildContext sheetContext) {
        return _MoveGameListsSheet(entry: entry);
      },
    );
  }

  String _sortLabel(ListDetailSortOption option, AppLocalizations l10n) {
    return switch (option) {
      ListDetailSortOption.addedNewest => l10n.listsDetailSortAddedNewest,
      ListDetailSortOption.titleAsc => l10n.listsDetailSortTitleAsc,
      ListDetailSortOption.titleDesc => l10n.listsDetailSortTitleDesc,
      ListDetailSortOption.releaseDateNewest =>
        l10n.listsDetailSortReleaseDate,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final listsAsync = ref.watch(myListsProvider);
    final viewMode = ref.watch(listDetailViewModeProvider);

    return listsAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.libraryTitle)),
        body: const LoadingStateView(),
      ),
      error: (Object error, StackTrace _) => Scaffold(
        appBar: AppBar(title: Text(l10n.libraryTitle)),
        body: error is NetworkFailure
            ? OfflineStateView(
                onRetry: () => ref.read(myListsProvider.notifier).refresh(),
              )
            : ErrorStateView(
                subtitle: localizedFailureMessage(error, l10n),
                onRetry: () => ref.read(myListsProvider.notifier).refresh(),
              ),
      ),
      data: (LibrarySnapshot snapshot) {
        final list = snapshot.findById(widget.listId);
        if (list == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.libraryTitle)),
            body: ErrorStateView(
              subtitle: l10n.listsErrorNotFound,
              onRetry: () => ref.read(myListsProvider.notifier).refresh(),
            ),
          );
        }

        final title = displayListName(
          kind: list.kind,
          rawName: list.name,
          l10n: l10n,
        );
        final quickTarget = _quickAdvanceTarget(list, snapshot.lists);
        final filteredEntries = _getFilteredEntries(list.entries);
        final offlineMessage = snapshot.cachedAt != null
            ? l10n.listsOfflineBannerWithDate(
                DateFormat('dd/MM HH:mm').format(snapshot.cachedAt!.toLocal()),
              )
            : l10n.listsOfflineBanner;

        return Scaffold(
          appBar: AppBar(
            title: Text(title),
            actions: <Widget>[
              if (list.entries.isNotEmpty)
                IconButton(
                  key: const ValueKey<String>('list-detail-view-mode-button'),
                  tooltip: viewMode == ListDetailViewMode.list
                      ? l10n.listsDetailViewGridTooltip
                      : l10n.listsDetailViewListTooltip,
                  icon: Icon(
                    viewMode == ListDetailViewMode.list
                        ? Icons.grid_view_outlined
                        : Icons.view_list_outlined,
                  ),
                  onPressed: () =>
                      ref.read(listDetailViewModeProvider.notifier).toggle(),
                ),
              IconButton(
                key: const ValueKey<String>('list-detail-visibility-button'),
                tooltip: list.isPublic
                    ? l10n.listsMakePrivateAction
                    : l10n.listsMakePublicAction,
                icon: Icon(
                  list.isPublic ? Icons.public : Icons.lock_outline,
                ),
                onPressed: () => _toggleVisibility(list),
              ),
            ],
          ),
          body: Column(
            children: <Widget>[
              if (snapshot.isFromOfflineCache)
                Container(
                  key: const ValueKey<String>(
                    'list-detail-offline-cache-banner',
                  ),
                  width: double.infinity,
                  color: colorScheme.secondaryContainer,
                  padding: EdgeInsets.symmetric(
                    horizontal: spacing.md,
                    vertical: spacing.sm,
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.wifi_off_outlined,
                        size: spacing.iconSm,
                        color: colorScheme.onSecondaryContainer,
                      ),
                      SizedBox(width: spacing.sm),
                      Expanded(
                        child: Text(
                          offlineMessage,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (list.entries.isNotEmpty)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    spacing.md,
                    spacing.sm,
                    spacing.md,
                    spacing.xs,
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          key: const ValueKey<String>(
                            'list-detail-search-field',
                          ),
                          controller: _filterController,
                          textInputAction: TextInputAction.search,
                          onChanged: (String value) {
                            setState(() => _filterQuery = value);
                          },
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: l10n.listsDetailSearchHint,
                            prefixIcon: const Icon(Icons.search_outlined),
                            suffixIcon: _filterQuery.isNotEmpty
                                ? IconButton(
                                    key: const ValueKey<String>(
                                      'list-detail-clear-search-button',
                                    ),
                                    tooltip: l10n.listsDetailClearSearchTooltip,
                                    icon: const Icon(Icons.close),
                                    onPressed: () {
                                      _filterController.clear();
                                      setState(() => _filterQuery = '');
                                    },
                                  )
                                : null,
                          ),
                        ),
                      ),
                      SizedBox(width: spacing.xs),
                      PopupMenuButton<ListDetailSortOption>(
                        key: const ValueKey<String>('list-detail-sort-button'),
                        tooltip: l10n.listsDetailSortTooltip,
                        initialValue: _sortOption,
                        onSelected: (ListDetailSortOption option) {
                          setState(() => _sortOption = option);
                        },
                        icon: const Icon(Icons.sort_outlined),
                        itemBuilder: (BuildContext _) {
                          return <PopupMenuEntry<ListDetailSortOption>>[
                            for (final option in ListDetailSortOption.values)
                              PopupMenuItem<ListDetailSortOption>(
                                key: ValueKey<String>(
                                  'list-sort-option-${option.name}',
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
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: list.entries.isEmpty
                    ? EmptyStateView(
                        icon: iconForListKind(list.kind),
                        title: l10n.listsDetailEmptyTitle,
                        subtitle: l10n.listsDetailEmptySubtitle,
                        action: FilledButton.tonalIcon(
                          onPressed: () => context.go(AppRoutes.search),
                          icon: const Icon(Icons.search),
                          label: Text(l10n.listsDetailGoToSearch),
                        ),
                      )
                    : filteredEntries.isEmpty
                    ? EmptyStateView(
                        icon: Icons.search_off_outlined,
                        title: l10n.listsDetailNoFilterMatchesTitle,
                        subtitle: l10n.listsDetailNoFilterMatchesSubtitle(
                          _filterQuery.trim(),
                        ),
                        action: FilledButton.tonal(
                          onPressed: () {
                            _filterController.clear();
                            setState(() => _filterQuery = '');
                          },
                          child: Text(l10n.listsDetailClearSearchTooltip),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () =>
                            ref.read(myListsProvider.notifier).refresh(),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: viewMode == ListDetailViewMode.grid
                              ? _EntriesGridView(
                                  key: const ValueKey<String>(
                                    'list-detail-grid',
                                  ),
                                  list: list,
                                  entries: filteredEntries,
                                  quickTarget: quickTarget,
                                  quickMoveBusyIds: _quickMoveBusyIds,
                                  onQuickAdvance: _quickAdvanceEntry,
                                  onOpenMove: _openMoveSheet,
                                  onRemove: (ListGameEntry entry) =>
                                      _removeEntry(list, entry),
                                )
                              : _EntriesListView(
                                  key: const ValueKey<String>(
                                    'list-detail-entries',
                                  ),
                                  list: list,
                                  entries: filteredEntries,
                                  quickTarget: quickTarget,
                                  quickMoveBusyIds: _quickMoveBusyIds,
                                  onQuickAdvance: _quickAdvanceEntry,
                                  onOpenMove: _openMoveSheet,
                                  onRemove: (ListGameEntry entry) =>
                                      _removeEntry(list, entry),
                                ),
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EntriesListView extends StatelessWidget {
  const _EntriesListView({
    super.key,
    required this.list,
    required this.entries,
    required this.quickTarget,
    required this.quickMoveBusyIds,
    required this.onQuickAdvance,
    required this.onOpenMove,
    required this.onRemove,
  });

  final UserGameList list;
  final List<ListGameEntry> entries;
  final UserGameList? quickTarget;
  final Set<int> quickMoveBusyIds;
  final Future<void> Function(ListGameEntry entry, UserGameList target)
  onQuickAdvance;
  final Future<void> Function(ListGameEntry entry) onOpenMove;
  final Future<void> Function(ListGameEntry entry) onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;

    return ListView.separated(
      scrollCacheExtent: const ScrollCacheExtent.pixels(600),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.all(spacing.md),
      itemCount: entries.length,
      separatorBuilder: (BuildContext _, int _) => SizedBox(height: spacing.sm),
      itemBuilder: (BuildContext context, int index) {
        final entry = entries[index];
        final subtitleParts = <String>[
          if (entry.releaseYear != null) '${entry.releaseYear}',
          if (entry.developer != null && entry.developer!.trim().isNotEmpty)
            entry.developer!.trim(),
        ];
        final isBusy = quickMoveBusyIds.contains(entry.gameId);

        return Card(
          key: ValueKey<String>('list-entry-card-${entry.gameId}'),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push(AppRoutes.gameDetail(entry.gameId)),
            child: Padding(
              padding: EdgeInsets.all(spacing.sm),
              child: Row(
                children: <Widget>[
                  Hero(
                    tag: 'game-cover-${entry.gameId}',
                    child: ListEntryCover(coverUrl: entry.coverUrl),
                  ),
                  SizedBox(width: spacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          entry.title,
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
                      ],
                    ),
                  ),
                  if (quickTarget != null)
                    IconButton(
                      key: ValueKey<String>('quick-move-entry-${entry.gameId}'),
                      tooltip: quickTarget!.kind == GameListKind.playing
                          ? l10n.listsQuickMoveToPlayingTooltip
                          : l10n.listsQuickMoveToFinishedTooltip,
                      icon: Icon(
                        quickTarget!.kind == GameListKind.playing
                            ? Icons.play_arrow_outlined
                            : Icons.check_circle_outline,
                        color: colorScheme.primary,
                      ),
                      onPressed: isBusy
                          ? null
                          : () => onQuickAdvance(entry, quickTarget!),
                    ),
                  PopupMenuButton<_EntryMenuAction>(
                    key: ValueKey<String>('list-entry-menu-${entry.gameId}'),
                    onSelected: (_EntryMenuAction action) {
                      switch (action) {
                        case _EntryMenuAction.move:
                          onOpenMove(entry);
                        case _EntryMenuAction.remove:
                          onRemove(entry);
                      }
                    },
                    itemBuilder: (BuildContext context) {
                      return <PopupMenuEntry<_EntryMenuAction>>[
                        PopupMenuItem<_EntryMenuAction>(
                          value: _EntryMenuAction.move,
                          child: Text(l10n.listsEntryMoveAction),
                        ),
                        PopupMenuItem<_EntryMenuAction>(
                          value: _EntryMenuAction.remove,
                          child: Text(
                            l10n.listsEntryRemoveAction,
                            style: TextStyle(color: colorScheme.error),
                          ),
                        ),
                      ];
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EntriesGridView extends StatelessWidget {
  const _EntriesGridView({
    super.key,
    required this.list,
    required this.entries,
    required this.quickTarget,
    required this.quickMoveBusyIds,
    required this.onQuickAdvance,
    required this.onOpenMove,
    required this.onRemove,
  });

  final UserGameList list;
  final List<ListGameEntry> entries;
  final UserGameList? quickTarget;
  final Set<int> quickMoveBusyIds;
  final Future<void> Function(ListGameEntry entry, UserGameList target)
  onQuickAdvance;
  final Future<void> Function(ListGameEntry entry) onOpenMove;
  final Future<void> Function(ListGameEntry entry) onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;

    return GridView.builder(
      scrollCacheExtent: const ScrollCacheExtent.pixels(600),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.all(spacing.md),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 190,
        childAspectRatio: 0.58,
        crossAxisSpacing: spacing.sm,
        mainAxisSpacing: spacing.sm,
      ),
      itemCount: entries.length,
      itemBuilder: (BuildContext context, int index) {
        final entry = entries[index];
        final isBusy = quickMoveBusyIds.contains(entry.gameId);

        return Card(
          key: ValueKey<String>('list-entry-grid-card-${entry.gameId}'),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push(AppRoutes.gameDetail(entry.gameId)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      Hero(
                        tag: 'game-cover-${entry.gameId}',
                        child: ListEntryCover(
                          coverUrl: entry.coverUrl,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                      ),
                      Positioned(
                        top: spacing.xs,
                        right: spacing.xs,
                        child: Material(
                          color: colorScheme.surface.withValues(alpha: 0.85),
                          shape: const CircleBorder(),
                          child: PopupMenuButton<_EntryMenuAction>(
                            key: ValueKey<String>(
                              'list-entry-menu-${entry.gameId}',
                            ),
                            padding: EdgeInsets.zero,
                            iconSize: spacing.iconSm,
                            onSelected: (_EntryMenuAction action) {
                              switch (action) {
                                case _EntryMenuAction.move:
                                  onOpenMove(entry);
                                case _EntryMenuAction.remove:
                                  onRemove(entry);
                              }
                            },
                            itemBuilder: (BuildContext context) {
                              return <PopupMenuEntry<_EntryMenuAction>>[
                                PopupMenuItem<_EntryMenuAction>(
                                  value: _EntryMenuAction.move,
                                  child: Text(l10n.listsEntryMoveAction),
                                ),
                                PopupMenuItem<_EntryMenuAction>(
                                  value: _EntryMenuAction.remove,
                                  child: Text(
                                    l10n.listsEntryRemoveAction,
                                    style: TextStyle(color: colorScheme.error),
                                  ),
                                ),
                              ];
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(spacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        entry.title,
                        style: context.textTheme.titleSmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (quickTarget != null) ...<Widget>[
                        SizedBox(height: spacing.xs),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.tonalIcon(
                            key: ValueKey<String>(
                              'quick-move-entry-${entry.gameId}',
                            ),
                            style: FilledButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.symmetric(
                                horizontal: spacing.xs,
                              ),
                            ),
                            onPressed: isBusy
                                ? null
                                : () => onQuickAdvance(entry, quickTarget!),
                            icon: Icon(
                              quickTarget!.kind == GameListKind.playing
                                  ? Icons.play_arrow_outlined
                                  : Icons.check_circle_outline,
                              size: spacing.md,
                            ),
                            label: Text(
                              quickTarget!.kind == GameListKind.playing
                                  ? l10n.listsQuickMoveToPlayingShort
                                  : l10n.listsQuickMoveToFinishedShort,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MoveGameListsSheet extends ConsumerStatefulWidget {
  const _MoveGameListsSheet({required this.entry});

  final ListGameEntry entry;

  @override
  ConsumerState<_MoveGameListsSheet> createState() =>
      _MoveGameListsSheetState();
}

class _MoveGameListsSheetState extends ConsumerState<_MoveGameListsSheet> {
  bool _busy = false;

  GameListEntrySnapshot get _snapshot => GameListEntrySnapshot(
    igdbId: widget.entry.gameId,
    title: widget.entry.title,
    coverUrl: widget.entry.coverUrl,
    developer: widget.entry.developer,
    releaseDate: widget.entry.releaseDate,
  );

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _selectExclusive(UserGameList target, bool alreadyInTarget) async {
    if (_busy) {
      return;
    }
    final l10n = context.l10n;
    final targetTitle = displayListName(
      kind: target.kind,
      rawName: target.name,
      l10n: l10n,
    );

    setState(() => _busy = true);
    try {
      if (alreadyInTarget) {
        await ref.read(myListsProvider.notifier).setGameInList(
              igdbId: widget.entry.gameId,
              listId: target.id,
              include: false,
            );
        _showMessage(l10n.listsEntryRemovedMessage(targetTitle));
      } else {
        final outcome = await ref
            .read(myListsProvider.notifier)
            .setGameExclusiveList(
              igdbId: widget.entry.gameId,
              targetListId: target.id,
              gameSnapshot: _snapshot,
            );
        if (outcome.wasMoved) {
          _showMessage(
            l10n.listsEntryMovedMessage(
              outcome.previousListName!,
              outcome.targetListName,
            ),
          );
        } else {
          _showMessage(l10n.listsEntryAddedMessage(outcome.targetListName));
        }
      }
    } catch (error) {
      _showMessage(localizedFailureMessage(error, l10n));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _toggleOther(UserGameList list, bool include) async {
    if (_busy) {
      return;
    }
    final l10n = context.l10n;
    final title = displayListName(
      kind: list.kind,
      rawName: list.name,
      l10n: l10n,
    );
    setState(() => _busy = true);
    try {
      await ref.read(myListsProvider.notifier).setGameInList(
            igdbId: widget.entry.gameId,
            listId: list.id,
            include: include,
            gameSnapshot: _snapshot,
          );
      _showMessage(
        include
            ? l10n.listsEntryAddedMessage(title)
            : l10n.listsEntryRemovedMessage(title),
      );
    } catch (error) {
      _showMessage(localizedFailureMessage(error, l10n));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final lists = ref.watch(myListsProvider).asData?.value.lists ??
        const <UserGameList>[];

    final exclusiveLists = lists
        .where((UserGameList list) => list.isExclusive)
        .toList(growable: false);
    final otherLists = lists
        .where((UserGameList list) => !list.isExclusive)
        .toList(growable: false);

    return SingleChildScrollView(
      key: const ValueKey<String>('move-game-lists-sheet'),
      padding: EdgeInsets.fromLTRB(spacing.md, 0, spacing.md, spacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            widget.entry.title,
            style: context.textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: spacing.xs),
          Text(
            l10n.gameDetailListsExclusiveSection,
            style: context.textTheme.labelLarge?.copyWith(
              color: colorScheme.primary,
            ),
          ),
          SizedBox(height: spacing.xs),
          Text(
            l10n.gameDetailListsExclusiveHelper,
            style: context.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: spacing.sm),
          for (final list in exclusiveLists)
            ListTile(
              key: ValueKey<String>('move-sheet-exclusive-${list.id}'),
              contentPadding: EdgeInsets.zero,
              leading: Icon(iconForListKind(list.kind)),
              title: Text(
                displayListName(
                  kind: list.kind,
                  rawName: list.name,
                  l10n: l10n,
                ),
              ),
              trailing: Icon(
                list.containsGame(widget.entry.gameId)
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: list.containsGame(widget.entry.gameId)
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
              enabled: !_busy,
              onTap: () => _selectExclusive(
                list,
                list.containsGame(widget.entry.gameId),
              ),
            ),
          if (otherLists.isNotEmpty) ...<Widget>[
            const Divider(),
            SizedBox(height: spacing.xs),
            Text(
              l10n.gameDetailListsOtherSection,
              style: context.textTheme.labelLarge?.copyWith(
                color: colorScheme.primary,
              ),
            ),
            for (final list in otherLists)
              CheckboxListTile(
                key: ValueKey<String>('move-sheet-other-${list.id}'),
                contentPadding: EdgeInsets.zero,
                secondary: Icon(iconForListKind(list.kind)),
                title: Text(
                  displayListName(
                    kind: list.kind,
                    rawName: list.name,
                    l10n: l10n,
                  ),
                ),
                value: list.containsGame(widget.entry.gameId),
                onChanged: _busy
                    ? null
                    : (bool? checked) => _toggleOther(list, checked == true),
              ),
          ],
        ],
      ),
    );
  }
}
