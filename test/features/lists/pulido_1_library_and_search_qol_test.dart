import 'package:backlog_project/app.dart';
import 'package:backlog_project/core/auth/auth_session.dart';
import 'package:backlog_project/core/config/shared_preferences_provider.dart';
import 'package:backlog_project/core/config/supabase_provider.dart';
import 'package:backlog_project/core/lists/lists_ports.dart';
import 'package:backlog_project/features/catalog/domain/catalog_repository.dart';
import 'package:backlog_project/features/catalog/domain/catalog_search_result.dart';
import 'package:backlog_project/features/catalog/domain/content_filters.dart';
import 'package:backlog_project/features/catalog/domain/game.dart';
import 'package:backlog_project/features/catalog/domain/platform_filter.dart';
import 'package:backlog_project/features/catalog/presentation/catalog_providers.dart';
import 'package:backlog_project/features/lists/data/hive_lists_cache_repository.dart';
import 'package:backlog_project/features/lists/domain/game_list.dart';
import 'package:backlog_project/features/lists/domain/list_kind.dart';
import 'package:backlog_project/features/lists/domain/lists_repository.dart';
import 'package:backlog_project/features/lists/presentation/list_detail_preferences.dart';
import 'package:backlog_project/features/lists/presentation/lists_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _InMemoryListsRepository implements ListsRepository {
  _InMemoryListsRepository(List<UserGameList> initial)
    : _lists = List<UserGameList>.from(initial);

  final List<UserGameList> _lists;

  @override
  Future<List<UserGameList>> getMyLists({required String userId}) async {
    return List<UserGameList>.from(_lists);
  }

  @override
  Future<List<UserGameList>> getPublicListsForUser({
    required String userId,
  }) async {
    return _lists.where((UserGameList l) => l.isPublic).toList();
  }

  @override
  Future<UserGameList> createCustomList({
    required String userId,
    required String name,
    required bool isPublic,
    required int position,
  }) async {
    final created = UserGameList(
      id: 'custom-${_lists.length + 1}',
      ownerId: userId,
      name: name,
      kind: GameListKind.custom,
      isPublic: isPublic,
      position: position,
    );
    _lists.add(created);
    return created;
  }

  @override
  Future<UserGameList> renameList({
    required String listId,
    required String name,
  }) async {
    final idx = _lists.indexWhere((UserGameList l) => l.id == listId);
    _lists[idx] = _lists[idx].copyWith(name: name);
    return _lists[idx];
  }

  @override
  Future<UserGameList> updateListVisibility({
    required String listId,
    required bool isPublic,
  }) async {
    final idx = _lists.indexWhere((UserGameList l) => l.id == listId);
    _lists[idx] = _lists[idx].copyWith(isPublic: isPublic);
    return _lists[idx];
  }

  @override
  Future<void> deleteCustomList({required String listId}) async {
    _lists.removeWhere((UserGameList l) => l.id == listId);
  }

  @override
  Future<void> reorderLists({required List<String> orderedListIds}) async {}

  @override
  Future<ExclusiveMoveResult> setGameExclusiveList({
    required int gameId,
    required String targetListId,
  }) async {
    String? previousId;
    ListGameEntry? existing;
    for (var i = 0; i < _lists.length; i++) {
      final list = _lists[i];
      if (!list.isExclusive) {
        continue;
      }
      final found = list.entries.where((ListGameEntry e) => e.gameId == gameId);
      if (found.isNotEmpty) {
        existing = found.first;
        if (list.id != targetListId) {
          previousId = list.id;
          _lists[i] = list.copyWith(
            entries: list.entries
                .where((ListGameEntry e) => e.gameId != gameId)
                .toList(),
          );
        }
      }
    }

    final targetIndex = _lists.indexWhere(
      (UserGameList l) => l.id == targetListId,
    );
    if (!_lists[targetIndex].containsGame(gameId)) {
      final entry =
          existing ??
          ListGameEntry(
            listId: targetListId,
            gameId: gameId,
            title: '#$gameId',
            addedAt: DateTime.utc(2026, 12, 17),
          );
      _lists[targetIndex] = _lists[targetIndex].copyWith(
        entries: <ListGameEntry>[
          ListGameEntry(
            listId: targetListId,
            gameId: entry.gameId,
            title: entry.title,
            coverUrl: entry.coverUrl,
            developer: entry.developer,
            releaseDate: entry.releaseDate,
            addedAt: DateTime.utc(2026, 12, 17),
          ),
          ..._lists[targetIndex].entries,
        ],
      );
    }

    return ExclusiveMoveResult(
      previousListId: previousId,
      previousKind: previousId == null
          ? null
          : _lists
                .firstWhere((UserGameList l) => l.id == previousId)
                .kind,
      targetListId: targetListId,
      targetKind: _lists[targetIndex].kind,
    );
  }

  @override
  Future<void> addGameToList({
    required String listId,
    required int gameId,
  }) async {
    final idx = _lists.indexWhere((UserGameList l) => l.id == listId);
    if (!_lists[idx].containsGame(gameId)) {
      _lists[idx] = _lists[idx].copyWith(
        entries: <ListGameEntry>[
          ListGameEntry(
            listId: listId,
            gameId: gameId,
            title: '#$gameId',
            addedAt: DateTime.utc(2026, 12, 17),
          ),
          ..._lists[idx].entries,
        ],
      );
    }
  }

  @override
  Future<void> removeGameFromList({
    required String listId,
    required int gameId,
  }) async {
    final idx = _lists.indexWhere((UserGameList l) => l.id == listId);
    _lists[idx] = _lists[idx].copyWith(
      entries: _lists[idx].entries
          .where((ListGameEntry e) => e.gameId != gameId)
          .toList(),
    );
  }
}

