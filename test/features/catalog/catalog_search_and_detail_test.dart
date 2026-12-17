import 'package:backlog_project/app.dart';
import 'package:backlog_project/core/config/supabase_provider.dart';
import 'package:backlog_project/core/errors/app_failure.dart';
import 'package:backlog_project/features/catalog/domain/catalog_repository.dart';
import 'package:backlog_project/features/catalog/domain/catalog_search_result.dart';
import 'package:backlog_project/features/catalog/domain/content_filters.dart';
import 'package:backlog_project/features/catalog/domain/game.dart';
import 'package:backlog_project/features/catalog/domain/platform_filter.dart';
import 'package:backlog_project/features/catalog/presentation/catalog_providers.dart';
import 'package:backlog_project/features/settings/presentation/theme_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeCatalogRepository implements CatalogRepository {
  _FakeCatalogRepository(this.games, {this.pageSize = 20});

  final List<Game> games;
  final int pageSize;
  Set<CatalogPlatformFilter> lastPlatforms = const <CatalogPlatformFilter>{};
  CatalogContentFilters lastContentFilters = CatalogContentFilters.defaults;
  String lastQuery = '';
  int lastOffset = 0;
  AppFailure? nextError;

  @override
  Future<CatalogSearchResult> searchGames({
    required String query,
    Set<CatalogPlatformFilter> platforms = const <CatalogPlatformFilter>{},
    CatalogContentFilters contentFilters = CatalogContentFilters.defaults,
    int limit = 20,
    int offset = 0,
  }) async {
    lastQuery = query;
    lastPlatforms = platforms;
    lastContentFilters = contentFilters;
    lastOffset = offset;
    if (nextError != null) {
      throw nextError!;
    }
    final normalized = query.trim().toLowerCase();
    final filtered = deduplicateGamesById(
      games.where((Game game) {
        if (normalized.isEmpty) {
          return true;
        }
        return game.title.toLowerCase().contains(normalized);
      }),
    );

    final effectiveLimit = pageSize < limit ? pageSize : limit;
    final start = offset.clamp(0, filtered.length);
    final end = (start + effectiveLimit).clamp(0, filtered.length);
    final slice = filtered.sublist(start, end);

    return CatalogSearchResult(
      games: slice,
      hasMore: end < filtered.length,
      nextOffset: end,
    );
  }

  @override
  Future<Game> getGameById(int igdbId, {bool forceRefresh = false}) async {
    if (nextError != null) {
      throw nextError!;
    }
    return games.firstWhere(
      (Game g) => g.igdbId == igdbId,
      orElse: () =>
          throw const CatalogFailure(code: CatalogFailureCode.notFound),
    );
  }
}

