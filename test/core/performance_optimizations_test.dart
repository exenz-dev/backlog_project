import 'dart:async';

import 'package:backlog_project/core/auth/auth_session.dart';
import 'package:backlog_project/core/config/shared_preferences_provider.dart';
import 'package:backlog_project/core/errors/app_failure.dart';
import 'package:backlog_project/features/lists/data/hive_lists_cache_repository.dart';
import 'package:backlog_project/features/lists/domain/game_list.dart';
import 'package:backlog_project/features/lists/domain/list_kind.dart';
import 'package:backlog_project/features/lists/domain/lists_repository.dart';
import 'package:backlog_project/features/lists/presentation/lists_controller.dart';
import 'package:backlog_project/features/profile/data/shared_prefs_profile_cache.dart';
import 'package:backlog_project/features/profile/domain/avatar_file.dart';
import 'package:backlog_project/features/profile/domain/profile_repository.dart';
import 'package:backlog_project/features/profile/domain/user_profile.dart';
import 'package:backlog_project/features/profile/presentation/profile_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ControlledListsRepository implements ListsRepository {
  Completer<List<UserGameList>>? getMyListsCompleter;
  Completer<UserGameList>? visibilityCompleter;

  @override
  Future<List<UserGameList>> getMyLists({required String userId}) {
    return getMyListsCompleter!.future;
  }

  @override
  Future<List<UserGameList>> getPublicListsForUser({
    required String userId,
  }) async => const <UserGameList>[];

  @override
  Future<UserGameList> createCustomList({
    required String userId,
    required String name,
    required bool isPublic,
    required int position,
  }) async => throw UnimplementedError();

  @override
  Future<UserGameList> renameList({
    required String listId,
    required String name,
  }) async => throw UnimplementedError();

  @override
  Future<UserGameList> updateListVisibility({
    required String listId,
    required bool isPublic,
  }) {
    return visibilityCompleter!.future;
  }

  @override
  Future<void> deleteCustomList({required String listId}) async {}

  @override
  Future<void> reorderLists({required List<String> orderedListIds}) async {}

  @override
  Future<ExclusiveMoveResult> setGameExclusiveList({
    required int gameId,
    required String targetListId,
  }) async => throw UnimplementedError();

  @override
  Future<void> addGameToList({
    required String listId,
    required int gameId,
  }) async {}

  @override
  Future<void> removeGameFromList({
    required String listId,
    required int gameId,
  }) async {}
}

class _ControlledProfileRepository implements ProfileRepository {
  _ControlledProfileRepository(this.completer);

  final Completer<UserProfile?> completer;

  @override
  Future<UserProfile?> getProfile(String userId) => completer.future;

  @override
  Future<bool> isUsernameAvailable(
    String username, {
    String? excludeUserId,
  }) async => true;

  @override
  Future<UserProfile> updateProfile({
    required String userId,
    required String displayName,
    required String username,
    required String bio,
  }) async => throw UnimplementedError();

  @override
  Future<UserProfile> uploadAvatar({
    required String userId,
    required AvatarFile file,
  }) async => throw UnimplementedError();

  @override
  Future<UserProfile> removeAvatar({required String userId}) async =>
      throw UnimplementedError();

  @override
  Future<UserProfile> uploadBanner({
    required String userId,
    required AvatarFile file,
  }) async => throw UnimplementedError();

  @override
  Future<UserProfile> removeBanner({required String userId}) async =>
      throw UnimplementedError();

  @override
  Future<void> updateThemePreference({
    required String userId,
    required String? themeId,
  }) async {}
}

