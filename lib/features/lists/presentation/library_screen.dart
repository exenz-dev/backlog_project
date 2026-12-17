import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/auth_session.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_state_views.dart';
import '../domain/game_list.dart';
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
  bool _reordering = false;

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

          return Column(
            children: <Widget>[
              if (snapshot.isFromOfflineCache)
                _OfflineCacheBanner(
                  message: l10n.listsOfflineBanner,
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
                          padding: EdgeInsets.fromLTRB(
                            spacing.md,
                            spacing.md,
                            spacing.md,
                            spacing.xl * 2 + spacing.lg,
                          ),
                          itemCount: lists.length,
                          separatorBuilder: (BuildContext _, int _) =>
                              SizedBox(height: spacing.sm),
                          itemBuilder: (BuildContext context, int index) {
                            final list = lists[index];
                            return _ListCard(
                              list: list,
                              reordering: false,
                              index: index,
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
              Container(
                width: spacing.xl + spacing.sm,
                height: spacing.xl + spacing.sm,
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
              ),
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
