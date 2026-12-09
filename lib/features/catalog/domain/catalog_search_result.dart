import 'package:flutter/foundation.dart';

import 'game.dart';

@immutable
class CatalogSearchResult {
  const CatalogSearchResult({
    required this.games,
    this.isStaleCache = false,
  });

  final List<Game> games;
  final bool isStaleCache;
}
