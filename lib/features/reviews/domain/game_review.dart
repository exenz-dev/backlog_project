import 'package:flutter/foundation.dart';

/// Reseña pública de un usuario sobre un videojuego (RF-11 a RF-15).
@immutable
class GameReview {
  const GameReview({
    required this.id,
    required this.userId,
    required this.gameId,
    required this.rating,
    required this.body,
    required this.hasSpoilers,
    required this.authorUsername,
    required this.authorDisplayName,
    this.authorAvatarUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory GameReview.fromSupabaseMap(Map<String, dynamic> map) {
    final rawProfile = map['profiles'];
    final profileMap = rawProfile is Map<String, dynamic>
        ? rawProfile
        : rawProfile is Map
            ? Map<String, dynamic>.from(rawProfile)
            : const <String, dynamic>{};

    final createdAt = _parseDate(map['created_at']) ?? DateTime.now().toUtc();
    final updatedAt = _parseDate(map['updated_at']) ?? createdAt;

    return GameReview(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      gameId: _parseInt(map['game_id']),
      rating: _parseDouble(map['rating']),
      body: (map['body'] as String?)?.trim() ?? '',
      hasSpoilers: map['has_spoilers'] == true,
      authorUsername: (profileMap['username'] as String?)?.trim() ?? '',
      authorDisplayName: (profileMap['display_name'] as String?)?.trim() ?? '',
      authorAvatarUrl: profileMap['avatar_url'] as String?,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  static const int maxBodyLength = 5000;

  final String id;
  final String userId;
  final int gameId;
  final double rating;
  final String body;
  final bool hasSpoilers;
  final String authorUsername;
  final String authorDisplayName;
  final String? authorAvatarUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get effectiveAuthorName =>
      authorDisplayName.isNotEmpty ? authorDisplayName : authorUsername;

  String get authorInitial {
    final source = effectiveAuthorName.trim();
    if (source.isEmpty) {
      return '?';
    }
    return source.substring(0, 1).toUpperCase();
  }

  bool get isEdited => updatedAt.difference(createdAt).inSeconds.abs() >= 2;

  static bool isValidRating(double value) {
    if (value < 1.0 || value > 5.0) {
      return false;
    }
    final doubled = value * 2;
    return (doubled - doubled.round()).abs() < 0.001;
  }

  GameReview copyWith({
    double? rating,
    String? body,
    bool? hasSpoilers,
    DateTime? updatedAt,
  }) {
    return GameReview(
      id: id,
      userId: userId,
      gameId: gameId,
      rating: rating ?? this.rating,
      body: body ?? this.body,
      hasSpoilers: hasSpoilers ?? this.hasSpoilers,
      authorUsername: authorUsername,
      authorDisplayName: authorDisplayName,
      authorAvatarUrl: authorAvatarUrl,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Agregado de reseñas y nota media con un decimal (RF-19).
@immutable
class GameReviewsSummary {
  const GameReviewsSummary({required this.reviews});

  final List<GameReview> reviews;

  int get count => reviews.length;

  double? get averageRating {
    if (reviews.isEmpty) {
      return null;
    }
    final sum = reviews.fold<double>(
      0.0,
      (double acc, GameReview r) => acc + r.rating,
    );
    return sum / reviews.length;
  }

  GameReview? reviewByUser(String? userId) {
    if (userId == null) {
      return null;
    }
    for (final review in reviews) {
      if (review.userId == userId) {
        return review;
      }
    }
    return null;
  }
}

int _parseInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  if (value is String) {
    return int.tryParse(value) ?? 0;
  }
  return 0;
}

double _parseDouble(Object? value) {
  if (value is double) {
    return value;
  }
  if (value is num) {
    return value.toDouble();
  }
  if (value is String) {
    return double.tryParse(value) ?? 1.0;
  }
  return 1.0;
}

DateTime? _parseDate(Object? value) {
  if (value is String && value.isNotEmpty) {
    return DateTime.tryParse(value);
  }
  return null;
}
