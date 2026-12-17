import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_session.dart';
import '../../../core/config/supabase_provider.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/moderation/moderation_ports.dart';
import '../data/supabase_moderation_repository.dart';
import '../domain/blocked_user.dart';
import '../domain/moderation_repository.dart';

final moderationRepositoryProvider = Provider<ModerationRepository?>((Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) {
    return null;
  }
  return SupabaseModerationRepository(client);
});

class BlockedUsersController extends AsyncNotifier<List<BlockedUser>> {
  @override
  Future<List<BlockedUser>> build() async {
    final session = ref.watch(authSessionProvider);
    if (session == null) {
      return const <BlockedUser>[];
    }
    final repository = ref.watch(moderationRepositoryProvider);
    if (repository == null) {
      return const <BlockedUser>[];
    }
    return repository.getBlockedUsers(blockerId: session.id);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> reportReview({
    required String reviewId,
    required String reason,
  }) async {
    final session = ref.read(authSessionProvider);
    if (session == null) {
      throw const AuthFailure(code: AuthFailureCode.unauthenticated);
    }
    final repository = ref.read(moderationRepositoryProvider);
    if (repository == null) {
      throw const AuthFailure(code: AuthFailureCode.notConfigured);
    }
    await repository.reportReview(
      reporterId: session.id,
      reviewId: reviewId,
      reason: reason,
    );
  }

  Future<void> reportProfile({
    required String profileId,
    required String reason,
  }) async {
    final session = ref.read(authSessionProvider);
    if (session == null) {
      throw const AuthFailure(code: AuthFailureCode.unauthenticated);
    }
    final repository = ref.read(moderationRepositoryProvider);
    if (repository == null) {
      throw const AuthFailure(code: AuthFailureCode.notConfigured);
    }
    await repository.reportProfile(
      reporterId: session.id,
      profileId: profileId,
      reason: reason,
    );
  }

  Future<void> blockUser({
    required String userId,
    String username = '',
    String displayName = '',
  }) async {
    final session = ref.read(authSessionProvider);
    if (session == null) {
      throw const AuthFailure(code: AuthFailureCode.unauthenticated);
    }
    final repository = ref.read(moderationRepositoryProvider);
    if (repository == null) {
      throw const AuthFailure(code: AuthFailureCode.notConfigured);
    }

    await repository.blockUser(blockerId: session.id, blockedId: userId);

    final current = state.asData?.value ?? const <BlockedUser>[];
    final alreadyListed = current.any((BlockedUser u) => u.blockedId == userId);
    if (!alreadyListed) {
      state = AsyncData<List<BlockedUser>>(<BlockedUser>[
        BlockedUser(
          blockedId: userId,
          username: username,
          displayName: displayName,
          blockedAt: DateTime.now().toUtc(),
        ),
        ...current,
      ]);
    }
  }

  Future<void> unblockUser({required String userId}) async {
    final session = ref.read(authSessionProvider);
    if (session == null) {
      throw const AuthFailure(code: AuthFailureCode.unauthenticated);
    }
    final repository = ref.read(moderationRepositoryProvider);
    if (repository == null) {
      throw const AuthFailure(code: AuthFailureCode.notConfigured);
    }

    await repository.unblockUser(blockerId: session.id, blockedId: userId);

    final current = state.asData?.value ?? const <BlockedUser>[];
    state = AsyncData<List<BlockedUser>>(
      current.where((BlockedUser u) => u.blockedId != userId).toList(),
    );
  }
}

final blockedUsersProvider =
    AsyncNotifierProvider<BlockedUsersController, List<BlockedUser>>(
      BlockedUsersController.new,
    );

class ModerationActionPortAdapter implements ModerationActionPort {
  const ModerationActionPortAdapter(this._controller);

  final BlockedUsersController _controller;

  @override
  Future<void> reportReview({
    required String reviewId,
    required String reason,
  }) {
    return _controller.reportReview(reviewId: reviewId, reason: reason);
  }

  @override
  Future<void> reportProfile({
    required String profileId,
    required String reason,
  }) {
    return _controller.reportProfile(profileId: profileId, reason: reason);
  }

  @override
  Future<void> blockUser({required String userId}) {
    return _controller.blockUser(userId: userId);
  }

  @override
  Future<void> unblockUser({required String userId}) {
    return _controller.unblockUser(userId: userId);
  }
}
