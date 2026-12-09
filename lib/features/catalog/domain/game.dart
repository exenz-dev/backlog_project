import 'package:flutter/foundation.dart';

@immutable
class GamePlatform {
  const GamePlatform({
    required this.id,
    required this.name,
    this.abbreviation,
  });

  factory GamePlatform.fromMap(Map<String, dynamic> map) {
    return GamePlatform(
      id: (map['id'] as num?)?.toInt() ?? 0,
      name: (map['name'] as String?)?.trim() ?? '',
      abbreviation: (map['abbreviation'] as String?)?.trim(),
    );
  }

  final int id;
  final String name;
  final String? abbreviation;

  String get displayLabel {
    final abbr = abbreviation;
    if (abbr != null && abbr.isNotEmpty) {
      return abbr;
    }
    return name;
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is GamePlatform && other.id == id && other.name == name;
  }

  @override
  int get hashCode => Object.hash(id, name);
}

@immutable
class Game {
  const Game({
    required this.igdbId,
    required this.title,
    this.coverUrl,
    this.summary = '',
    this.platforms = const <GamePlatform>[],
    this.genres = const <String>[],
    this.developer,
    this.releaseDate,
    this.averageRating,
    this.reviewsCount = 0,
    this.cachedAt,
  });

  factory Game.fromMap(Map<String, dynamic> map) {
    final rawPlatforms = map['platforms'];
    final parsedPlatforms = <GamePlatform>[];
    if (rawPlatforms is List) {
      for (final item in rawPlatforms) {
        if (item is Map<String, dynamic>) {
          final parsed = GamePlatform.fromMap(item);
          if (parsed.name.isNotEmpty) {
            parsedPlatforms.add(parsed);
          }
        } else if (item is Map) {
          final parsed = GamePlatform.fromMap(Map<String, dynamic>.from(item));
          if (parsed.name.isNotEmpty) {
            parsedPlatforms.add(parsed);
          }
        } else if (item is String && item.trim().isNotEmpty) {
          parsedPlatforms.add(GamePlatform(id: 0, name: item.trim()));
        }
      }
    }

    final rawGenres = map['genres'];
    final parsedGenres = <String>[];
    if (rawGenres is List) {
      for (final item in rawGenres) {
        if (item is String && item.trim().isNotEmpty) {
          parsedGenres.add(item.trim());
        }
      }
    }

    final rawRating = map['average_rating'];
    final parsedRating = rawRating is num ? rawRating.toDouble() : null;

    return Game(
      igdbId: (map['igdb_id'] as num).toInt(),
      title: (map['title'] as String?)?.trim() ?? '',
      coverUrl: (map['cover_url'] as String?)?.trim(),
      summary: (map['summary'] as String?)?.trim() ?? '',
      platforms: List<GamePlatform>.unmodifiable(parsedPlatforms),
      genres: List<String>.unmodifiable(parsedGenres),
      developer: (map['developer'] as String?)?.trim(),
      releaseDate: _parseDate(map['release_date']),
      averageRating: parsedRating,
      reviewsCount: (map['reviews_count'] as num?)?.toInt() ?? 0,
      cachedAt: _parseDate(map['cached_at']),
    );
  }

  final int igdbId;
  final String title;
  final String? coverUrl;
  final String summary;
  final List<GamePlatform> platforms;
  final List<String> genres;
  final String? developer;
  final DateTime? releaseDate;
  final double? averageRating;
  final int reviewsCount;
  final DateTime? cachedAt;

  int? get releaseYear => releaseDate?.year;

  static DateTime? _parseDate(Object? value) {
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}

/// Garantiza en cliente que un juego presente en varias plataformas aparezca
/// una sola vez (RF-18), preservando el orden recibido.
List<Game> deduplicateGamesById(Iterable<Game> games) {
  final seen = <int>{};
  final unique = <Game>[];
  for (final game in games) {
    if (seen.add(game.igdbId)) {
      unique.add(game);
    }
  }
  return List<Game>.unmodifiable(unique);
}
