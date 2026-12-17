import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_session.dart';
import '../../../core/config/hive_provider.dart';
import '../../../core/config/supabase_provider.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/lists/lists_ports.dart';
import '../../../core/network/connectivity_status.dart';
import '../data/hive_lists_cache_repository.dart';
import '../data/supabase_lists_repository.dart';
import '../domain/game_list.dart';
import '../domain/lists_repository.dart';
import '../domain/local_lists_cache_repository.dart';

final listsRepositoryProvider = Provider<ListsRepository?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) {
    return null;
  }
  return SupabaseListsRepository(client);
});

final localListsCacheRepositoryProvider = Provider<LocalListsCacheRepository>((
  ref,
) {
  final box = ref.watch(listsCacheBoxProvider);
  if (box != null) {
    return HiveListsCacheRepository(box);
  }
  return InMemoryListsCacheRepository();
});

class MyListsController extends AsyncNotifier<LibrarySnapshot> {
  @override
  Future<LibrarySnapshot> build() async {
    ref.listen<AuthSessionUser?>(authSessionProvider, (
      AuthSessionUser? previous,
      AuthSessionUser? next,
    ) {
      if (previous != null && next == null) {
        ref.read(localListsCacheRepositoryProvider).clearCacheForUser(previous.id);
      }
    });

    final session = ref.watch(authSessionProvider);
    if (session == null) {
      return const LibrarySnapshot(lists: <UserGameList>[]);
    }

    final repository = ref.watch(listsRepositoryProvider);
    final cache = ref.watch(localListsCacheRepositoryProvider);

    if (repository == null) {
      final cached = await cache.loadCachedLists(session.id);
      if (cached != null) {
        return cached;
      }
      throw const AuthFailure(code: AuthFailureCode.notConfigured);
    }

    try {
      final remoteLists = await repository.getMyLists(userId: session.id);
      ref.read(connectivityStatusProvider.notifier).markOnline();
      final sorted = _sortLists(remoteLists);
      await cache.saveCachedLists(session.id, sorted);
      return LibrarySnapshot(
        lists: sorted,
        isFromOfflineCache: false,
        cachedAt: DateTime.now().toUtc(),
      );
    } on NetworkFailure {
      ref.read(connectivityStatusProvider.notifier).markOffline();
      final cached = await cache.loadCachedLists(session.id);
      if (cached != null) {
        return cached;
      }
      rethrow;
    }
  }

  Future<void> refresh() async {
    final session = ref.read(authSessionProvider);
    if (session == null) {
      state = const AsyncData<LibrarySnapshot>(
        LibrarySnapshot(lists: <UserGameList>[]),
      );
      return;
    }

    final repository = ref.read(listsRepositoryProvider);
    final cache = ref.read(localListsCacheRepositoryProvider);

    if (repository == null) {
      return;
    }

    try {
      final remoteLists = await repository.getMyLists(userId: session.id);
      ref.read(connectivityStatusProvider.notifier).markOnline();
      final sorted = _sortLists(remoteLists);
      await cache.saveCachedLists(session.id, sorted);
      state = AsyncData<LibrarySnapshot>(
        LibrarySnapshot(
          lists: sorted,
          isFromOfflineCache: false,
          cachedAt: DateTime.now().toUtc(),
        ),
      );
    } on NetworkFailure {
      ref.read(connectivityStatusProvider.notifier).markOffline();
      final cached = await cache.loadCachedLists(session.id);
      if (cached != null) {
        state = AsyncData<LibrarySnapshot>(cached);
        return;
      }
      state = AsyncError<LibrarySnapshot>(
        const NetworkFailure(message: 'offline'),
        StackTrace.current,
      );
    } catch (error, stackTrace) {
      state = AsyncError<LibrarySnapshot>(error, stackTrace);
    }
  }

  Future<UserGameList> createCustomList({
    required String name,
    required bool isPublic,
  }) async {
    final (:session, :repository, :cache) = _requireOnlineWriteContext();
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.length > 60) {
      throw const ValidationFailure(message: '');
    }

