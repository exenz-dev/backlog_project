import '../../../core/reviews/reviews_ports.dart';
import 'game_review.dart';

abstract interface class ReviewsRepository {
  Future<List<GameReview>> getReviewsForGame(int gameId);

  Future<List<UserReviewSummary>> getReviewsByUser(String userId);

  Future<GameReview> createReview({
    required String userId,
    required int gameId,
    required double rating,
    required String body,
    required bool hasSpoilers,
  });

  Future<GameReview> updateReview({
    required String reviewId,
    required double rating,
    required String body,
    required bool hasSpoilers,
  });

  Future<void> deleteReview({required String reviewId});
}
