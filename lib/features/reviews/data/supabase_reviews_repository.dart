import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/reviews/reviews_ports.dart';
import '../domain/game_review.dart';
import '../domain/reviews_repository.dart';

class SupabaseReviewsRepository implements ReviewsRepository {
  const SupabaseReviewsRepository(this._client);

  final SupabaseClient _client;

  static const String _selectFields =
      'id, user_id, game_id, rating, body, has_spoilers, created_at, updated_at, '
      'profiles!reviews_user_id_fkey(username, display_name, avatar_url)';

  @override
  Future<List<GameReview>> getReviewsForGame(int gameId) async {
    try {
      final rows = await _client
          .from('reviews')
          .select(_selectFields)
          .eq('game_id', gameId)
          .order('created_at', ascending: false);

      return (rows as List)
          .map(
            (dynamic row) => GameReview.fromSupabaseMap(
              Map<String, dynamic>.from(row as Map),
            ),
          )
          .toList(growable: false);
    } catch (error) {
      throw mapReviewsException(error);
    }
  }

  @override
  Future<List<UserReviewSummary>> getReviewsByUser(String userId) async {
    try {
      final rows = await _client
          .from('reviews')
          .select(
            'id, game_id, rating, body, has_spoilers, created_at, '
            'games(title, cover_url)',
          )
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (rows as List)
          .map((dynamic row) {
            final map = Map<String, dynamic>.from(row as Map);
            final gameRaw = map['games'];
            final gameMap = gameRaw is Map
                ? Map<String, dynamic>.from(gameRaw)
                : const <String, dynamic>{};
            final gameId = (map['game_id'] as num).toInt();
            final rawTitle = (gameMap['title'] as String?)?.trim();
            return UserReviewSummary(
              id: map['id'] as String,
              gameId: gameId,
              gameTitle: (rawTitle != null && rawTitle.isNotEmpty)
                  ? rawTitle
                  : '#$gameId',
              gameCoverUrl: gameMap['cover_url'] as String?,
              rating: (map['rating'] as num).toDouble(),
              body: (map['body'] as String? ?? '').trim(),
              hasSpoilers: map['has_spoilers'] as bool? ?? false,
              createdAt:
                  DateTime.tryParse(map['created_at'] as String? ?? '') ??
                  DateTime.now().toUtc(),
            );
          })
          .toList(growable: false);
    } catch (error) {
      throw mapReviewsException(error);
    }
  }

  @override
  Future<GameReview> createReview({
    required String userId,
    required int gameId,
    required double rating,
    required String body,
    required bool hasSpoilers,
  }) async {
    if (!GameReview.isValidRating(rating)) {
      throw const ReviewsFailure(code: ReviewsFailureCode.invalidRating);
    }
    final trimmedBody = body.trim();
    if (trimmedBody.length > GameReview.maxBodyLength) {
      throw const ReviewsFailure(code: ReviewsFailureCode.bodyTooLong);
    }

    try {
      final data = await _client
          .from('reviews')
          .insert(<String, dynamic>{
            'user_id': userId,
            'game_id': gameId,
            'rating': rating,
            'body': trimmedBody,
            'has_spoilers': hasSpoilers,
          })
          .select(_selectFields)
          .single();

      return GameReview.fromSupabaseMap(Map<String, dynamic>.from(data));
    } catch (error) {
      throw mapReviewsException(error);
    }
  }

  @override
  Future<GameReview> updateReview({
    required String reviewId,
    required double rating,
    required String body,
    required bool hasSpoilers,
  }) async {
    if (!GameReview.isValidRating(rating)) {
      throw const ReviewsFailure(code: ReviewsFailureCode.invalidRating);
    }
    final trimmedBody = body.trim();
    if (trimmedBody.length > GameReview.maxBodyLength) {
      throw const ReviewsFailure(code: ReviewsFailureCode.bodyTooLong);
    }

    try {
      final data = await _client
          .from('reviews')
          .update(<String, dynamic>{
            'rating': rating,
            'body': trimmedBody,
            'has_spoilers': hasSpoilers,
          })
          .eq('id', reviewId)
          .select(_selectFields)
          .single();

      return GameReview.fromSupabaseMap(Map<String, dynamic>.from(data));
    } catch (error) {
      throw mapReviewsException(error);
    }
  }

  @override
  Future<void> deleteReview({required String reviewId}) async {
    try {
      await _client.from('reviews').delete().eq('id', reviewId);
    } catch (error) {
      throw mapReviewsException(error);
    }
  }
}

AppFailure mapReviewsException(Object error) {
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
    if (msg.contains('game_not_finished')) {
      return ReviewsFailure(
        code: ReviewsFailureCode.gameNotFinished,
        message: error.message,
        cause: error,
      );
    }
    if (code == '23505' || msg.contains('reviews_user_game_unique')) {
      return ReviewsFailure(
        code: ReviewsFailureCode.duplicateReview,
        message: error.message,
        cause: error,
      );
    }
    if (msg.contains('reviews_rating_half_step')) {
      return ReviewsFailure(
        code: ReviewsFailureCode.invalidRating,
        message: error.message,
        cause: error,
      );
    }
    if (msg.contains('reviews_body_length')) {
      return ReviewsFailure(
        code: ReviewsFailureCode.bodyTooLong,
        message: error.message,
        cause: error,
      );
    }
    if (code == 'PGRST116') {
      return ReviewsFailure(
        code: ReviewsFailureCode.notFound,
        message: error.message,
        cause: error,
      );
    }
  }
  return ReviewsFailure(
    code: ReviewsFailureCode.unknown,
    message: error.toString(),
    cause: error,
  );
}
