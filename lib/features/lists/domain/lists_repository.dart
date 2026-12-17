import 'game_list.dart';

abstract interface class ListsRepository {
  Future<List<UserGameList>> getMyLists({required String userId});

  Future<List<UserGameList>> getPublicListsForUser({required String userId});

  Future<UserGameList> createCustomList({
    required String userId,
    required String name,
    required bool isPublic,
    required int position,
  });

  Future<UserGameList> renameList({
    required String listId,
    required String name,
  });

  Future<UserGameList> updateListVisibility({
    required String listId,
    required bool isPublic,
  });

  Future<void> deleteCustomList({required String listId});

  Future<void> reorderLists({required List<String> orderedListIds});

  Future<ExclusiveMoveResult> setGameExclusiveList({
    required int gameId,
    required String targetListId,
  });

  Future<void> addGameToList({
    required String listId,
    required int gameId,
  });

  Future<void> removeGameFromList({
    required String listId,
    required int gameId,
  });
}
