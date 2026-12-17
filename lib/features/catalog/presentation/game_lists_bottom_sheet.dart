import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/auth_session.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/lists/lists_ports.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../domain/game.dart';

IconData iconForMembershipKind(String kind) {
  return switch (kind) {
    'backlog' => Icons.inbox_outlined,
    'playing' => Icons.sports_esports_outlined,
    'finished' => Icons.check_circle_outline,
    'favorites' => Icons.favorite_outline,
    _ => Icons.collections_bookmark_outlined,
  };
}

/// Abre la hoja de selección de listas para [game], pidiendo iniciar sesión
/// primero si el usuario navega como invitado (RF-20 / CU-03).
Future<void> showGameListsBottomSheet(
  BuildContext context,
  WidgetRef ref,
  Game game,
) async {
  final session = ref.read(authSessionProvider);
  final l10n = context.l10n;
  if (session == null) {
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.gameDetailListsSignInTitle),
          content: Text(l10n.gameDetailListsSignInSubtitle),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              key: const ValueKey<String>('game-detail-sign-in-button'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                context.push(AppRoutes.login);
              },
              child: Text(l10n.authLoginTitle),
            ),
          ],
        );
      },
    );
    return;
  }

  final messenger = ScaffoldMessenger.maybeOf(context);
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (BuildContext sheetContext) {
      return GameListsBottomSheet(game: game, messenger: messenger);
    },
  );
}

class GameListsBottomSheet extends ConsumerStatefulWidget {
  const GameListsBottomSheet({
    super.key,
    required this.game,
    this.messenger,
  });

  final Game game;
  final ScaffoldMessengerState? messenger;

  @override
  ConsumerState<GameListsBottomSheet> createState() =>
      _GameListsBottomSheetState();
}

class _GameListsBottomSheetState extends ConsumerState<GameListsBottomSheet> {
  bool _busy = false;

  GameListEntrySnapshot get _snapshot => GameListEntrySnapshot(
    igdbId: widget.game.igdbId,
    title: widget.game.title,
    coverUrl: widget.game.coverUrl,
    developer: widget.game.developer,
    releaseDate: widget.game.releaseDate,
  );

  void _showSnackBar(String message) {
    if (!mounted) {
      return;
    }
    final messenger = widget.messenger ?? ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _toggleExclusive(GameListMembership membership) async {
    if (_busy) {
      return;
    }
    final port = ref.read(gameListsActionPortProvider);
    if (port == null) {
      return;
    }
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      if (membership.containsGame) {
        await port.setGameInList(
          igdbId: widget.game.igdbId,
          listId: membership.listId,
          include: false,
          gameSnapshot: _snapshot,
        );
        _showSnackBar(l10n.listsEntryRemovedMessage(membership.listName));
      } else {
        final outcome = await port.setExclusiveList(
          igdbId: widget.game.igdbId,
          targetListId: membership.listId,
          gameSnapshot: _snapshot,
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
      }
    } catch (error) {
      _showSnackBar(localizedFailureMessage(error, l10n));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _toggleNonExclusive(
    GameListMembership membership,
    bool include,
  ) async {
    if (_busy) {
      return;
    }
    final port = ref.read(gameListsActionPortProvider);
    if (port == null) {
      return;
    }
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      await port.setGameInList(
        igdbId: widget.game.igdbId,
        listId: membership.listId,
        include: include,
        gameSnapshot: _snapshot,
      );
      _showSnackBar(
        include
            ? l10n.listsEntryAddedMessage(membership.listName)
            : l10n.listsEntryRemovedMessage(membership.listName),
      );
    } catch (error) {
      _showSnackBar(localizedFailureMessage(error, l10n));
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
    final membershipsAsync = ref.watch(
      gameMembershipsProvider(widget.game.igdbId),
    );

    return SingleChildScrollView(
      key: const ValueKey<String>('game-detail-lists-sheet'),
      padding: EdgeInsets.fromLTRB(spacing.md, 0, spacing.md, spacing.lg),
      child: membershipsAsync.when(
        loading: () => Padding(
          padding: EdgeInsets.symmetric(vertical: spacing.xl),
          child: const Center(child: CircularProgressIndicator()),
        ),
        error: (Object error, StackTrace _) => Padding(
          padding: EdgeInsets.symmetric(vertical: spacing.md),
          child: Text(
            localizedFailureMessage(error, l10n),
            style: context.textTheme.bodyMedium?.copyWith(
              color: colorScheme.error,
            ),
          ),
        ),
        data: (List<GameListMembership> memberships) {
          final exclusive = memberships
              .where((GameListMembership m) => m.isExclusive)
              .toList(growable: false);
          final others = memberships
              .where((GameListMembership m) => !m.isExclusive)
              .toList(growable: false);

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                l10n.gameDetailListsSheetTitle,
                style: context.textTheme.titleMedium,
              ),
              SizedBox(height: spacing.sm),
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
              for (final item in exclusive)
                ListTile(
                  key: ValueKey<String>('detail-list-exclusive-${item.listId}'),
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(iconForMembershipKind(item.kind)),
                  title: Text(item.listName),
                  trailing: Icon(
                    item.containsGame
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: item.containsGame
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                  enabled: !_busy,
                  onTap: () => _toggleExclusive(item),
                ),
              if (others.isNotEmpty) ...<Widget>[
                const Divider(),
                SizedBox(height: spacing.xs),
                Text(
                  l10n.gameDetailListsOtherSection,
                  style: context.textTheme.labelLarge?.copyWith(
                    color: colorScheme.primary,
                  ),
                ),
                for (final item in others)
                  CheckboxListTile(
                    key: ValueKey<String>('detail-list-other-${item.listId}'),
                    contentPadding: EdgeInsets.zero,
                    secondary: Icon(iconForMembershipKind(item.kind)),
                    title: Text(item.listName),
                    value: item.containsGame,
                    onChanged: _busy
                        ? null
                        : (bool? checked) =>
                              _toggleNonExclusive(item, checked == true),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}