    final currentLists = state.asData?.value.lists ?? const <UserGameList>[];
    final nextPosition = currentLists.isEmpty
        ? 0
        : currentLists
                  .map((UserGameList l) => l.position)
                  .reduce((int a, int b) => a > b ? a : b) +
              1;

    try {
      final created = await repository.createCustomList(
        userId: session.id,
        name: trimmed,
        isPublic: isPublic,
        position: nextPosition,
      );

      final updated = _sortLists(<UserGameList>[...currentLists, created]);
      await _commitLocal(session.id, cache, updated);
      return created;
    } on NetworkFailure {
      throw const ListsFailure(code: ListsFailureCode.offlineWriteRejected);
    }
  }

  Future<void> renameList({
    required String listId,
    required String name,
  }) async {
    final (:session, :repository, :cache) = _requireOnlineWriteContext();
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.length > 60) {
      throw const ValidationFailure(message: '');
    }

    try {
      final renamed = await repository.renameList(
        listId: listId,
        name: trimmed,
      );
      final currentLists = state.asData?.value.lists ?? const <UserGameList>[];
      final updated = currentLists
          .map(
            (UserGameList list) => list.id == listId
                ? list.copyWith(name: renamed.name, updatedAt: renamed.updatedAt)
                : list,
          )
          .toList(growable: false);
      await _commitLocal(session.id, cache, updated);
    } on NetworkFailure {
      throw const ListsFailure(code: ListsFailureCode.offlineWriteRejected);
    }
  }

  Future<void> updateListVisibility({
    required String listId,
    required bool isPublic,
  }) async {
    final (:session, :repository, :cache) = _requireOnlineWriteContext();
    try {
      final updatedRow = await repository.updateListVisibility(
        listId: listId,
        isPublic: isPublic,
      );
      final currentLists = state.asData?.value.lists ?? const <UserGameList>[];
      final updated = currentLists
          .map(
            (UserGameList list) => list.id == listId
                ? list.copyWith(
                    isPublic: updatedRow.isPublic,
                    updatedAt: updatedRow.updatedAt,
                  )
                : list,
          )
          .toList(growable: false);
      await _commitLocal(session.id, cache, updated);
    } on NetworkFailure {
      throw const ListsFailure(code: ListsFailureCode.offlineWriteRejected);
    }
  }

  Future<void> deleteCustomList({required String listId}) async {
    final (:session, :repository, :cache) = _requireOnlineWriteContext();
    try {
      await repository.deleteCustomList(listId: listId);
      final currentLists = state.asData?.value.lists ?? const <UserGameList>[];
      final updated = currentLists
          .where((UserGameList list) => list.id != listId)
          .toList(growable: false);
      await _commitLocal(session.id, cache, updated);
    } on NetworkFailure {
      throw const ListsFailure(code: ListsFailureCode.offlineWriteRejected);
    }
  }

  Future<void> reorderLists(List<String> orderedIds) async {
    final (:session, :repository, :cache) = _requireOnlineWriteContext();
    try {
      await repository.reorderLists(orderedListIds: orderedIds);
      final currentLists = state.asData?.value.lists ?? const <UserGameList>[];
      final byId = <String, UserGameList>{
        for (final list in currentLists) list.id: list,
      };
      final reordered = <UserGameList>[];
      for (var i = 0; i < orderedIds.length; i++) {
        final list = byId.remove(orderedIds[i]);
        if (list != null) {
          reordered.add(list.copyWith(position: i));
        }
      }
      for (final remaining in byId.values) {
        reordered.add(remaining.copyWith(position: reordered.length));
      }
      await _commitLocal(session.id, cache, reordered);
    } on NetworkFailure {
      throw const ListsFailure(code: ListsFailureCode.offlineWriteRejected);
    }
  }

  Future<GameListMoveOutcome> setGameExclusiveList({
    required int igdbId,
    required String targetListId,
    GameListEntrySnapshot? gameSnapshot,
  }) async {
    final (:session, :repository, :cache) = _requireOnlineWriteContext();
    final currentLists = await _ensureListsLoaded();
    final targetList = _findListById(currentLists, targetListId);
    if (targetList == null || !targetList.isExclusive) {
      throw const ListsFailure(code: ListsFailureCode.notFound);
    }

    try {
      final result = await repository.setGameExclusiveList(
        gameId: igdbId,
        targetListId: targetListId,
      );

      final previousList = result.previousListId != null
          ? _findListById(currentLists, result.previousListId!)
          : null;

      final existingEntry = _findExistingEntry(currentLists, igdbId);
      final newEntry = ListGameEntry(
        listId: targetListId,
        gameId: igdbId,
        title:
            gameSnapshot?.title ??
            existingEntry?.title ??
            '#$igdbId',
        coverUrl: gameSnapshot?.coverUrl ?? existingEntry?.coverUrl,
        developer: gameSnapshot?.developer ?? existingEntry?.developer,
        releaseDate: gameSnapshot?.releaseDate ?? existingEntry?.releaseDate,
        addedAt: DateTime.now().toUtc(),
      );

      final updated = currentLists.map((UserGameList list) {
        if (!list.isExclusive) {
          return list;
        }
        if (list.id == targetListId) {
          if (list.containsGame(igdbId)) {
            return list;
          }
          return list.copyWith(entries: <ListGameEntry>[newEntry, ...list.entries]);
        }
        if (list.containsGame(igdbId)) {
          return list.copyWith(
            entries: list.entries
                .where((ListGameEntry e) => e.gameId != igdbId)
                .toList(growable: false),
          );
        }
        return list;
      }).toList(growable: false);

      await _commitLocal(session.id, cache, updated);

      return GameListMoveOutcome(
        previousListName: previousList?.name,
        targetListName: targetList.name,
      );
    } on NetworkFailure {
      throw const ListsFailure(code: ListsFailureCode.offlineWriteRejected);
    }
  }

  Future<void> setGameInList({
    required int igdbId,
    required String listId,
    required bool include,
    GameListEntrySnapshot? gameSnapshot,
  }) async {
    final (:session, :repository, :cache) = _requireOnlineWriteContext();
    final currentLists = await _ensureListsLoaded();
    final targetList = _findListById(currentLists, listId);
    if (targetList == null) {
      throw const ListsFailure(code: ListsFailureCode.notFound);
    }

    if (include && targetList.isExclusive) {
      await setGameExclusiveList(
        igdbId: igdbId,
        targetListId: listId,
        gameSnapshot: gameSnapshot,
      );
      return;
    }

    try {
      if (include) {
        await repository.addGameToList(listId: listId, gameId: igdbId);
      } else {
        await repository.removeGameFromList(listId: listId, gameId: igdbId);
      }

      final existingEntry = _findExistingEntry(currentLists, igdbId);
      final updated = currentLists.map((UserGameList list) {
        if (list.id != listId) {
          return list;
        }
        if (include) {
          if (list.containsGame(igdbId)) {
            return list;
          }
          final entry = ListGameEntry(
            listId: listId,
            gameId: igdbId,
            title:
                gameSnapshot?.title ??
                existingEntry?.title ??
                '#$igdbId',
            coverUrl: gameSnapshot?.coverUrl ?? existingEntry?.coverUrl,
            developer: gameSnapshot?.developer ?? existingEntry?.developer,
            releaseDate: gameSnapshot?.releaseDate ?? existingEntry?.releaseDate,
            addedAt: DateTime.now().toUtc(),
          );
          return list.copyWith(entries: <ListGameEntry>[entry, ...list.entries]);
        }
        return list.copyWith(
          entries: list.entries
              .where((ListGameEntry e) => e.gameId != igdbId)
              .toList(growable: false),
        );
      }).toList(growable: false);

      await _commitLocal(session.id, cache, updated);
    } on NetworkFailure {
      throw const ListsFailure(code: ListsFailureCode.offlineWriteRejected);
    }
  }

  ({
    AuthSessionUser session,
    ListsRepository repository,
    LocalListsCacheRepository cache,
  })
  _requireOnlineWriteContext() {
    final session = ref.read(authSessionProvider);
    if (session == null) {
      throw const AuthFailure(code: AuthFailureCode.unauthenticated);
    }
    final repository = ref.read(listsRepositoryProvider);
    if (repository == null) {
      throw const AuthFailure(code: AuthFailureCode.notConfigured);
    }
    final cache = ref.read(localListsCacheRepositoryProvider);
    return (session: session, repository: repository, cache: cache);
  }

  Future<List<UserGameList>> _ensureListsLoaded() async {
    final existing = state.asData?.value.lists;
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final snapshot = await future;
    return snapshot.lists;
  }

  Future<void> _commitLocal(
    String userId,
    LocalListsCacheRepository cache,
    List<UserGameList> lists,
  ) async {
    final sorted = _sortLists(lists);
    await cache.saveCachedLists(userId, sorted);
    state = AsyncData<LibrarySnapshot>(
      LibrarySnapshot(
        lists: sorted,
        isFromOfflineCache: false,
        cachedAt: DateTime.now().toUtc(),
      ),
    );
  }

  static List<UserGameList> _sortLists(List<UserGameList> lists) {
    final copy = List<UserGameList>.from(lists);
    copy.sort((UserGameList a, UserGameList b) {
      final posCmp = a.position.compareTo(b.position);
      if (posCmp != 0) {
        return posCmp;
      }
      final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return aDate.compareTo(bDate);
    });
    return List<UserGameList>.unmodifiable(copy);
  }

  static UserGameList? _findListById(List<UserGameList> lists, String listId) {
    for (final list in lists) {
      if (list.id == listId) {
        return list;
      }
    }
    return null;
  }

  static ListGameEntry? _findExistingEntry(
    List<UserGameList> lists,
    int igdbId,
  ) {
    for (final list in lists) {
      for (final entry in list.entries) {
        if (entry.gameId == igdbId) {
          return entry;
        }
      }
    }
    return null;
  }
}

