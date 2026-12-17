import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef GameReviewsSectionBuilder =
    Widget Function(
      BuildContext context, {
      required int igdbId,
      required String gameTitle,
      required bool isGameFinished,
    });

/// Constructor de la sección de nota media y reseñas inyectado desde
/// `app_composition.dart` para que `catalog` no importe `reviews` (RNF-01).
final gameReviewsSectionBuilderProvider = Provider<GameReviewsSectionBuilder?>(
  (Ref ref) => null,
);
