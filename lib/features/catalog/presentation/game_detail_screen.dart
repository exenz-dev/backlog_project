import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/auth_session.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/lists/lists_ports.dart';
import '../../../core/reviews/reviews_ports.dart';
import '../../../core/router/app_routes.dart';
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

  Future<void> _handleAddToListsTap(BuildContext context, WidgetRef ref) async {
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

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (BuildContext sheetContext) {
        return _GameListsBottomSheet(game: game);
      },
    );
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
    final reviewsSectionBuilder = ref.watch(gameReviewsSectionBuilderProvider);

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
                  Hero(
                    tag: 'game-cover-${game.igdbId}',
                    child: GameCoverImage(
                      coverUrl: game.coverUrl,
                      width: spacing.xl * 3 + spacing.md,
                      height: spacing.xl * 4 + spacing.lg,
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
                  : l10n.gameDetailManageListsButton(activeMemberships.length),
            ),
          ),
          if (activeMemberships.isNotEmpty) ...<Widget>[
            SizedBox(height: spacing.sm),
            Wrap(
              spacing: spacing.xs,
              runSpacing: spacing.xs,
              children: <Widget>[
                for (final membership in activeMemberships)
                  Chip(
                    key: ValueKey<String>(
                      'game-detail-membership-chip-${membership.listId}',
                    ),
                    avatar: Icon(
                      _iconForMembershipKind(membership.kind),
                      size: spacing.iconSm,
                    ),
                    label: Text(membership.listName),
                    visualDensity: VisualDensity.compact,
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

IconData _iconForMembershipKind(String kind) {
  return switch (kind) {
    'backlog' => Icons.inbox_outlined,
    'playing' => Icons.sports_esports_outlined,
    'finished' => Icons.check_circle_outline,
    'favorites' => Icons.favorite_outline,
    _ => Icons.collections_bookmark_outlined,
  };
}

class _GameListsBottomSheet extends ConsumerStatefulWidget {
  const _GameListsBottomSheet({required this.game});

  final Game game;

  @override
  ConsumerState<_GameListsBottomSheet> createState() =>
      _GameListsBottomSheetState();
}

class _GameListsBottomSheetState extends ConsumerState<_GameListsBottomSheet> {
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
    ScaffoldMessenger.of(context)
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
                  leading: Icon(_iconForMembershipKind(item.kind)),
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
                    secondary: Icon(_iconForMembershipKind(item.kind)),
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
