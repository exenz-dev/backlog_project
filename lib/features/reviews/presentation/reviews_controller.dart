import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_session.dart';
import '../../../core/config/supabase_provider.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/moderation/moderation_ports.dart';
import '../../../core/reviews/reviews_ports.dart';
import '../data/supabase_reviews_repository.dart';
import '../domain/game_review.dart';
import '../domain/reviews_repository.dart';

final reviewsRepositoryProvider = Provider<ReviewsRepository?>((Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) {
    return null;
  }
  return SupabaseReviewsRepository(client);
});

class GameReviewsController extends AsyncNotifier<GameReviewsSummary> {
  GameReviewsController(this.gameId);

  final int gameId;

  @override
  Future<GameReviewsSummary> build() async {
    final repository = ref.watch(reviewsRepositoryProvider);
    final blockedIds = ref.watch(blockedUserIdsProvider);
    if (repository == null) {
      return const GameReviewsSummary(reviews: <GameReview>[]);
    }

    final fetched = await repository.getReviewsForGame(gameId);
    final visible = fetched
        .where((GameReview r) => !blockedIds.contains(r.userId))
        .toList(growable: false);
    return GameReviewsSummary(reviews: visible);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<GameReview> createReview({
    required double rating,
    required String body,
    required bool hasSpoilers,
  }) async {
    final session = ref.read(authSessionProvider);
    if (session == null) {
      throw const AuthFailure(code: AuthFailureCode.unauthenticated);
    }
    final repository = ref.read(reviewsRepositoryProvider);
    if (repository == null) {
      throw const AuthFailure(code: AuthFailureCode.notConfigured);
    }

    final created = await repository.createReview(
      userId: session.id,
      gameId: gameId,
      rating: rating,
      body: body,
      hasSpoilers: hasSpoilers,
    );

    final current = state.asData?.value.reviews ?? const <GameReview>[];
    final updated = <GameReview>[
      created,
      ...current.where((GameReview r) => r.id != created.id),
    ];
    state = AsyncData<GameReviewsSummary>(GameReviewsSummary(reviews: updated));
    ref.invalidate(reviewsByUserProvider(session.id));
    return created;
  }

  Future<GameReview> updateReview({
    required String reviewId,
    required double rating,
    required String body,
    required bool hasSpoilers,
  }) async {
    final session = ref.read(authSessionProvider);
    if (session == null) {
      throw const AuthFailure(code: AuthFailureCode.unauthenticated);
    }
    final repository = ref.read(reviewsRepositoryProvider);
    if (repository == null) {
      throw const AuthFailure(code: AuthFailureCode.notConfigured);
    }

    final edited = await repository.updateReview(
      reviewId: reviewId,
      rating: rating,
      body: body,
      hasSpoilers: hasSpoilers,
    );

    final current = state.asData?.value.reviews ?? const <GameReview>[];
    final updated = current
        .map((GameReview r) => r.id == edited.id ? edited : r)
        .toList(growable: false);
    state = AsyncData<GameReviewsSummary>(GameReviewsSummary(reviews: updated));
    ref.invalidate(reviewsByUserProvider(session.id));
    return edited;
  }

  Future<void> deleteReview({required String reviewId}) async {
    final session = ref.read(authSessionProvider);
    if (session == null) {
      throw const AuthFailure(code: AuthFailureCode.unauthenticated);
    }
    final repository = ref.read(reviewsRepositoryProvider);
    if (repository == null) {
      throw const AuthFailure(code: AuthFailureCode.notConfigured);
    }

    await repository.deleteReview(reviewId: reviewId);

    final current = state.asData?.value.reviews ?? const <GameReview>[];
    final updated = current
        .where((GameReview r) => r.id != reviewId)
        .toList(growable: false);
    state = AsyncData<GameReviewsSummary>(GameReviewsSummary(reviews: updated));
    ref.invalidate(reviewsByUserProvider(session.id));
  }
}

final gameReviewsProvider =
    AsyncNotifierProvider.autoDispose.family<
      GameReviewsController,
      GameReviewsSummary,
      int
    >(GameReviewsController.new);
