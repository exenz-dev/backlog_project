import 'dart:io';

import 'package:backlog_project/app.dart';
import 'package:backlog_project/core/auth/auth_session.dart';
import 'package:backlog_project/core/config/supabase_provider.dart';
import 'package:backlog_project/core/errors/app_failure.dart';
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
import 'package:backlog_project/features/lists/presentation/lists_controller.dart';
import 'package:backlog_project/features/profile/domain/avatar_file.dart';
import 'package:backlog_project/features/profile/domain/profile_repository.dart';
import 'package:backlog_project/features/profile/domain/user_profile.dart';
import 'package:backlog_project/features/profile/presentation/profile_controller.dart';
import 'package:backlog_project/features/settings/presentation/theme_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeListsRepository implements ListsRepository {
  _FakeListsRepository(List<UserGameList> initialLists)
    : _lists = List<UserGameList>.from(initialLists);

  final List<UserGameList> _lists;
  bool throwOffline = false;
  int _nextId = 1;

  List<UserGameList> get currentLists => List<UserGameList>.unmodifiable(_lists);

  void _checkOnline() {
    if (throwOffline) {
      throw const NetworkFailure(message: 'offline');
    }
  }

  @override
  Future<List<UserGameList>> getMyLists({required String userId}) async {
    _checkOnline();
    return List<UserGameList>.from(_lists);
  }

  @override
  Future<List<UserGameList>> getPublicListsForUser({
    required String userId,
  }) async {
    _checkOnline();
    return _lists.where((UserGameList l) => l.isPublic).toList();
  }

  @override
  Future<UserGameList> createCustomList({
    required String userId,
    required String name,
    required bool isPublic,
    required int position,
  }) async {
    _checkOnline();
    final lower = name.trim().toLowerCase();
    if (_lists.any((UserGameList l) => l.name.trim().toLowerCase() == lower)) {
      throw const ListsFailure(code: ListsFailureCode.duplicateName);
    }
    final created = UserGameList(
      id: 'custom-${_nextId++}',
      ownerId: userId,
      name: name.trim(),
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
    _checkOnline();
    final idx = _lists.indexWhere((UserGameList l) => l.id == listId);
    if (idx < 0) {
      throw const ListsFailure(code: ListsFailureCode.notFound);
    }
    if (_lists[idx].isFixed) {
      throw const ListsFailure(code: ListsFailureCode.fixedListProtected);
    }
    final lower = name.trim().toLowerCase();
    if (_lists.any(
      (UserGameList l) => l.id != listId && l.name.trim().toLowerCase() == lower,
    )) {
      throw const ListsFailure(code: ListsFailureCode.duplicateName);
    }
    _lists[idx] = _lists[idx].copyWith(name: name.trim());
    return _lists[idx];
  }

  @override
  Future<UserGameList> updateListVisibility({
    required String listId,
    required bool isPublic,
  }) async {
    _checkOnline();
    final idx = _lists.indexWhere((UserGameList l) => l.id == listId);
    if (idx < 0) {
      throw const ListsFailure(code: ListsFailureCode.notFound);
    }
    _lists[idx] = _lists[idx].copyWith(isPublic: isPublic);
    return _lists[idx];
  }

  @override
  Future<void> deleteCustomList({required String listId}) async {
    _checkOnline();
    final idx = _lists.indexWhere((UserGameList l) => l.id == listId);
    if (idx < 0) {
      return;
    }
    if (_lists[idx].isFixed) {
      throw const ListsFailure(code: ListsFailureCode.fixedListProtected);
    }
    _lists.removeAt(idx);
  }

  @override
  Future<void> reorderLists({required List<String> orderedListIds}) async {
    _checkOnline();
    final byId = <String, UserGameList>{for (final l in _lists) l.id: l};
    _lists.clear();
    for (var i = 0; i < orderedListIds.length; i++) {
      final list = byId.remove(orderedListIds[i]);
      if (list != null) {
        _lists.add(list.copyWith(position: i));
      }
    }
  }

  @override
  Future<ExclusiveMoveResult> setGameExclusiveList({
    required int gameId,
    required String targetListId,
  }) async {
    _checkOnline();
    String? prevId;
    GameListKind? prevKind;
    late GameListKind targetKind;

    for (var i = 0; i < _lists.length; i++) {
      final list = _lists[i];
      if (!list.isExclusive) {
        continue;
      }
      if (list.id == targetListId) {
        targetKind = list.kind;
      } else if (list.containsGame(gameId)) {
        prevId = list.id;
        prevKind = list.kind;
        _lists[i] = list.copyWith(
          entries: list.entries
              .where((ListGameEntry e) => e.gameId != gameId)
              .toList(),
        );
      }
    }

    final targetIdx = _lists.indexWhere((UserGameList l) => l.id == targetListId);
    if (targetIdx >= 0 && !_lists[targetIdx].containsGame(gameId)) {
      _lists[targetIdx] = _lists[targetIdx].copyWith(
        entries: <ListGameEntry>[
          ListGameEntry(
            listId: targetListId,
            gameId: gameId,
            title: 'Elden Ring',
            addedAt: DateTime.utc(2026, 12, 9),
          ),
          ..._lists[targetIdx].entries,
        ],
      );
    }

    return ExclusiveMoveResult(
      previousListId: prevId,
      previousKind: prevKind,
      targetListId: targetListId,
      targetKind: targetKind,
    );
  }

  @override
  Future<void> addGameToList({
    required String listId,
    required int gameId,
  }) async {
    _checkOnline();
    final idx = _lists.indexWhere((UserGameList l) => l.id == listId);
    if (idx >= 0 && !_lists[idx].containsGame(gameId)) {
      _lists[idx] = _lists[idx].copyWith(
        entries: <ListGameEntry>[
          ListGameEntry(
            listId: listId,
            gameId: gameId,
            title: 'Elden Ring',
            addedAt: DateTime.utc(2026, 12, 9),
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
    _checkOnline();
    final idx = _lists.indexWhere((UserGameList l) => l.id == listId);
    if (idx >= 0) {
      _lists[idx] = _lists[idx].copyWith(
        entries: _lists[idx].entries
            .where((ListGameEntry e) => e.gameId != gameId)
            .toList(),
      );
    }
  }
}

class _FakeCatalogRepo implements CatalogRepository {
  const _FakeCatalogRepo(this.games);

  final List<Game> games;

  @override
  Future<CatalogSearchResult> searchGames({
    required String query,
    Set<CatalogPlatformFilter> platforms = const <CatalogPlatformFilter>{},
    CatalogContentFilters contentFilters = CatalogContentFilters.defaults,
    int limit = 20,
    int offset = 0,
  }) async {
    return CatalogSearchResult(games: games);
  }

  @override
  Future<Game> getGameById(int igdbId, {bool forceRefresh = false}) async {
    return games.firstWhere((Game g) => g.igdbId == igdbId);
  }
}

class _FakeProfileRepo implements ProfileRepository {
  const _FakeProfileRepo(this.profile);

  final UserProfile profile;

  @override
  Future<UserProfile?> getProfile(String userId) async => profile;

  @override
  Future<bool> isUsernameAvailable(
    String username, {
    String? excludeUserId,
  }) async => true;

  @override
  Future<UserProfile> updateProfile({
    required String userId,
    required String username,
    required String displayName,
    required String bio,
  }) async => profile;

  @override
  Future<UserProfile> uploadAvatar({
    required String userId,
    required AvatarFile file,
  }) async => profile;

  @override
  Future<UserProfile> removeAvatar({required String userId}) async => profile;

  @override
  Future<UserProfile> uploadBanner({
    required String userId,
    required AvatarFile file,
  }) async => profile;

  @override
  Future<UserProfile> removeBanner({required String userId}) async => profile;

  @override
  Future<void> updateThemePreference({
    required String userId,
    required String? themeId,
  }) async {}
}

List<UserGameList> _defaultFixedLists({
  List<ListGameEntry> backlogEntries = const <ListGameEntry>[],
}) {
  return <UserGameList>[
    UserGameList(
      id: 'l-backlog',
      ownerId: 'u-1',
      name: 'Backlog',
      kind: GameListKind.backlog,
      isPublic: false,
      position: 0,
      entries: backlogEntries,
    ),
    const UserGameList(
      id: 'l-playing',
      ownerId: 'u-1',
      name: 'Jugando',
      kind: GameListKind.playing,
      isPublic: false,
      position: 1,
    ),
    const UserGameList(
      id: 'l-finished',
      ownerId: 'u-1',
      name: 'Terminados',
      kind: GameListKind.finished,
      isPublic: false,
      position: 2,
    ),
    const UserGameList(
      id: 'l-favorites',
      ownerId: 'u-1',
      name: 'Favoritos',
      kind: GameListKind.favorites,
      isPublic: false,
      position: 3,
    ),
  ];
}

void main() {
  final eldenRing = Game(
    igdbId: 119133,
    title: 'Elden Ring',
    summary: 'RPG de acción en las Tierras Intermedias.',
    platforms: const <GamePlatform>[
      GamePlatform(id: 6, name: 'PC (Microsoft Windows)', abbreviation: 'PC'),
    ],
    genres: const <String>['RPG'],
    developer: 'FromSoftware',
    releaseDate: DateTime(2022, 2, 25),
  );

  test(
    'HiveListsCacheRepository persists, reloads offline snapshot and clears per user (RNF-05)',
    () async {
      final tempDir = await Directory.systemTemp.createTemp('hive_lists_test_');
      addTearDown(() async {
        await Hive.close();
        if (tempDir.existsSync()) {
          tempDir.deleteSync(recursive: true);
        }
      });

      Hive.init(tempDir.path);
      final box = await Hive.openBox<String>('test_lists_box');
      final cache = HiveListsCacheRepository(box);

      final initial = _defaultFixedLists(
        backlogEntries: <ListGameEntry>[
          ListGameEntry(
            listId: 'l-backlog',
            gameId: 119133,
            title: 'Elden Ring',
            developer: 'FromSoftware',
            releaseDate: DateTime(2022, 2, 25),
            addedAt: DateTime.utc(2026, 12, 9),
          ),
        ],
      );

      await cache.saveCachedLists('u-1', initial);
      final loaded = await cache.loadCachedLists('u-1');
      expect(loaded, isNotNull);
      expect(loaded!.isFromOfflineCache, isTrue);
      expect(loaded.lists.length, 4);
      expect(loaded.findById('l-backlog')!.entries.single.title, 'Elden Ring');

      await cache.clearCacheForUser('u-1');
      expect(await cache.loadCachedLists('u-1'), isNull);
    },
  );

  testWidgets(
    'manages fixed & custom lists, rejects duplicates and reflects public lists in Profile (RF-05, RF-07, RF-08, CU-07)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();
      final listsRepo = _FakeListsRepository(_defaultFixedLists());
      final cache = InMemoryListsCacheRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            supabaseStatusProvider.overrideWithValue(
              const SupabaseStatus.configured(),
            ),
            authSessionProvider.overrideWithValue(
              const AuthSessionUser(id: 'u-1', email: 'sergio@example.com'),
            ),
            listsRepositoryProvider.overrideWithValue(listsRepo),
            localListsCacheRepositoryProvider.overrideWithValue(cache),
            profileRepositoryProvider.overrideWithValue(
              const _FakeProfileRepo(
                UserProfile(id: 'u-1', username: 'Exenz', displayName: 'Sergio'),
              ),
            ),
            myPublicListsProvider.overrideWith((Ref ref) {
              return ref
                  .watch(myListsProvider)
                  .whenData((snapshot) => mapPublicListSummaries(snapshot.lists));
            }),
          ],
          child: const BacklogApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Las 4 listas fijas aparecen privadas por defecto (RF-05, RF-07).
      expect(find.text('Backlog'), findsOneWidget);
      expect(find.text('Jugando'), findsOneWidget);
      expect(find.text('Terminados'), findsOneWidget);
      expect(find.text('Favoritos'), findsOneWidget);

      // Menú de lista fija no ofrece Renombrar ni Eliminar (RF-07).
      await tester.tap(
        find.byKey(const ValueKey<String>('list-card-menu-l-backlog')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Hacer pública'), findsOneWidget);
      expect(find.text('Renombrar'), findsNothing);
      expect(find.text('Eliminar lista'), findsNothing);

      // Hacer pública Backlog.
      await tester.tap(find.text('Hacer pública'));
      await tester.pumpAndSettle();

      // Crear lista personalizada pública "Must-play" (RF-08).
      await tester.tap(
        find.byKey(const ValueKey<String>('library-create-list-fab')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey<String>('list-name-field')),
        'Must-play',
      );
      await tester.tap(find.byKey(const ValueKey<String>('list-public-switch')));
      await tester.tap(
        find.byKey(const ValueKey<String>('list-dialog-submit-button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Must-play'), findsOneWidget);

      // Intentar crear duplicado case-insensitive -> aviso (CU-07).
      await tester.tap(
        find.byKey(const ValueKey<String>('library-create-list-fab')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey<String>('list-name-field')),
        'must-play',
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('list-dialog-submit-button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ya tienes una lista con ese nombre.'), findsOneWidget);

      // Comprobar en Perfil que las listas públicas aparecen en su orden (RF-05).
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('profile-public-list-card-l-backlog')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('profile-public-list-card-custom-1')),
        findsOneWidget,
      );

      // Volver a Mi biblioteca, renombrar y eliminar la lista personalizada.
      await tester.tap(find.text('Mi biblioteca'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('list-card-menu-custom-1')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Renombrar'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey<String>('list-name-field')),
        'Joyas indie',
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('list-dialog-submit-button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Joyas indie'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('list-card-menu-custom-1')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eliminar lista'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('confirm-delete-list-button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Joyas indie'), findsNothing);
    },
  );

  testWidgets(
    'adds game from GameDetailScreen with exclusivity auto-move and guest sign-in prompt (RF-09, RF-10, RF-20, CU-03)',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();
      final catalogRepo = _FakeCatalogRepo(<Game>[eldenRing]);

      // 1. Invitado: pulsar Añadir a listas pide iniciar sesión (CU-03).
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            supabaseStatusProvider.overrideWithValue(
              const SupabaseStatus.configured(),
            ),
            authSessionProvider.overrideWithValue(null),
            catalogRepositoryProvider.overrideWithValue(catalogRepo),
          ],
          child: const BacklogApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Buscar'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey<String>('catalog-search-field')),
        'Elden',
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Elden Ring'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('game-detail-add-to-lists-button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Inicia sesión para guardar juegos'), findsOneWidget);

      // 2. Autenticado: añadir a Backlog + Favoritos y mover a Jugando (RF-10, RF-20).
      final listsRepo = _FakeListsRepository(_defaultFixedLists());
      final cache = InMemoryListsCacheRepository();
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            supabaseStatusProvider.overrideWithValue(
              const SupabaseStatus.configured(),
            ),
            authSessionProvider.overrideWithValue(
              const AuthSessionUser(id: 'u-1', email: 'sergio@example.com'),
            ),
            catalogRepositoryProvider.overrideWithValue(catalogRepo),
            listsRepositoryProvider.overrideWithValue(listsRepo),
            localListsCacheRepositoryProvider.overrideWithValue(cache),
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

      await tester.tap(find.text('Buscar'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey<String>('catalog-search-field')),
        'Elden',
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Elden Ring'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('game-detail-add-to-lists-button')),
      );
      await tester.pumpAndSettle();

      // Marcar Backlog y Favoritos.
      await tester.tap(
        find.byKey(const ValueKey<String>('detail-list-exclusive-l-backlog')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('detail-list-other-l-favorites')),
      );
      await tester.pumpAndSettle();

      // Marcar Jugando -> mueve automáticamente desde Backlog conservando Favoritos.
      await tester.tap(
        find.byKey(const ValueKey<String>('detail-list-exclusive-l-playing')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Movido de «Backlog» a «Jugando».'), findsOneWidget);

      final backlog = listsRepo.currentLists.firstWhere(
        (UserGameList l) => l.id == 'l-backlog',
      );
      final playing = listsRepo.currentLists.firstWhere(
        (UserGameList l) => l.id == 'l-playing',
      );
      final favorites = listsRepo.currentLists.firstWhere(
        (UserGameList l) => l.id == 'l-favorites',
      );
      expect(backlog.containsGame(119133), isFalse);
      expect(playing.containsGame(119133), isTrue);
      expect(favorites.containsGame(119133), isTrue);
    },
  );

  testWidgets(
    'reads own lists from offline cache and rejects mutations when offline (RNF-05, CU-04)',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();
      final cache = InMemoryListsCacheRepository();
      final initialLists = _defaultFixedLists(
        backlogEntries: <ListGameEntry>[
          ListGameEntry(
            listId: 'l-backlog',
            gameId: 119133,
            title: 'Elden Ring',
            developer: 'FromSoftware',
            releaseDate: DateTime(2022, 2, 25),
            addedAt: DateTime.utc(2026, 12, 9),
          ),
        ],
      );
      // Pre-poblar caché local y simular arranque sin conexión.
      await cache.saveCachedLists('u-1', initialLists);
      final offlineRepo = _FakeListsRepository(initialLists)..throwOffline = true;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            supabaseStatusProvider.overrideWithValue(
              const SupabaseStatus.configured(),
            ),
            authSessionProvider.overrideWithValue(
              const AuthSessionUser(id: 'u-1', email: 'sergio@example.com'),
            ),
            listsRepositoryProvider.overrideWithValue(offlineRepo),
            localListsCacheRepositoryProvider.overrideWithValue(cache),
          ],
          child: const BacklogApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Muestra las listas cacheadas con aviso de modo sin conexión (RNF-05).
      expect(
        find.byKey(const ValueKey<String>('library-offline-cache-banner')),
        findsOneWidget,
      );
      expect(find.text('Backlog'), findsOneWidget);

      // Abrir detalle de Backlog sin conexión y ver el juego cacheado.
      await tester.tap(
        find.byKey(const ValueKey<String>('library-list-card-l-backlog')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Elden Ring'), findsOneWidget);

      // Intentar quitar el juego sin conexión -> avisa y NO modifica la lista (CU-04).
      await tester.tap(
        find.byKey(const ValueKey<String>('list-entry-menu-119133')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quitar de esta lista'));
      await tester.pumpAndSettle();

      expect(
        find.text('Sin conexión a internet. No se han guardado los cambios.'),
        findsOneWidget,
      );
      expect(find.text('Elden Ring'), findsOneWidget);
    },
  );
}
