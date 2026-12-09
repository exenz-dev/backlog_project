import 'game.dart';

enum CatalogSortOption {
  relevance,
  newestFirst,
  oldestFirst,
  titleAsc,
}

List<Game> sortCatalogGames(List<Game> games, CatalogSortOption option) {
  if (option == CatalogSortOption.relevance || games.length <= 1) {
    return games;
  }

  final copy = List<Game>.of(games);
  switch (option) {
    case CatalogSortOption.relevance:
      return games;
    case CatalogSortOption.newestFirst:
      copy.sort((Game a, Game b) {
        final dateA = a.releaseDate;
        final dateB = b.releaseDate;
        if (dateA == null && dateB == null) {
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        }
        if (dateA == null) {
          return 1;
        }
        if (dateB == null) {
          return -1;
        }
        return dateB.compareTo(dateA);
      });
    case CatalogSortOption.oldestFirst:
      copy.sort((Game a, Game b) {
        final dateA = a.releaseDate;
        final dateB = b.releaseDate;
        if (dateA == null && dateB == null) {
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        }
        if (dateA == null) {
          return 1;
        }
        if (dateB == null) {
          return -1;
        }
        return dateA.compareTo(dateB);
      });
    case CatalogSortOption.titleAsc:
      copy.sort(
        (Game a, Game b) =>
            a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
  }
  return List<Game>.unmodifiable(copy);
}
