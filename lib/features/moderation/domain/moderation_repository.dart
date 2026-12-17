import 'blocked_user.dart';

abstract interface class ModerationRepository {
  Future<void> reportReview({
    required String reporterId,
    required String reviewId,
    required String reason,
  });

  Future<void> reportProfile({
    required String reporterId,
    required String profileId,
    required String reason,
  });

  Future<List<BlockedUser>> getBlockedUsers({required String blockerId});

  Future<void> blockUser({
    required String blockerId,
    required String blockedId,
  });

  Future<void> unblockUser({
    required String blockerId,
    required String blockedId,
  });
}