final myListsProvider =
    AsyncNotifierProvider<MyListsController, LibrarySnapshot>(
      MyListsController.new,
    );

/// Adaptador que expone acciones de `lists` a través del contrato `GameListsActionPort`
/// en `core/lists/lists_ports.dart` (RNF-01).
class ListsActionPortAdapter implements GameListsActionPort {
  const ListsActionPortAdapter(this._controller);

  final MyListsController _controller;

  @override
  Future<GameListMoveOutcome> setExclusiveList({
    required int igdbId,
    required String targetListId,
    GameListEntrySnapshot? gameSnapshot,
  }) {
    return _controller.setGameExclusiveList(
      igdbId: igdbId,
      targetListId: targetListId,
      gameSnapshot: gameSnapshot,
    );
  }

  @override
  Future<void> setGameInList({
    required int igdbId,
    required String listId,
    required bool include,
    GameListEntrySnapshot? gameSnapshot,
  }) {
    return _controller.setGameInList(
      igdbId: igdbId,
      listId: listId,
      include: include,
      gameSnapshot: gameSnapshot,
    );
  }
}

List<GameListMembership> mapMembershipsForGame(
  List<UserGameList> lists,
  int igdbId,
) {
  return lists
      .map(
        (UserGameList list) => GameListMembership(
          listId: list.id,
          listName: list.name,
          kind: list.kind.apiKey,
          isExclusive: list.isExclusive,
          containsGame: list.containsGame(igdbId),
        ),
      )
      .toList(growable: false);
}

List<GameListSummary> mapPublicListSummaries(List<UserGameList> lists) {
  return lists
      .where((UserGameList list) => list.isPublic)
      .map(
        (UserGameList list) => GameListSummary(
          id: list.id,
          name: list.name,
          kind: list.kind.apiKey,
          isPublic: list.isPublic,
          position: list.position,
          gameCount: list.entries.length,
          previewCoverUrls: list.previewCoverUrls,
        ),
      )
      .toList(growable: false);
}
