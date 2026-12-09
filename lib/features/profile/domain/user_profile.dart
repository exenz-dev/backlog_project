import 'package:flutter/foundation.dart';

@immutable
class UserProfile {
  const UserProfile({
    required this.id,
    required this.username,
    required this.displayName,
    this.avatarUrl,
    this.theme,
    this.createdAt,
    this.updatedAt,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as String,
      username: map['username'] as String,
      displayName: (map['display_name'] as String?) ?? '',
      avatarUrl: map['avatar_url'] as String?,
      theme: map['theme'] as String?,
      createdAt: _parseDate(map['created_at']),
      updatedAt: _parseDate(map['updated_at']),
    );
  }

  final String id;
  final String username;
  final String displayName;
  final String? avatarUrl;
  final String? theme;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get effectiveDisplayName {
    final trimmed = displayName.trim();
    return trimmed.isNotEmpty ? trimmed : username;
  }

  String get initial {
    final source = effectiveDisplayName.trim();
    if (source.isEmpty) {
      return '?';
    }
    return source.substring(0, 1).toUpperCase();
  }

  UserProfile copyWith({
    String? username,
    String? displayName,
    String? avatarUrl,
    bool clearAvatarUrl = false,
    String? theme,
    bool clearTheme = false,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatarUrl: clearAvatarUrl ? null : (avatarUrl ?? this.avatarUrl),
      theme: clearTheme ? null : (theme ?? this.theme),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
