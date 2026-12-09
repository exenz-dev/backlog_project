import 'package:flutter/foundation.dart';

import 'game.dart';

@immutable
class CatalogSearchResult {
  const CatalogSearchResult({
    required this.games,
    this.isStaleCache = false,
    this.hasMore = false,
    this.nextOffset = 0,
  });

  final List<Game> games;
  final bool isStaleCache;
  final bool hasMore;
  final int nextOffset;
}
