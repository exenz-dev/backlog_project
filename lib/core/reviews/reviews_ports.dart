import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef GameReviewsSectionBuilder =
    Widget Function(
      BuildContext context, {
      required int igdbId,
      required String gameTitle,
      required bool isGameFinished,
    });

typedef OpenReviewEditorCallback =
    Future<void> Function(
      BuildContext context, {
      required int igdbId,
      required String gameTitle,
    });

/// Resumen público de una reseña escrita por un usuario, expuesto a otros
/// módulos (como `profile`) sin acoplarlos al dominio interno de `reviews` (RNF-01).
@immutable
class UserReviewSummary {
  const UserReviewSummary({
    required this.id,
    required this.gameId,
    required this.gameTitle,
    this.gameCoverUrl,
    required this.rating,
    required this.body,
    required this.hasSpoilers,
    required this.createdAt,
  });

  final String id;
  final int gameId;
  final String gameTitle;
  final String? gameCoverUrl;
  final double rating;
  final String body;
  final bool hasSpoilers;
  final DateTime createdAt;
}

/// Constructor de la sección de nota media y reseñas inyectado desde
/// `app_composition.dart` para que `catalog` no importe `reviews` (RNF-01).
final gameReviewsSectionBuilderProvider = Provider<GameReviewsSectionBuilder?>(
  (Ref ref) => null,
);

/// Indica si el usuario autenticado actual ya ha reseñado el juego [igdbId].
final hasCurrentUserReviewedGameProvider = Provider.family<bool, int>(
  (Ref ref, int igdbId) => false,
);

/// Abre el editor de reseña para el juego indicado, inyectado desde `app_composition.dart`.
final openReviewEditorCallbackProvider = Provider<OpenReviewEditorCallback?>(
  (Ref ref) => null,
);

/// Reseñas públicas de cualquier usuario visible por su ID (para Perfil propio y público).
final reviewsByUserProvider =
    FutureProvider.autoDispose.family<List<UserReviewSummary>, String>((
      Ref ref,
      String userId,
    ) async {
      return const <UserReviewSummary>[];
    });
