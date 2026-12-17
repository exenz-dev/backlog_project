import 'package:flutter/foundation.dart';

@immutable
class BlockedUser {
  const BlockedUser({
    required this.blockedId,
    required this.username,
    required this.displayName,
    required this.blockedAt,
  });

  factory BlockedUser.fromSupabaseMap(Map<String, dynamic> map) {
    final createdAtStr = map['created_at'] as String?;
    return BlockedUser(
      blockedId: map['blocked_id'] as String,
      username: (map['blocked_username'] as String?)?.trim() ?? '',
      displayName: (map['blocked_display_name'] as String?)?.trim() ?? '',
      blockedAt:
          (createdAtStr != null ? DateTime.tryParse(createdAtStr) : null) ??
          DateTime.now().toUtc(),
    );
  }

  final String blockedId;
  final String username;
  final String displayName;
  final DateTime blockedAt;

  String get effectiveName => displayName.isNotEmpty ? displayName : username;

  String get initial {
    final source = effectiveName.trim();
    if (source.isEmpty) {
      return '?';
    }
    return source.substring(0, 1).toUpperCase();
  }
}