void main() {
  final eldenRing = Game(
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

  final bloodborne = Game(
    igdbId: 7334,
    title: 'Bloodborne',
    summary: 'RPG de acción gótico en Yharnam.',
    platforms: const <GamePlatform>[
      GamePlatform(id: 48, name: 'PlayStation 4', abbreviation: 'PS4'),
    ],
    genres: const <String>['Role-playing (RPG)'],
    developer: 'FromSoftware',
    releaseDate: DateTime(2015, 3, 24),
  );

  testWidgets(
    'searches without account, applies filters, deduplicates multiplatform games and opens detail (RF-17 a RF-19)',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();
      final catalogRepo = _FakeCatalogRepository(<Game>[
        eldenRing,
        eldenRing, // Duplicado intencionado para verificar RF-18.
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

      // Un juego multiplataforma aparece exactamente una vez + contador visible.
      expect(
        find.byKey(const ValueKey<String>('game-card-119133')),
        findsOneWidget,
      );
      expect(find.text('1 resultado'), findsOneWidget);

      // Activar filtro PlayStation y luego limpiar filtros con el botón rápido.
      await tester.tap(
        find.byKey(const ValueKey<String>('platform-chip-playstation')),
      );
      await tester.pumpAndSettle();
      expect(
        catalogRepo.lastPlatforms,
        contains(CatalogPlatformFilter.playStation),
      );
      expect(
        find.byKey(const ValueKey<String>('bar-clear-filters-button')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('bar-clear-filters-button')),
      );
      await tester.pumpAndSettle();
      expect(catalogRepo.lastPlatforms, isEmpty);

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

  testWidgets(
    'shows recent searches on search bar tap, supports selection, deletion, sorting and load more',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();
      final catalogRepo = _FakeCatalogRepository(
        <Game>[eldenRing, bloodborne],
        pageSize: 1,
      );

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

      // Realizar una búsqueda inicial para guardar en historial.
      final searchField = find.byKey(
        const ValueKey<String>('catalog-search-field'),
      );
      await tester.enterText(searchField, 'Elden');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      // Pulsar la barra de búsqueda muestra las búsquedas previas.
      await tester.tap(searchField);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('recent-searches-list')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('recent-search-item-Elden')),
        findsOneWidget,
      );

      // Si el usuario empieza a escribir otro título, las búsquedas previas se ocultan.
      await tester.enterText(searchField, 'Blood');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(
        find.byKey(const ValueKey<String>('recent-searches-list')),
        findsNothing,
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      // Al volver a pulsar la barra aparecen ambas búsquedas; elegir "Elden" la busca.
      await tester.tap(searchField);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('recent-search-item-Elden')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('recent-searches-list')),
        findsNothing,
      );
      expect(find.text('Elden Ring'), findsOneWidget);

      // Borrar historial completo desde el botón.
      await tester.tap(searchField);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('clear-search-history-button')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('recent-searches-list')),
        findsNothing,
      );

      // Probar paginación ("Cargar más") y ordenación A–Z.
      await tester.tap(find.byKey(const ValueKey<String>('catalog-search-clear')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('platform-chip-playstation')),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 resultado'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('catalog-load-more-button')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('catalog-load-more-button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('2 resultados'), findsOneWidget);
      expect(find.text('Elden Ring'), findsOneWidget);
      expect(find.text('Bloodborne'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey<String>('catalog-sort-button')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('sort-option-titleAsc')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Alfabético (A–Z)'), findsOneWidget);
    },
  );

  testWidgets('handles empty results, IGDB outage and offline state (CU-02)', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final preferences = await SharedPreferences.getInstance();
    final catalogRepo = _FakeCatalogRepository(<Game>[eldenRing]);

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

  testWidgets(
    'toggles DLCs, Mods & Fan games content filters, persists across restarts and resets cleanly',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();
      final catalogRepo = _FakeCatalogRepository(<Game>[eldenRing, bloodborne]);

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

      // Buscar primero con filtros por defecto: DLCs ON, Mods OFF, Fan games OFF.
      await tester.enterText(
        find.byKey(const ValueKey<String>('catalog-search-field')),
        'Elden',
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(catalogRepo.lastContentFilters, CatalogContentFilters.defaults);

      // Abrir hoja inferior de filtros.
      await tester.tap(
        find.byKey(const ValueKey<String>('catalog-filters-button')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('catalog-filters-sheet')),
        findsOneWidget,
      );

      // Desactivar DLCs, activar Mods y activar Fan games.
      await tester.tap(find.byKey(const ValueKey<String>('filter-switch-dlcs')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('filter-switch-mods')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('filter-switch-fangames')),
      );
      await tester.pumpAndSettle();

      expect(
        catalogRepo.lastContentFilters,
        const CatalogContentFilters(
          includeDlcs: false,
          includeMods: true,
          includeFangames: true,
        ),
      );

      // Simular reinicio en frío de la app comprobando que SharedPreferences persiste la elección.
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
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

      // El botón de filtros muestra el badge con 3 cambios respecto a los valores por defecto.
      expect(find.text('3'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('catalog-filters-button')),
      );
      await tester.pumpAndSettle();

      // Restablecer vuelve a los valores por defecto.
      await tester.tap(
        find.byKey(const ValueKey<String>('catalog-filters-reset-button')),
      );
      await tester.pumpAndSettle();

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey<String>('catalog-search-field')),
        'Elden',
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(catalogRepo.lastContentFilters, CatalogContentFilters.defaults);
    },
  );
}