void main() {
  test('GameMembershipsIndex resolves memberships in O(1) per game', () {
    final lists = <UserGameList>[
      UserGameList(
        id: 'l-backlog',
        ownerId: 'u-1',
        name: 'Backlog',
        kind: GameListKind.backlog,
        isPublic: false,
        position: 0,
        entries: <ListGameEntry>[
          ListGameEntry(
            listId: 'l-backlog',
            gameId: 42,
            title: 'Hollow Knight',
            addedAt: DateTime.utc(2026, 12, 17),
          ),
        ],
      ),
      UserGameList(
        id: 'l-fav',
        ownerId: 'u-1',
        name: 'Favoritos',
        kind: GameListKind.favorites,
        isPublic: true,
        position: 1,
        entries: <ListGameEntry>[
          ListGameEntry(
            listId: 'l-fav',
            gameId: 42,
            title: 'Hollow Knight',
            addedAt: DateTime.utc(2026, 12, 17),
          ),
        ],
      ),
    ];

    final index = GameMembershipsIndex.fromLists(lists);
    final for42 = index.membershipsFor(42);
    expect(for42.where((m) => m.containsGame).map((m) => m.listId), <String>[
      'l-backlog',
      'l-fav',
    ]);
    final for999 = index.membershipsFor(999);
    expect(for999.where((m) => m.containsGame), isEmpty);
  });

  test(
    'MyListsController loads cache-first, revalidates in background, and applies optimistic updates with rollback',
    () async {
      const user = AuthSessionUser(id: 'u-1', email: 'u@example.com');
      final cachedList = const UserGameList(
        id: 'l-1',
        ownerId: 'u-1',
        name: 'Backlog',
        kind: GameListKind.backlog,
        isPublic: false,
        position: 0,
      );
      final remoteUpdatedList = cachedList.copyWith(isPublic: true);

      final cache = InMemoryListsCacheRepository();
      await cache.saveCachedLists('u-1', <UserGameList>[cachedList]);

      final repo = _ControlledListsRepository()
        ..getMyListsCompleter = Completer<List<UserGameList>>();

      final container = ProviderContainer(
        overrides: [
          authSessionProvider.overrideWithValue(user),
          listsRepositoryProvider.overrideWithValue(repo),
          localListsCacheRepositoryProvider.overrideWithValue(cache),
        ],
      );
      addTearDown(container.dispose);

      // Resolves IMMEDIATELY from cache even though remote Completer hasn't completed.
      final initial = await container.read(myListsProvider.future);
      expect(initial.lists.single.isPublic, isFalse);

      // Remote completes in background -> state updates silently.
      repo.getMyListsCompleter!.complete(<UserGameList>[remoteUpdatedList]);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(
        container.read(myListsProvider).asData!.value.lists.single.isPublic,
        isTrue,
      );

      // Optimistic update: toggling visibility reflects immediately BEFORE remote resolves.
      repo.visibilityCompleter = Completer<UserGameList>();
      final updateFuture = container
          .read(myListsProvider.notifier)
          .updateListVisibility(listId: 'l-1', isPublic: false);
      expect(
        container.read(myListsProvider).asData!.value.lists.single.isPublic,
        isFalse,
      );

      // Remote fails with NetworkFailure -> rolls back cleanly to true!
      repo.visibilityCompleter!.completeError(
        const NetworkFailure(message: 'offline'),
      );
      await expectLater(updateFuture, throwsA(isA<ListsFailure>()));
      expect(
        container.read(myListsProvider).asData!.value.lists.single.isPublic,
        isTrue,
      );
    },
  );

  test(
    'MyProfileController serves cached profile immediately and revalidates in background',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      const cachedProfile = UserProfile(
        id: 'u-1',
        username: 'cached_user',
        displayName: 'Cached Name',
      );
      const freshProfile = UserProfile(
        id: 'u-1',
        username: 'cached_user',
        displayName: 'Fresh Name',
      );
      await ProfileLocalCache(prefs).save(cachedProfile);

      final completer = Completer<UserProfile?>();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authSessionProvider.overrideWithValue(
            const AuthSessionUser(id: 'u-1', email: 'u@example.com'),
          ),
          profileRepositoryProvider.overrideWithValue(
            _ControlledProfileRepository(completer),
          ),
        ],
      );
      addTearDown(container.dispose);

      // Resolves immediately with cached profile before remote completes.
      final initial = await container.read(myProfileProvider.future);
      expect(initial?.displayName, 'Cached Name');

      // Remote completes -> updates state and local cache silently.
      completer.complete(freshProfile);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(
        container.read(myProfileProvider).asData?.value?.displayName,
        'Fresh Name',
      );
      expect(ProfileLocalCache(prefs).load('u-1')?.displayName, 'Fresh Name');
    },
  );
}
