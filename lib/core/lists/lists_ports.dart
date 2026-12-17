import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Resumen público de una lista, expuesto a otros módulos (como `profile`)
/// sin acoplarlos a las entidades internas de `lists` (RNF-01).
@immutable
class GameListSummary {
  const GameListSummary({
    required this.id,
    required this.name,
    required this.kind,
    required this.isPublic,
    required this.position,
    required this.gameCount,
    this.previewCoverUrls = const <String>[],
  });

  final String id;
  final String name;
  final String kind;
  final bool isPublic;
  final int position;
  final int gameCount;
  final List<String> previewCoverUrls;
}

/// Estado de pertenencia de un juego concreto a una lista del usuario,
/// utilizado desde la ficha del juego (`catalog`) mediante contrato (RF-20).
@immutable
class GameListMembership {
  const GameListMembership({
    required this.listId,
    required this.listName,
    required this.kind,
    required this.isExclusive,
    required this.containsGame,
  });

  final String listId;
  final String listName;
  final String kind;
  final bool isExclusive;
  final bool containsGame;
}

/// Resultado de asignar un juego a una lista exclusiva (Backlog / Jugando / Terminados).
@immutable
class GameListMoveOutcome {
  const GameListMoveOutcome({
    required this.targetListName,
    this.previousListName,
  });

  final String? previousListName;
  final String targetListName;

  bool get wasMoved =>
      previousListName != null && previousListName != targetListName;
}

/// Datos mínimos de un juego para actualizar la caché local de listas sin
/// importar las clases del módulo `catalog` (RNF-01).
@immutable
class GameListEntrySnapshot {
  const GameListEntrySnapshot({
    required this.igdbId,
    required this.title,
    this.coverUrl,
    this.releaseDate,
    this.developer,
  });

  final int igdbId;
  final String title;
  final String? coverUrl;
  final DateTime? releaseDate;
  final String? developer;
}

/// Puerto de acciones sobre listas expuesto a otros módulos (p. ej. `catalog`).
abstract interface class GameListsActionPort {
  Future<GameListMoveOutcome> setExclusiveList({
    required int igdbId,
    required String targetListId,
    GameListEntrySnapshot? gameSnapshot,
  });

  Future<void> setGameInList({
    required int igdbId,
    required String listId,
    required bool include,
    GameListEntrySnapshot? gameSnapshot,
  });
}

/// Puerto inyectado desde `app_composition.dart`.
final gameListsActionPortProvider = Provider<GameListsActionPort?>((ref) {
  return null;
});

/// Pertenencia del juego [igdbId] a las listas del usuario actual.
final gameMembershipsProvider =
    Provider.family<AsyncValue<List<GameListMembership>>, int>((
      Ref ref,
      int igdbId,
    ) {
      return const AsyncData<List<GameListMembership>>(<GameListMembership>[]);
    });

/// Listas públicas del usuario actual en el orden elegido (RF-05).
final myPublicListsProvider = Provider<AsyncValue<List<GameListSummary>>>((
  Ref ref,
) {
  return const AsyncData<List<GameListSummary>>(<GameListSummary>[]);
});

/// Listas públicas de cualquier usuario visible por su ID (RF-05, perfil público).
final publicListsByUserProvider =
    FutureProvider.autoDispose.family<List<GameListSummary>, String>((
      Ref ref,
      String userId,
    ) async {
      return const <GameListSummary>[];
    });
