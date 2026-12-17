import 'package:flutter/foundation.dart';

import 'list_kind.dart';

@immutable
class ListGameEntry {
  const ListGameEntry({
    required this.listId,
    required this.gameId,
    required this.title,
    this.coverUrl,
    this.developer,
    this.releaseDate,
    required this.addedAt,
    this.position = 0,
  });

  factory ListGameEntry.fromSupabaseMap(Map<String, dynamic> map) {
    final rawGame = map['games'];
    final gameMap = rawGame is Map<String, dynamic>
        ? rawGame
        : rawGame is Map
            ? Map<String, dynamic>.from(rawGame)
            : const <String, dynamic>{};

    return ListGameEntry(
      listId: map['list_id'] as String,
      gameId: _parseInt(map['game_id']),
      title: (gameMap['title'] as String?)?.trim().isNotEmpty == true
          ? (gameMap['title'] as String).trim()
          : '#${_parseInt(map['game_id'])}',
      coverUrl: gameMap['cover_url'] as String?,
      developer: gameMap['developer'] as String?,
      releaseDate: _parseDate(gameMap['release_date']),
      addedAt: _parseDate(map['added_at']) ?? DateTime.now().toUtc(),
      position: _parseInt(map['position']),
    );
  }

  factory ListGameEntry.fromJson(Map<String, dynamic> json) {
    return ListGameEntry(
      listId: json['list_id'] as String,
      gameId: _parseInt(json['game_id']),
      title: (json['title'] as String?) ?? '',
      coverUrl: json['cover_url'] as String?,
      developer: json['developer'] as String?,
      releaseDate: _parseDate(json['release_date']),
      addedAt: _parseDate(json['added_at']) ?? DateTime.now().toUtc(),
      position: _parseInt(json['position']),
    );
  }

  final String listId;
  final int gameId;
  final String title;
  final String? coverUrl;
  final String? developer;
  final DateTime? releaseDate;
  final DateTime addedAt;
  final int position;

  int? get releaseYear => releaseDate?.year;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'list_id': listId,
      'game_id': gameId,
      'title': title,
      'cover_url': coverUrl,
      'developer': developer,
      'release_date': releaseDate?.toIso8601String(),
      'added_at': addedAt.toIso8601String(),
      'position': position,
    };
  }

  ListGameEntry copyWith({
    String? listId,
    int? gameId,
    String? title,
    String? coverUrl,
    String? developer,
    DateTime? releaseDate,
    DateTime? addedAt,
    int? position,
  }) {
    return ListGameEntry(
      listId: listId ?? this.listId,
      gameId: gameId ?? this.gameId,
      title: title ?? this.title,
      coverUrl: coverUrl ?? this.coverUrl,
      developer: developer ?? this.developer,
      releaseDate: releaseDate ?? this.releaseDate,
      addedAt: addedAt ?? this.addedAt,
      position: position ?? this.position,
    );
  }
}

@immutable
class UserGameList {
  const UserGameList({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.kind,
    this.isPublic = false,
    this.position = 0,
    this.entries = const <ListGameEntry>[],
    this.createdAt,
    this.updatedAt,
  });

  factory UserGameList.fromSupabaseMap(
    Map<String, dynamic> map, {
    List<ListGameEntry> entries = const <ListGameEntry>[],
  }) {
    return UserGameList(
      id: map['id'] as String,
      ownerId: map['owner_id'] as String,
      name: (map['name'] as String?)?.trim() ?? '',
      kind: GameListKind.fromApiKey(map['kind'] as String?),
      isPublic: map['is_public'] == true,
      position: _parseInt(map['position']),
      entries: List<ListGameEntry>.unmodifiable(entries),
      createdAt: _parseDate(map['created_at']),
      updatedAt: _parseDate(map['updated_at']),
    );
  }

  factory UserGameList.fromJson(Map<String, dynamic> json) {
    final rawEntries = json['entries'];
    final parsedEntries = <ListGameEntry>[];
    if (rawEntries is List) {
      for (final item in rawEntries) {
        if (item is Map<String, dynamic>) {
          parsedEntries.add(ListGameEntry.fromJson(item));
        } else if (item is Map) {
          parsedEntries.add(
            ListGameEntry.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return UserGameList(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      name: (json['name'] as String?) ?? '',
      kind: GameListKind.fromApiKey(json['kind'] as String?),
      isPublic: json['is_public'] == true,
      position: _parseInt(json['position']),
      entries: List<ListGameEntry>.unmodifiable(parsedEntries),
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
    );
  }

  final String id;
  final String ownerId;
  final String name;
  final GameListKind kind;
  final bool isPublic;
  final int position;
  final List<ListGameEntry> entries;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isFixed => kind.isFixed;
  bool get isExclusive => kind.isExclusive;

  bool containsGame(int gameId) =>
      entries.any((ListGameEntry entry) => entry.gameId == gameId);

  List<String> get previewCoverUrls => entries
      .map((ListGameEntry e) => e.coverUrl?.trim() ?? '')
      .where((String url) => url.isNotEmpty)
      .take(4)
      .toList(growable: false);

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'owner_id': ownerId,
      'name': name,
      'kind': kind.apiKey,
      'is_public': isPublic,
      'position': position,
      'entries': entries.map((ListGameEntry e) => e.toJson()).toList(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  UserGameList copyWith({
    String? name,
    bool? isPublic,
    int? position,
    List<ListGameEntry>? entries,
    DateTime? updatedAt,
  }) {
    return UserGameList(
      id: id,
      ownerId: ownerId,
      name: name ?? this.name,
      kind: kind,
      isPublic: isPublic ?? this.isPublic,
      position: position ?? this.position,
      entries: entries != null
          ? List<ListGameEntry>.unmodifiable(entries)
          : this.entries,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

@immutable
class LibrarySnapshot {
  const LibrarySnapshot({
    required this.lists,
    this.isFromOfflineCache = false,
    this.cachedAt,
  });

  final List<UserGameList> lists;
  final bool isFromOfflineCache;
  final DateTime? cachedAt;

  UserGameList? findById(String listId) {
    for (final list in lists) {
      if (list.id == listId) {
        return list;
      }
    }
    return null;
  }

  LibrarySnapshot copyWith({
    List<UserGameList>? lists,
    bool? isFromOfflineCache,
    DateTime? cachedAt,
  }) {
    return LibrarySnapshot(
      lists: lists != null ? List<UserGameList>.unmodifiable(lists) : this.lists,
      isFromOfflineCache: isFromOfflineCache ?? this.isFromOfflineCache,
      cachedAt: cachedAt ?? this.cachedAt,
    );
  }
}

@immutable
class ExclusiveMoveResult {
  const ExclusiveMoveResult({
    required this.targetListId,
    required this.targetKind,
    this.previousListId,
    this.previousKind,
  });

  final String? previousListId;
  final GameListKind? previousKind;
  final String targetListId;
  final GameListKind targetKind;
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

DateTime? _parseDate(Object? value) {
  if (value is String && value.isNotEmpty) {
    return DateTime.tryParse(value);
  }
  return null;
}