class _FakeCatalogRepository implements CatalogRepository {
  _FakeCatalogRepository(this.games);

  final List<Game> games;

  @override
  Future<CatalogSearchResult> searchGames({
    String query = '',
    Set<CatalogPlatformFilter> platforms = const <CatalogPlatformFilter>{},
    CatalogContentFilters contentFilters = CatalogContentFilters.defaults,
    int limit = 20,
    int offset = 0,
  }) async {
    final normalized = query.trim().toLowerCase();
    final matched = games
        .where(
          (Game g) =>
              normalized.isEmpty || g.title.toLowerCase().contains(normalized),
        )
        .toList();
    return CatalogSearchResult(
      games: matched,
      isStaleCache: false,
      hasMore: false,
    );
  }

  @override
  Future<Game> getGameById(int igdbId, {bool forceRefresh = false}) async {
    return games.firstWhere((Game g) => g.igdbId == igdbId);
  }
}

List<UserGameList> _seedLists() {
  const userId = 'user-1';
  return <UserGameList>[
    UserGameList(
      id: 'list-backlog',
      ownerId: userId,
      name: 'Backlog',
      kind: GameListKind.backlog,
      isPublic: false,
      position: 0,
      entries: <ListGameEntry>[
        ListGameEntry(
          listId: 'list-backlog',
          gameId: 101,
          title: 'Zelda: Tears of the Kingdom',
          developer: 'Nintendo',
          releaseDate: DateTime.utc(2023, 5, 12),
          addedAt: DateTime.utc(2026, 12, 10),
        ),
        ListGameEntry(
          listId: 'list-backlog',
          gameId: 102,
          title: 'Alan Wake 2',
          developer: 'Remedy',
          releaseDate: DateTime.utc(2023, 10, 27),
          addedAt: DateTime.utc(2026, 12, 12),
        ),
      ],
    ),
    UserGameList(
      id: 'list-playing',
      ownerId: userId,
      name: 'Jugando',
      kind: GameListKind.playing,
      isPublic: true,
      position: 1,
      entries: <ListGameEntry>[
        ListGameEntry(
          listId: 'list-playing',
          gameId: 201,
          title: 'Elden Ring',
          developer: 'FromSoftware',
          releaseDate: DateTime.utc(2022, 2, 25),
          addedAt: DateTime.utc(2026, 12, 15),
        ),
      ],
    ),
    const UserGameList(
      id: 'list-finished',
      ownerId: userId,
      name: 'Terminados',
      kind: GameListKind.finished,
      isPublic: true,
      position: 2,
    ),
    UserGameList(
      id: 'list-favorites',
      ownerId: userId,
      name: 'Favoritos',
      kind: GameListKind.favorites,
      isPublic: true,
      position: 3,
      entries: <ListGameEntry>[
        ListGameEntry(
          listId: 'list-favorites',
          gameId: 201,
          title: 'Elden Ring',
          developer: 'FromSoftware',
          releaseDate: DateTime.utc(2022, 2, 25),
          addedAt: DateTime.utc(2026, 12, 15),
        ),
      ],
    ),
  ];
}

