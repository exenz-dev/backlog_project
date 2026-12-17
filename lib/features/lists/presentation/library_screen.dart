import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/auth_session.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/router/tab_reselect_notifier.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/app_state_views.dart';
import '../domain/game_list.dart';
import '../domain/list_kind.dart';
import 'library_lists_skeleton.dart';
import 'list_kind_ui.dart';
import 'lists_controller.dart';

enum _ListMenuAction { toggleVisibility, rename, delete }

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  final _scrollController = ScrollController();
  bool _reordering = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message) {
    if (!mounted) {
      return;
    }
    _messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openCreateListDialog() async {
    final l10n = context.l10n;
    final result = await showDialog<_CreateOrRenameListResult>(
      context: context,
      builder: (BuildContext dialogContext) => const _CreateOrRenameListDialog(
        isRename: false,
      ),
    );
    if (result == null || !mounted) {
      return;
    }

    try {
      await ref.read(myListsProvider.notifier).createCustomList(
            name: result.name,
            isPublic: result.isPublic,
          );
      _showSnackBar(l10n.listsCreatedMessage);
    } catch (error) {
      _showSnackBar(localizedFailureMessage(error, l10n));
    }
  }

  Future<void> _openRenameListDialog(UserGameList list) async {
    final l10n = context.l10n;
    final result = await showDialog<_CreateOrRenameListResult>(
      context: context,
      builder: (BuildContext dialogContext) => _CreateOrRenameListDialog(
        isRename: true,
        initialName: list.name,
        initialIsPublic: list.isPublic,
      ),
    );
    if (result == null || !mounted) {
      return;
    }

    try {
      await ref.read(myListsProvider.notifier).renameList(
            listId: list.id,
            name: result.name,
          );
      _showSnackBar(l10n.listsRenamedMessage);
    } catch (error) {
      _showSnackBar(localizedFailureMessage(error, l10n));
    }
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

  Future<void> _confirmDeleteList(UserGameList list) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.listsDeleteDialogTitle),
          content: Text(l10n.listsDeleteDialogMessage(list.name)),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              key: const ValueKey<String>('confirm-delete-list-button'),
              style: FilledButton.styleFrom(
                backgroundColor: context.colorScheme.error,
                foregroundColor: context.colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.listsDeleteAction),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    try {
      await ref.read(myListsProvider.notifier).deleteCustomList(listId: list.id);
      _showSnackBar(l10n.listsDeletedMessage);
    } catch (error) {
      _showSnackBar(localizedFailureMessage(error, l10n));
    }
  }

  Future<void> _handleReorder(
    List<UserGameList> lists,
    int oldIndex,
    int newIndex,
  ) async {
    final l10n = context.l10n;
    if (oldIndex == newIndex) {
      return;
    }

    final reordered = List<UserGameList>.from(lists);
    final moved = reordered.removeAt(oldIndex);
    reordered.insert(newIndex, moved);

    try {
      await ref
          .read(myListsProvider.notifier)
          .reorderLists(reordered.map((UserGameList l) => l.id).toList());
    } catch (error) {
      _showSnackBar(localizedFailureMessage(error, l10n));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final session = ref.watch(authSessionProvider);

    ref.listen<int>(
      tabReselectProvider.select((TabReselectState s) => s.libraryTick),
      (int? previous, int next) {
        if (previous != null &&
            next != previous &&
            _scrollController.hasClients) {
          _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
          );
        }
      },
    );

    if (session == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.libraryTitle)),
        body: EmptyStateView(
          icon: Icons.collections_bookmark_outlined,
          title: l10n.listsGuestTitle,
          subtitle: l10n.listsGuestSubtitle,
          action: FilledButton.icon(
            key: const ValueKey<String>('library-sign-in-button'),
            onPressed: () => context.push(AppRoutes.login),
            icon: const Icon(Icons.login),
            label: Text(l10n.authLoginTitle),
          ),
        ),
      );
    }

    final listsAsync = ref.watch(myListsProvider);
    final loadedLists = listsAsync.asData?.value.lists;

    return ScaffoldMessenger(
      key: _messengerKey,
      child: Scaffold(
        appBar: AppBar(
        title: Text(l10n.libraryTitle),
        actions: <Widget>[
          if (loadedLists != null && loadedLists.length > 1)
            _reordering
                ? TextButton(
                    key: const ValueKey<String>('library-reorder-done-button'),
                    onPressed: () => setState(() => _reordering = false),
                    child: Text(l10n.listsReorderDoneButton),
                  )
                : IconButton(
                    key: const ValueKey<String>('library-reorder-button'),
                    tooltip: l10n.listsReorderToggleTooltip,
                    icon: const Icon(Icons.swap_vert),
                    onPressed: () => setState(() => _reordering = true),
                  ),
        ],
      ),
      floatingActionButton: loadedLists != null && !_reordering
          ? FloatingActionButton.extended(
              key: const ValueKey<String>('library-create-list-fab'),
              onPressed: _openCreateListDialog,
              icon: const Icon(Icons.add),
              label: Text(l10n.listsCreateButton),
            )
          : null,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: listsAsync.when(
          loading: () => const LibraryListsSkeleton(),
        error: (Object error, StackTrace _) {
          if (error is NetworkFailure) {
            return OfflineStateView(
              onRetry: () => ref.read(myListsProvider.notifier).refresh(),
            );
          }
          return ErrorStateView(
            subtitle: localizedFailureMessage(error, l10n),
            onRetry: () => ref.read(myListsProvider.notifier).refresh(),
          );
        },
        data: (LibrarySnapshot snapshot) {
          final lists = snapshot.lists;
          if (lists.isEmpty) {
            return EmptyStateView(
              icon: Icons.collections_bookmark_outlined,
              title: l10n.libraryPlaceholderTitle,
              subtitle: l10n.libraryPlaceholderSubtitle,
              action: FilledButton.icon(
                onPressed: _openCreateListDialog,
                icon: const Icon(Icons.add),
                label: Text(l10n.listsCreateButton),
              ),
            );
          }

          final offlineMessage = snapshot.cachedAt != null
              ? l10n.listsOfflineBannerWithDate(
                  DateFormat('dd/MM HH:mm').format(snapshot.cachedAt!.toLocal()),
                )
              : l10n.listsOfflineBanner;

          return Column(
            children: <Widget>[
              if (snapshot.isFromOfflineCache)
                _OfflineCacheBanner(
                  message: offlineMessage,
                  onRetry: () => ref.read(myListsProvider.notifier).refresh(),
                ),
              if (_reordering)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    spacing.md,
                    spacing.sm,
                    spacing.md,
                    spacing.xs,
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.drag_indicator,
                        size: spacing.iconSm,
                        color: context.colorScheme.primary,
                      ),
                      SizedBox(width: spacing.sm),
                      Expanded(
                        child: Text(
                          l10n.listsReorderHint,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: context.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: _reordering
                    ? ReorderableListView.builder(
                        key: const ValueKey<String>('library-reorderable-list'),
                        padding: EdgeInsets.fromLTRB(
                          spacing.md,
                          spacing.sm,
                          spacing.md,
                          spacing.xl,
                        ),
                        itemCount: lists.length,
                        onReorderItem: (int oldIndex, int newIndex) =>
                            _handleReorder(lists, oldIndex, newIndex),
                        itemBuilder: (BuildContext context, int index) {
                          final list = lists[index];
                          return Padding(
                            key: ValueKey<String>('reorder-list-${list.id}'),
                            padding: EdgeInsets.only(bottom: spacing.sm),
                            child: _ListCard(
                              list: list,
                              reordering: true,
                              index: index,
                              onTap: null,
                              onAction: null,
                            ),
                          );
                        },
                      )
                    : RefreshIndicator(
                        onRefresh: () =>
                            ref.read(myListsProvider.notifier).refresh(),
                        child: ListView.separated(
                          key: const ValueKey<String>('library-lists-view'),
                          controller: _scrollController,
                          padding: EdgeInsets.fromLTRB(
                            spacing.md,
                            spacing.md,
                            spacing.md,
                            spacing.xl * 2 + spacing.lg,
                          ),
                          itemCount: lists.length + 1,
                          separatorBuilder: (BuildContext _, int _) =>
                              SizedBox(height: spacing.sm),
                          itemBuilder: (BuildContext context, int index) {
                            if (index == 0) {
                              return _LibrarySummaryBar(lists: lists);
                            }
                            final listIndex = index - 1;
                            final list = lists[listIndex];
                            return _ListCard(
                              list: list,
                              reordering: false,
                              index: listIndex,
                              onTap: () =>
                                  context.push(AppRoutes.listDetail(list.id)),
                              onAction: (_ListMenuAction action) {
                                switch (action) {
                                  case _ListMenuAction.toggleVisibility:
                                    _toggleVisibility(list);
                                  case _ListMenuAction.rename:
                                    _openRenameListDialog(list);
                                  case _ListMenuAction.delete:
                                    _confirmDeleteList(list);
                                }
                              },
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
      ),
      ),
    );
  }
}

class _OfflineCacheBanner extends StatelessWidget {
  const _OfflineCacheBanner({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;

    return Container(
      key: const ValueKey<String>('library-offline-cache-banner'),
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
              message,
              style: context.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSecondaryContainer,
              ),
            ),
          ),
          IconButton(
            tooltip: context.l10n.commonRetry,
            icon: Icon(
              Icons.refresh,
              color: colorScheme.onSecondaryContainer,
            ),
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  const _ListCard({
    required this.list,
    required this.reordering,
    required this.index,
    required this.onTap,
    required this.onAction,
  });

  final UserGameList list;
  final bool reordering;
  final int index;
  final VoidCallback? onTap;
  final ValueChanged<_ListMenuAction>? onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final title = displayListName(
      kind: list.kind,
      rawName: list.name,
      l10n: l10n,
    );

    return Card(
      key: ValueKey<String>('library-list-card-${list.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(spacing.md),
          child: Row(
            children: <Widget>[
              _ListCoverPreview(list: list),
              SizedBox(width: spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: context.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: spacing.xs),
                    Wrap(
                      spacing: spacing.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          l10n.listsGamesCount(list.entries.length),
                          style: context.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              list.isPublic
                                  ? Icons.public_outlined
                                  : Icons.lock_outline,
                              size: spacing.md,
                              color: list.isPublic
                                  ? colorScheme.primary
                                  : colorScheme.onSurfaceVariant,
                            ),
                            SizedBox(width: spacing.xs),
                            Text(
                              list.isPublic
                                  ? l10n.listsVisibilityPublicBadge
                                  : l10n.listsVisibilityPrivateBadge,
                              style: context.textTheme.labelSmall?.copyWith(
                                color: list.isPublic
                                    ? colorScheme.primary
                                    : colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (reordering)
                ReorderableDragStartListener(
                  index: index,
                  child: Padding(
                    padding: EdgeInsets.all(spacing.xs),
                    child: Icon(
                      Icons.drag_handle,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                PopupMenuButton<_ListMenuAction>(
                  key: ValueKey<String>('list-card-menu-${list.id}'),
                  onSelected: onAction,
                  itemBuilder: (BuildContext context) {
                    return <PopupMenuEntry<_ListMenuAction>>[
                      PopupMenuItem<_ListMenuAction>(
                        value: _ListMenuAction.toggleVisibility,
                        child: Text(
                          list.isPublic
                              ? l10n.listsMakePrivateAction
                              : l10n.listsMakePublicAction,
                        ),
                      ),
                      if (!list.isFixed) ...<PopupMenuEntry<_ListMenuAction>>[
                        PopupMenuItem<_ListMenuAction>(
                          value: _ListMenuAction.rename,
                          child: Text(l10n.listsRenameAction),
                        ),
                        PopupMenuItem<_ListMenuAction>(
                          value: _ListMenuAction.delete,
                          child: Text(
                            l10n.listsDeleteAction,
                            style: TextStyle(color: colorScheme.error),
                          ),
                        ),
                      ],
                    ];
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CreateOrRenameListResult {
  const _CreateOrRenameListResult({
    required this.name,
    required this.isPublic,
  });

  final String name;
  final bool isPublic;
}

class _CreateOrRenameListDialog extends StatefulWidget {
  const _CreateOrRenameListDialog({
    required this.isRename,
    this.initialName = '',
    this.initialIsPublic = false,
  });

  final bool isRename;
  final String initialName;
  final bool initialIsPublic;

  @override
  State<_CreateOrRenameListDialog> createState() =>
      _CreateOrRenameListDialogState();
}

class _CreateOrRenameListDialogState extends State<_CreateOrRenameListDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late bool _isPublic;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _isPublic = widget.initialIsPublic;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    Navigator.of(context).pop(
      _CreateOrRenameListResult(
        name: _nameController.text.trim(),
        isPublic: _isPublic,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;

    return AlertDialog(
      title: Text(
        widget.isRename
            ? l10n.listsRenameDialogTitle
            : l10n.listsCreateDialogTitle,
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextFormField(
              key: const ValueKey<String>('list-name-field'),
              controller: _nameController,
              autofocus: true,
              maxLength: 60,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: l10n.listsNameLabel,
                hintText: l10n.listsNameHint,
              ),
              validator: (String? value) {
                final trimmed = (value ?? '').trim();
                if (trimmed.isEmpty) {
                  return l10n.listsNameRequired;
                }
                if (trimmed.length > 60) {
                  return l10n.listsNameTooLong;
                }
                return null;
              },
            ),
            if (!widget.isRename) ...<Widget>[
              SizedBox(height: spacing.xs),
              SwitchListTile(
                key: const ValueKey<String>('list-public-switch'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.listsVisibilityPublicLabel),
                subtitle: Text(l10n.listsVisibilityPublicSubtitle),
                value: _isPublic,
                onChanged: (bool value) => setState(() => _isPublic = value),
              ),
            ],
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          key: const ValueKey<String>('list-dialog-submit-button'),
          onPressed: _submit,
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}

class _LibrarySummaryBar extends StatelessWidget {
  const _LibrarySummaryBar({required this.lists});

  final List<UserGameList> lists;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;

    final uniqueGameIds = <int>{};
    var playingCount = 0;
    var finishedCount = 0;
    for (final list in lists) {
      for (final entry in list.entries) {
        uniqueGameIds.add(entry.gameId);
      }
      if (list.kind == GameListKind.playing) {
        playingCount = list.entries.length;
      } else if (list.kind == GameListKind.finished) {
        finishedCount = list.entries.length;
      }
    }

    return Padding(
      key: const ValueKey<String>('library-summary-bar'),
      padding: EdgeInsets.only(bottom: spacing.xs),
      child: Wrap(
        spacing: spacing.sm,
        runSpacing: spacing.xs,
        children: <Widget>[
          _SummaryPill(
            icon: Icons.collections_bookmark_outlined,
            label: l10n.librarySummaryUniqueGames(uniqueGameIds.length),
            backgroundColor: colorScheme.surfaceContainerHighest,
            foregroundColor: colorScheme.onSurface,
          ),
          _SummaryPill(
            icon: Icons.sports_esports_outlined,
            label: l10n.librarySummaryPlaying(playingCount),
            backgroundColor: colorScheme.primaryContainer,
            foregroundColor: colorScheme.onPrimaryContainer,
          ),
          _SummaryPill(
            icon: Icons.check_circle_outline,
            label: l10n.librarySummaryFinished(finishedCount),
            backgroundColor: colorScheme.secondaryContainer,
            foregroundColor: colorScheme.onSecondaryContainer,
          ),
        ],
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({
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
        horizontal: spacing.sm + spacing.xs,
        vertical: spacing.xs + spacing.xs / 2,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(spacing.radiusLg),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: spacing.md, color: foregroundColor),
          SizedBox(width: spacing.xs),
          Text(
            label,
            style: context.textTheme.labelMedium?.copyWith(
              color: foregroundColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _ListCoverPreview extends StatelessWidget {
  const _ListCoverPreview({required this.list});

  final UserGameList list;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final boxSize = spacing.xl + spacing.md;

    final covers = <String>[];
    for (final entry in list.entries) {
      final url = entry.coverUrl?.trim();
      if (url != null && url.isNotEmpty && !covers.contains(url)) {
        covers.add(url);
        if (covers.length == 4) {
          break;
        }
      }
    }

    if (covers.isEmpty) {
      return Container(
        width: boxSize,
        height: boxSize,
        decoration: BoxDecoration(
          color: list.isFixed
              ? colorScheme.primaryContainer
              : colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(spacing.radiusMd),
        ),
        child: Icon(
          iconForListKind(list.kind),
          color: list.isFixed
              ? colorScheme.onPrimaryContainer
              : colorScheme.onSecondaryContainer,
        ),
      );
    }

    Widget coverTile(String url) {
      return AppNetworkImage(
        url: url,
        maxDecodeWidth: boxSize,
        fit: BoxFit.cover,
        errorWidget: Container(
          color: colorScheme.surfaceContainerHighest,
          child: Icon(
            iconForListKind(list.kind),
            size: spacing.md,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    return RepaintBoundary(
      child: ClipRRect(
        key: ValueKey<String>('library-list-mosaic-${list.id}'),
        borderRadius: BorderRadius.circular(spacing.radiusMd),
        child: SizedBox(
          width: boxSize,
          height: boxSize,
          child: covers.length == 1
              ? coverTile(covers.first)
              : covers.length == 2
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(child: coverTile(covers[0])),
                    SizedBox(width: spacing.xs / 2),
                    Expanded(child: coverTile(covers[1])),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Expanded(child: coverTile(covers[0])),
                          SizedBox(width: spacing.xs / 2),
                          Expanded(child: coverTile(covers[1])),
                        ],
                      ),
                    ),
                    SizedBox(height: spacing.xs / 2),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Expanded(child: coverTile(covers[2])),
                          SizedBox(width: spacing.xs / 2),
                          Expanded(
                            child: covers.length >= 4
                                ? coverTile(covers[3])
                                : Container(
                                    color: colorScheme.surfaceContainerHighest,
                                    child: Icon(
                                      iconForListKind(list.kind),
                                      size: spacing.md,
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
    );
  }
}
