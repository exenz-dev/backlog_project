import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import '../domain/blocked_user.dart';
import '../domain/moderation_repository.dart';

class SupabaseModerationRepository implements ModerationRepository {
  const SupabaseModerationRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> reportReview({
    required String reporterId,
    required String reviewId,
    required String reason,
  }) async {
    final trimmed = reason.trim();
    if (trimmed.length < 3 || trimmed.length > 1000) {
      throw const ModerationFailure(code: ModerationFailureCode.invalidReason);
    }

    try {
      // RLS de `reports` es solo inserción (sin .select()).
      await _client.from('reports').insert(<String, dynamic>{
        'reporter_id': reporterId,
        'review_id': reviewId,
        'reason': trimmed,
      });
    } catch (error) {
      throw mapModerationException(error);
    }
  }

  @override
  Future<void> reportProfile({
    required String reporterId,
    required String profileId,
    required String reason,
  }) async {
    if (reporterId == profileId) {
      throw const ModerationFailure(
        code: ModerationFailureCode.cannotReportOwnContent,
      );
    }
    final trimmed = reason.trim();
    if (trimmed.length < 3 || trimmed.length > 1000) {
      throw const ModerationFailure(code: ModerationFailureCode.invalidReason);
    }

    try {
      await _client.from('reports').insert(<String, dynamic>{
        'reporter_id': reporterId,
        'profile_id': profileId,
        'reason': trimmed,
      });
    } catch (error) {
      throw mapModerationException(error);
    }
  }

  @override
  Future<List<BlockedUser>> getBlockedUsers({required String blockerId}) async {
    try {
      final rows = await _client
          .from('blocks')
          .select(
            'blocked_id, blocked_username, blocked_display_name, created_at',
          )
          .eq('blocker_id', blockerId)
          .order('created_at', ascending: false);

      return (rows as List)
          .map(
            (dynamic row) => BlockedUser.fromSupabaseMap(
              Map<String, dynamic>.from(row as Map),
            ),
          )
          .toList(growable: false);
    } catch (error) {
      throw mapModerationException(error);
    }
  }

  @override
  Future<void> blockUser({
    required String blockerId,
    required String blockedId,
  }) async {
    if (blockerId == blockedId) {
      throw const ModerationFailure(
        code: ModerationFailureCode.cannotBlockSelf,
      );
    }

    try {
      await _client.from('blocks').upsert(
        <String, dynamic>{
          'blocker_id': blockerId,
          'blocked_id': blockedId,
        },
        onConflict: 'blocker_id,blocked_id',
        ignoreDuplicates: true,
      );
    } catch (error) {
      throw mapModerationException(error);
    }
  }

  @override
  Future<void> unblockUser({
    required String blockerId,
    required String blockedId,
  }) async {
    try {
      await _client
          .from('blocks')
          .delete()
          .eq('blocker_id', blockerId)
          .eq('blocked_id', blockedId);
    } catch (error) {
      throw mapModerationException(error);
    }
  }
}

AppFailure mapModerationException(Object error) {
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
    if (code == '23505' ||
        msg.contains('reports_unique_review_per_reporter') ||
        msg.contains('reports_unique_profile_per_reporter')) {
      return ModerationFailure(
        code: ModerationFailureCode.alreadyReported,
        message: error.message,
        cause: error,
      );
    }
    if (msg.contains('cannot_report_own_review') ||
        msg.contains('reports_no_self_profile')) {
      return ModerationFailure(
        code: ModerationFailureCode.cannotReportOwnContent,
        message: error.message,
        cause: error,
      );
    }
    if (msg.contains('blocks_no_self_block')) {
      return ModerationFailure(
        code: ModerationFailureCode.cannotBlockSelf,
        message: error.message,
        cause: error,
      );
    }
    if (msg.contains('reports_reason_length')) {
      return ModerationFailure(
        code: ModerationFailureCode.invalidReason,
        message: error.message,
        cause: error,
      );
    }
  }
  return ModerationFailure(
    code: ModerationFailureCode.unknown,
    message: error.toString(),
    cause: error,
  );
}
