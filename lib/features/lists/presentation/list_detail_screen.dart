import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/lists/lists_ports.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_state_views.dart';
import '../domain/game_list.dart';
import 'list_entry_cover.dart';
import 'list_kind_ui.dart';
import 'lists_controller.dart';

enum _EntryMenuAction { move, remove }

class ListDetailScreen extends ConsumerWidget {
  const ListDetailScreen({super.key, required this.listId});

  final String listId;

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _toggleVisibility(
    BuildContext context,
    WidgetRef ref,
    UserGameList list,
  ) async {
    final l10n = context.l10n;
    try {
      await ref.read(myListsProvider.notifier).updateListVisibility(
            listId: list.id,
            isPublic: !list.isPublic,
          );
      if (context.mounted) {
        _showSnackBar(context, l10n.listsVisibilityUpdatedMessage);
      }
    } catch (error) {
      if (context.mounted) {
        _showSnackBar(context, localizedFailureMessage(error, l10n));
      }
    }
  }

  Future<void> _removeEntry(
    BuildContext context,
    WidgetRef ref,
    UserGameList list,
    ListGameEntry entry,
  ) async {
    final l10n = context.l10n;
    final listTitle = displayListName(
      kind: list.kind,
      rawName: list.name,
      l10n: l10n,
    );
    try {
      await ref.read(myListsProvider.notifier).setGameInList(
            igdbId: entry.gameId,
            listId: list.id,
            include: false,
          );
      if (context.mounted) {
        _showSnackBar(context, l10n.listsEntryRemovedMessage(listTitle));
      }
    } catch (error) {
      if (context.mounted) {
        _showSnackBar(context, localizedFailureMessage(error, l10n));
      }
    }
  }

  Future<void> _openMoveSheet(
    BuildContext context,
    ListGameEntry entry,
  ) async {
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final listsAsync = ref.watch(myListsProvider);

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
        final list = snapshot.findById(listId);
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

        return Scaffold(
          appBar: AppBar(
            title: Text(title),
            actions: <Widget>[
              IconButton(
                key: const ValueKey<String>('list-detail-visibility-button'),
                tooltip: list.isPublic
                    ? l10n.listsMakePrivateAction
                    : l10n.listsMakePublicAction,
                icon: Icon(
                  list.isPublic ? Icons.public : Icons.lock_outline,
                ),
                onPressed: () => _toggleVisibility(context, ref, list),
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
                          l10n.listsOfflineBanner,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSecondaryContainer,
                          ),
                        ),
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
                    : RefreshIndicator(
                        onRefresh: () =>
                            ref.read(myListsProvider.notifier).refresh(),
                        child: ListView.separated(
                          key: const ValueKey<String>('list-detail-entries'),
                          padding: EdgeInsets.all(spacing.md),
                          itemCount: list.entries.length,
                          separatorBuilder: (BuildContext _, int _) =>
                              SizedBox(height: spacing.sm),
                          itemBuilder: (BuildContext context, int index) {
                            final entry = list.entries[index];
                            final subtitleParts = <String>[
                              if (entry.releaseYear != null)
                                '${entry.releaseYear}',
                              if (entry.developer != null &&
                                  entry.developer!.trim().isNotEmpty)
                                entry.developer!.trim(),
                            ];

                            return Card(
                              key: ValueKey<String>(
                                'list-entry-card-${entry.gameId}',
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => context.push(
                                  AppRoutes.gameDetail(entry.gameId),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(spacing.sm),
                                  child: Row(
                                    children: <Widget>[
                                      Hero(
                                        tag: 'game-cover-${entry.gameId}',
                                        child: ListEntryCover(
                                          coverUrl: entry.coverUrl,
                                        ),
                                      ),
                                      SizedBox(width: spacing.md),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Text(
                                              entry.title,
                                              style:
                                                  context.textTheme.titleMedium,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            if (subtitleParts
                                                .isNotEmpty) ...<Widget>[
                                              SizedBox(height: spacing.xs),
                                              Text(
                                                subtitleParts.join(' · '),
                                                style: context
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      color: colorScheme
                                                          .onSurfaceVariant,
                                                    ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      PopupMenuButton<_EntryMenuAction>(
                                        key: ValueKey<String>(
                                          'list-entry-menu-${entry.gameId}',
                                        ),
                                        onSelected: (_EntryMenuAction action) {
                                          switch (action) {
                                            case _EntryMenuAction.move:
                                              _openMoveSheet(context, entry);
                                            case _EntryMenuAction.remove:
                                              _removeEntry(
                                                context,
                                                ref,
                                                list,
                                                entry,
                                              );
                                          }
                                        },
                                        itemBuilder: (BuildContext context) {
                                          return <
                                            PopupMenuEntry<_EntryMenuAction>
                                          >[
                                            PopupMenuItem<_EntryMenuAction>(
                                              value: _EntryMenuAction.move,
                                              child: Text(
                                                l10n.listsEntryMoveAction,
                                              ),
                                            ),
                                            PopupMenuItem<_EntryMenuAction>(
                                              value: _EntryMenuAction.remove,
                                              child: Text(
                                                l10n.listsEntryRemoveAction,
                                                style: TextStyle(
                                                  color: colorScheme.error,
                                                ),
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