void main() {
  test('filterAndSortListEntries filters and sorts entries accurately', () {
    final entries = <ListGameEntry>[
      ListGameEntry(
        listId: 'l1',
        gameId: 1,
        title: 'Zelda',
        developer: 'Nintendo',
        releaseDate: DateTime.utc(2023, 5, 12),
        addedAt: DateTime.utc(2026, 1, 1),
      ),
      ListGameEntry(
        listId: 'l1',
        gameId: 2,
        title: 'Alan Wake',
        developer: 'Remedy',
        releaseDate: DateTime.utc(2024, 1, 1),
        addedAt: DateTime.utc(2026, 2, 1),
      ),
      ListGameEntry(
        listId: 'l1',
        gameId: 3,
        title: 'Hollow Knight',
        developer: 'Team Cherry',
        releaseDate: DateTime.utc(2017, 2, 24),
        addedAt: DateTime.utc(2026, 3, 1),
      ),
    ];

    expect(
      filterAndSortListEntries(
        entries,
        query: '',
        sortOption: ListDetailSortOption.addedNewest,
      ).map((e) => e.gameId),
      <int>[3, 2, 1],
    );

    expect(
      filterAndSortListEntries(
        entries,
        query: '',
        sortOption: ListDetailSortOption.titleAsc,
      ).map((e) => e.gameId),
      <int>[2, 3, 1],
    );

    expect(
      filterAndSortListEntries(
        entries,
        query: '',
        sortOption: ListDetailSortOption.titleDesc,
      ).map((e) => e.gameId),
      <int>[1, 3, 2],
    );

    expect(
      filterAndSortListEntries(
        entries,
        query: '',
        sortOption: ListDetailSortOption.releaseDateNewest,
      ).map((e) => e.gameId),
      <int>[2, 1, 3],
    );

    expect(
      filterAndSortListEntries(
        entries,
        query: 'remedy',
        sortOption: ListDetailSortOption.titleAsc,
      ).map((e) => e.gameId),
      <int>[2],
    );
  });

  testWidgets(
    'Library shows summary bar and ListDetail supports filter, grid toggle, quick advance and Undo',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final listsRepo = _InMemoryListsRepository(_seedLists());
      const user = AuthSessionUser(id: 'user-1', email: 'player@example.com');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            supabaseStatusProvider.overrideWithValue(
              const SupabaseStatus.configured(),
            ),
            authSessionProvider.overrideWithValue(user),
            listsRepositoryProvider.overrideWithValue(listsRepo),
            localListsCacheRepositoryProvider.overrideWithValue(
              InMemoryListsCacheRepository(),
            ),
            gameListsActionPortProvider.overrideWith((Ref ref) {
              return ListsActionPortAdapter(ref.read(myListsProvider.notifier));
            }),
            gameMembershipsProvider.overrideWith((Ref ref, int igdbId) {
              return ref
                  .watch(myListsProvider)
                  .whenData((s) => mapMembershipsForGame(s.lists, igdbId));
            }),
          ],
          child: const BacklogApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Summary bar counts 3 unique games (101, 102, 201), Playing: 1, Finished: 0.
      expect(
        find.byKey(const ValueKey<String>('library-summary-bar')),
        findsOneWidget,
      );
      expect(find.text('3 juegos'), findsOneWidget);
      expect(find.text('Jugando: 1'), findsOneWidget);
      expect(find.text('Terminados: 0'), findsOneWidget);

      // Open Backlog detail.
      await tester.tap(
        find.byKey(const ValueKey<String>('library-list-card-list-backlog')),
      );
      await tester.pumpAndSettle();

      // Filter inside Backlog.
      await tester.enterText(
        find.byKey(const ValueKey<String>('list-detail-search-field')),
        'Alan',
      );
      await tester.pumpAndSettle();
      expect(find.text('Alan Wake 2'), findsOneWidget);
      expect(find.text('Zelda: Tears of the Kingdom'), findsNothing);

      // Clear filter.
      await tester.tap(
        find.byKey(const ValueKey<String>('list-detail-clear-search-button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Zelda: Tears of the Kingdom'), findsOneWidget);

      // Toggle to Grid view and verify persistence in SharedPreferences.
      await tester.tap(
        find.byKey(const ValueKey<String>('list-detail-view-mode-button')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('list-detail-grid')),
        findsOneWidget,
      );
      expect(prefs.getString('lists.detail_view_mode'), 'grid');

      // Switch back to List view.
      await tester.tap(
        find.byKey(const ValueKey<String>('list-detail-view-mode-button')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('list-detail-entries')),
        findsOneWidget,
      );

      // Quick advance Alan Wake 2 from Backlog -> Jugando.
      await tester.tap(
        find.byKey(const ValueKey<String>('quick-move-entry-102')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Alan Wake 2'), findsNothing);

      // Remove Zelda from Backlog and tap Undo in SnackBar.
      await tester.tap(
        find.byKey(const ValueKey<String>('list-entry-menu-101')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quitar de esta lista'));
      await tester.pumpAndSettle();
      expect(find.text('Zelda: Tears of the Kingdom'), findsNothing);
      expect(find.text('Deshacer'), findsOneWidget);

      await tester.tap(find.text('Deshacer'));
      await tester.pumpAndSettle();
      expect(find.text('Zelda: Tears of the Kingdom'), findsOneWidget);
    },
  );

  testWidgets(
    'Search displays library badges, supports quick-add sheet and scroll-to-top button',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final listsRepo = _InMemoryListsRepository(_seedLists());
      const user = AuthSessionUser(id: 'user-1', email: 'player@example.com');

      final catalogGames = <Game>[
        const Game(
          igdbId: 201,
          title: 'Elden Ring',
          developer: 'FromSoftware',
          platforms: <GamePlatform>[
            GamePlatform(id: 6, name: 'PC', abbreviation: 'PC'),
          ],
        ),
        for (var i = 1; i <= 12; i++)
          Game(
            igdbId: 500 + i,
            title: 'Elden Chronicle $i',
            developer: 'Studio $i',
            platforms: const <GamePlatform>[
              GamePlatform(id: 6, name: 'PC', abbreviation: 'PC'),
            ],
          ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            supabaseStatusProvider.overrideWithValue(
              const SupabaseStatus.configured(),
            ),
            authSessionProvider.overrideWithValue(user),
            listsRepositoryProvider.overrideWithValue(listsRepo),
            localListsCacheRepositoryProvider.overrideWithValue(
              InMemoryListsCacheRepository(),
            ),
            catalogRepositoryProvider.overrideWithValue(
              _FakeCatalogRepository(catalogGames),
            ),
            gameListsActionPortProvider.overrideWith((Ref ref) {
              return ListsActionPortAdapter(ref.read(myListsProvider.notifier));
            }),
            gameMembershipsProvider.overrideWith((Ref ref, int igdbId) {
              return ref
                  .watch(myListsProvider)
                  .whenData((s) => mapMembershipsForGame(s.lists, igdbId));
            }),
          ],
          child: const BacklogApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Search tab.
      await tester.tap(find.text('Buscar'));
      await tester.pumpAndSettle();

      // Perform search.
      await tester.enterText(
        find.byKey(const ValueKey<String>('catalog-search-field')),
        'Elden',
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      // Elden Ring (201) shows Jugando + Favoritos badge.
      final badgeFinder = find.byKey(
        const ValueKey<String>('game-card-library-badge-201'),
      );
      expect(badgeFinder, findsOneWidget);
      expect(
        find.descendant(of: badgeFinder, matching: find.text('Jugando')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: badgeFinder, matching: find.text('Favoritos')),
        findsOneWidget,
      );

      // Quick-add Elden Chronicle 1 (501) directly from search card.
      expect(
        find.byKey(const ValueKey<String>('game-card-library-badge-501')),
        findsNothing,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('search-quick-add-501')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('game-detail-lists-sheet')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(
          const ValueKey<String>('detail-list-exclusive-list-backlog'),
        ),
      );
      await tester.pumpAndSettle();

      // Close sheet and verify badge now appears on card 501.
      Navigator.of(
        tester.element(
          find.byKey(const ValueKey<String>('game-detail-lists-sheet')),
        ),
      ).pop();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('game-card-library-badge-501')),
        findsOneWidget,
      );

      // Scroll down to trigger the scroll-to-top FAB, then tap it.
      await tester.drag(
        find.byKey(const ValueKey<String>('catalog-results-list')),
        const Offset(0, -800),
      );
      await tester.pumpAndSettle();
      final scrollTopFinder = find.byKey(
        const ValueKey<String>('search-scroll-to-top-button'),
      );
      expect(scrollTopFinder, findsOneWidget);
      await tester.tap(scrollTopFinder);
      await tester.pumpAndSettle();
      expect(scrollTopFinder, findsNothing);
    },
  );
}
