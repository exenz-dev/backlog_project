import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import '../domain/game_list.dart';
import '../domain/list_kind.dart';
import '../domain/lists_repository.dart';

class SupabaseListsRepository implements ListsRepository {
  const SupabaseListsRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<UserGameList>> getMyLists({required String userId}) {
    return _fetchListsForOwner(userId: userId, publicOnly: false);
  }

  @override
  Future<List<UserGameList>> getPublicListsForUser({required String userId}) {
    return _fetchListsForOwner(userId: userId, publicOnly: true);
  }

  Future<List<UserGameList>> _fetchListsForOwner({
    required String userId,
    required bool publicOnly,
  }) async {
    try {
      var query = _client
          .from('lists')
          .select(
            'id, owner_id, name, kind, is_public, position, created_at, updated_at',
          )
          .eq('owner_id', userId);
      if (publicOnly) {
        query = query.eq('is_public', true);
      }
      final rawLists = await query
          .order('position', ascending: true)
          .order('created_at', ascending: true);

      final listMaps = (rawLists as List)
          .map((dynamic row) => Map<String, dynamic>.from(row as Map))
          .toList(growable: false);

      if (listMaps.isEmpty) {
        return const <UserGameList>[];
      }

      final listIds = listMaps
          .map((Map<String, dynamic> row) => row['id'] as String)
          .toList(growable: false);

      final rawEntries = await _client
          .from('list_entries')
          .select(
            'list_id, game_id, added_at, position, games(igdb_id, title, cover_url, developer, release_date)',
          )
          .inFilter('list_id', listIds)
          .order('position', ascending: true)
          .order('added_at', ascending: false);

      final entriesByList = <String, List<ListGameEntry>>{};
      for (final dynamic item in rawEntries as List) {
        final entry = ListGameEntry.fromSupabaseMap(
          Map<String, dynamic>.from(item as Map),
        );
        entriesByList
            .putIfAbsent(entry.listId, () => <ListGameEntry>[])
            .add(entry);
      }

      return listMaps
          .map(
            (Map<String, dynamic> map) => UserGameList.fromSupabaseMap(
              map,
              entries: entriesByList[map['id'] as String] ??
                  const <ListGameEntry>[],
            ),
          )
          .toList(growable: false);
    } catch (error) {
      throw mapListsException(error);
    }
  }

  @override
  Future<UserGameList> createCustomList({
    required String userId,
    required String name,
    required bool isPublic,
    required int position,
  }) async {
    try {
      final data = await _client
          .from('lists')
          .insert(<String, dynamic>{
            'owner_id': userId,
            'name': name.trim(),
            'kind': GameListKind.custom.apiKey,
            'is_public': isPublic,
            'position': position,
          })
          .select('id, owner_id, name, kind, is_public, position, created_at, updated_at')
          .single();

      return UserGameList.fromSupabaseMap(Map<String, dynamic>.from(data));
    } catch (error) {
      throw mapListsException(error);
    }
  }

  @override
  Future<UserGameList> renameList({
    required String listId,
    required String name,
  }) async {
    try {
      final data = await _client
          .from('lists')
          .update(<String, dynamic>{'name': name.trim()})
          .eq('id', listId)
          .select('id, owner_id, name, kind, is_public, position, created_at, updated_at')
          .single();

      return UserGameList.fromSupabaseMap(Map<String, dynamic>.from(data));
    } catch (error) {
      throw mapListsException(error);
    }
  }

  @override
  Future<UserGameList> updateListVisibility({
    required String listId,
    required bool isPublic,
  }) async {
    try {
      final data = await _client
          .from('lists')
          .update(<String, dynamic>{'is_public': isPublic})
          .eq('id', listId)
          .select('id, owner_id, name, kind, is_public, position, created_at, updated_at')
          .single();

      return UserGameList.fromSupabaseMap(Map<String, dynamic>.from(data));
    } catch (error) {
      throw mapListsException(error);
    }
  }

  @override
  Future<void> deleteCustomList({required String listId}) async {
    try {
      await _client.from('lists').delete().eq('id', listId);
    } catch (error) {
      throw mapListsException(error);
    }
  }

  @override
  Future<void> reorderLists({required List<String> orderedListIds}) async {
    try {
      await _client.rpc(
        'reorder_my_lists',
        params: <String, dynamic>{'p_list_ids': orderedListIds},
      );
    } catch (error) {
      throw mapListsException(error);
    }
  }

  @override
  Future<ExclusiveMoveResult> setGameExclusiveList({
    required int gameId,
    required String targetListId,
  }) async {
    try {
      final dynamic result = await _client.rpc(
        'set_game_exclusive_list',
        params: <String, dynamic>{
          'p_game_id': gameId,
          'p_target_list_id': targetListId,
        },
      );

      final map = result is Map<String, dynamic>
          ? result
          : result is Map
              ? Map<String, dynamic>.from(result)
              : const <String, dynamic>{};

      final previousKindRaw = map['previous_kind'] as String?;
      final targetKindRaw = map['target_kind'] as String?;

      return ExclusiveMoveResult(
        previousListId: map['previous_list_id'] as String?,
        previousKind: previousKindRaw != null
            ? GameListKind.fromApiKey(previousKindRaw)
            : null,
        targetListId: (map['target_list_id'] as String?) ?? targetListId,
        targetKind: GameListKind.fromApiKey(targetKindRaw),
      );
    } catch (error) {
      throw mapListsException(error);
    }
  }

  @override
  Future<void> addGameToList({
    required String listId,
    required int gameId,
  }) async {
    try {
      await _client.from('list_entries').upsert(
        <String, dynamic>{
          'list_id': listId,
          'game_id': gameId,
        },
        onConflict: 'list_id,game_id',
        ignoreDuplicates: true,
      );
    } catch (error) {
      throw mapListsException(error);
    }
  }

  @override
  Future<void> removeGameFromList({
    required String listId,
    required int gameId,
  }) async {
    try {
      await _client
          .from('list_entries')
          .delete()
          .eq('list_id', listId)
          .eq('game_id', gameId);
    } catch (error) {
      throw mapListsException(error);
    }
  }
}

AppFailure mapListsException(Object error) {
  if (error is AppFailure) {
    return error;
  }
  if (error is SocketException ||
      error is TimeoutException ||
      error.runtimeType.toString().contains('ClientException')) {
    return NetworkFailure(message: error.toString(), cause: error);
  }
  if (error is PostgrestException) {
    final code = (error.code ?? '').trim();
    final msg = '${error.message} ${error.details ?? ''}'.toLowerCase();
    if (msg.contains('exclusive_list_conflict')) {
      return ListsFailure(
        code: ListsFailureCode.exclusiveConflict,
        message: error.message,
        cause: error,
      );
    }
    if (code == '23505' || msg.contains('lists_owner_name_unique')) {
      return ListsFailure(
        code: ListsFailureCode.duplicateName,
        message: error.message,
        cause: error,
      );
    }
    if (code == '42501' &&
        (msg.contains('cannot_delete_fixed_list') ||
            msg.contains('cannot_rename_fixed_list') ||
            msg.contains('cannot_change_list_identity'))) {
      return ListsFailure(
        code: ListsFailureCode.fixedListProtected,
        message: error.message,
        cause: error,
      );
    }
    if (code == 'PGRST116') {
      return ListsFailure(
        code: ListsFailureCode.notFound,
        message: error.message,
        cause: error,
      );
    }
  }
  return ListsFailure(
    code: ListsFailureCode.unknown,
    message: error.toString(),
    cause: error,
  );
}
