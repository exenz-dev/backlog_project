import 'package:backlog_project/app.dart';
import 'package:backlog_project/core/config/supabase_provider.dart';
import 'package:backlog_project/core/errors/app_failure.dart';
import 'package:backlog_project/features/catalog/domain/catalog_repository.dart';
import 'package:backlog_project/features/catalog/domain/catalog_search_result.dart';
import 'package:backlog_project/features/catalog/domain/game.dart';
import 'package:backlog_project/features/catalog/domain/platform_filter.dart';
import 'package:backlog_project/features/catalog/presentation/catalog_providers.dart';
import 'package:backlog_project/features/settings/presentation/theme_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeCatalogRepository implements CatalogRepository {
  _FakeCatalogRepository(this.games);

  final List<Game> games;
  Set<CatalogPlatformFilter> lastPlatforms = const <CatalogPlatformFilter>{};
  String lastQuery = '';
  AppFailure? nextError;

  @override
  Future<CatalogSearchResult> searchGames({
    required String query,
    Set<CatalogPlatformFilter> platforms = const <CatalogPlatformFilter>{},
    int limit = 20,
  }) async {
    lastQuery = query;
    lastPlatforms = platforms;
    if (nextError != null) {
      throw nextError!;
    }
    final normalized = query.trim().toLowerCase();
    final filtered = games.where((Game game) {
      if (normalized.isEmpty) {
        return true;
      }
      return game.title.toLowerCase().contains(normalized);
    });
    return CatalogSearchResult(games: deduplicateGamesById(filtered));
  }

  @override
  Future<Game> getGameById(int igdbId, {bool forceRefresh = false}) async {
    if (nextError != null) {
      throw nextError!;
    }
    return games.firstWhere(
      (Game g) => g.igdbId == igdbId,
      orElse: () => throw const CatalogFailure(code: CatalogFailureCode.notFound),
    );
  }
}

void main() {
  final sampleGame = Game(
    igdbId: 119133,
    title: 'Elden Ring',
    summary: 'Un RPG de acción en un vasto mundo abierto.',
    platforms: const <GamePlatform>[
      GamePlatform(id: 6, name: 'PC (Microsoft Windows)', abbreviation: 'PC'),
      GamePlatform(id: 167, name: 'PlayStation 5', abbreviation: 'PS5'),
      GamePlatform(id: 169, name: 'Xbox Series X|S', abbreviation: 'XBSX'),
    ],
    genres: const <String>['Role-playing (RPG)', 'Adventure'],
    developer: 'FromSoftware',
    releaseDate: DateTime(2022, 2, 25),
  );

  testWidgets(
    'searches without account, applies platform filters, deduplicates multiplatform games and opens detail (RF-17 a RF-19)',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();
      final catalogRepo = _FakeCatalogRepository(<Game>[
        sampleGame,
        sampleGame, // Duplicado intencionado para verificar RF-18.
      ]);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            supabaseStatusProvider.overrideWithValue(
              const SupabaseStatus.configured(),
            ),
            catalogRepositoryProvider.overrideWithValue(catalogRepo),
          ],
          child: const BacklogApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Ir a pestaña Buscar sin iniciar sesión.
      await tester.tap(find.text('Buscar'));
      await tester.pumpAndSettle();

      // Atribución a IGDB.com visible.
      expect(
        find.text('Datos de videojuegos proporcionados por IGDB.com'),
        findsOneWidget,
      );

      // Los 4 filtros principales están presentes.
      expect(find.text('PC'), findsOneWidget);
      expect(find.text('PlayStation'), findsOneWidget);
      expect(find.text('Xbox'), findsOneWidget);
      expect(find.text('Nintendo Switch'), findsOneWidget);

      // Escribir búsqueda y enviar.
      await tester.enterText(
        find.byKey(const ValueKey<String>('catalog-search-field')),
        'Elden',
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      // Un juego multiplataforma aparece exactamente una vez.
      expect(find.byKey(const ValueKey<String>('game-card-119133')), findsOneWidget);
      expect(find.text('Elden Ring'), findsOneWidget);

      // Activar filtro PlayStation.
      await tester.tap(find.byKey(const ValueKey<String>('platform-chip-playstation')));
      await tester.pumpAndSettle();
      expect(
        catalogRepo.lastPlatforms,
        contains(CatalogPlatformFilter.playStation),
      );

      // Abrir ficha del juego.
      await tester.tap(find.byKey(const ValueKey<String>('game-card-119133')));
      await tester.pumpAndSettle();

      // Verificar todos los campos de RF-19 en la ficha.
      expect(find.text('FromSoftware'), findsOneWidget);
      expect(find.text('25 de febrero de 2022'), findsOneWidget);
      expect(find.text('PlayStation 5'), findsOneWidget);
      expect(find.text('Role-playing (RPG)'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pumpAndSettle();

      expect(
        find.text('Un RPG de acción en un vasto mundo abierto.'),
        findsOneWidget,
      );
      expect(find.text('Nota media y reseñas'), findsOneWidget);
      expect(find.text('Sin valoraciones todavía'), findsOneWidget);
    },
  );

  testWidgets('handles empty results, IGDB outage and offline state (CU-02)', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final catalogRepo = _FakeCatalogRepository(<Game>[sampleGame]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          supabaseStatusProvider.overrideWithValue(
            const SupabaseStatus.configured(),
          ),
          catalogRepositoryProvider.overrideWithValue(catalogRepo),
        ],
        child: const BacklogApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Buscar'));
    await tester.pumpAndSettle();

    // 1. Sin resultados.
    await tester.enterText(
      find.byKey(const ValueKey<String>('catalog-search-field')),
      'JuegoInexistenteXYZ',
    );
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('No se han encontrado videojuegos'), findsOneWidget);

    // 2. IGDB caída.
    catalogRepo.nextError = const CatalogFailure(
      code: CatalogFailureCode.serviceUnavailable,
    );
    await tester.tap(find.byKey(const ValueKey<String>('platform-chip-pc')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'IGDB no está disponible en este momento. Inténtalo de nuevo más tarde.',
      ),
      findsOneWidget,
    );
    expect(find.text('Reintentar'), findsOneWidget);

    // 3. Sin conexión.
    catalogRepo.nextError = const NetworkFailure(message: 'offline');
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Sin conexión a internet'), findsOneWidget);
  });
}
