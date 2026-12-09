import 'package:backlog_project/features/catalog/domain/game.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Game model and deduplication (RF-18)', () {
    test('parses game fields from Supabase/IGDB normalized map', () {
      final game = Game.fromMap(<String, dynamic>{
        'igdb_id': 119133,
        'title': 'Elden Ring',
        'cover_url': 'https://images.igdb.com/igdb/image/upload/t_cover_big/co4jni.jpg',
        'summary': 'Un RPG de acción en las Tierras Intermedias.',
        'platforms': <Map<String, dynamic>>[
          <String, dynamic>{'id': 6, 'name': 'PC (Microsoft Windows)', 'abbreviation': 'PC'},
          <String, dynamic>{'id': 167, 'name': 'PlayStation 5', 'abbreviation': 'PS5'},
          <String, dynamic>{'id': 169, 'name': 'Xbox Series X|S', 'abbreviation': 'XBSX'},
        ],
        'genres': <String>['Role-playing (RPG)', 'Adventure'],
        'developer': 'FromSoftware',
        'release_date': '2022-02-25',
      });

      expect(game.igdbId, 119133);
      expect(game.title, 'Elden Ring');
      expect(game.platforms.length, 3);
      expect(game.platforms.first.displayLabel, 'PC');
      expect(game.genres, containsAll(<String>['Role-playing (RPG)', 'Adventure']));
      expect(game.developer, 'FromSoftware');
      expect(game.releaseYear, 2022);
    });

    test('deduplicateGamesById keeps a multiplatform game only once', () {
      const gameA = Game(
        igdbId: 1942,
        title: 'The Witcher 3: Wild Hunt',
        platforms: <GamePlatform>[
          GamePlatform(id: 6, name: 'PC (Microsoft Windows)', abbreviation: 'PC'),
          GamePlatform(id: 130, name: 'Nintendo Switch', abbreviation: 'Switch'),
        ],
      );
      const gameADuplicate = Game(
        igdbId: 1942,
        title: 'The Witcher 3: Wild Hunt',
      );
      const gameB = Game(igdbId: 119133, title: 'Elden Ring');

      final deduplicated = deduplicateGamesById(<Game>[
        gameA,
        gameADuplicate,
        gameB,
      ]);

      expect(deduplicated.length, 2);
      expect(deduplicated.map((Game g) => g.igdbId), equals(<int>[1942, 119133]));
    });
  });
}
