import 'package:backlog_project/app.dart';
import 'package:backlog_project/core/auth/auth_session.dart';
import 'package:backlog_project/core/config/shared_preferences_provider.dart';
import 'package:backlog_project/core/config/supabase_provider.dart';
import 'package:backlog_project/core/lists/lists_ports.dart';
import 'package:backlog_project/core/reviews/reviews_ports.dart';
import 'package:backlog_project/features/catalog/domain/catalog_repository.dart';
import 'package:backlog_project/features/catalog/domain/catalog_search_result.dart';
import 'package:backlog_project/features/catalog/domain/content_filters.dart';
import 'package:backlog_project/features/catalog/domain/game.dart';
import 'package:backlog_project/features/catalog/domain/platform_filter.dart';
import 'package:backlog_project/features/catalog/presentation/catalog_providers.dart';
import 'package:backlog_project/features/profile/domain/avatar_file.dart';
import 'package:backlog_project/features/profile/domain/profile_repository.dart';
import 'package:backlog_project/features/profile/domain/user_profile.dart';
import 'package:backlog_project/features/profile/presentation/profile_controller.dart';
import 'package:backlog_project/features/reviews/domain/game_review.dart';
import 'package:backlog_project/features/reviews/domain/reviews_repository.dart';
import 'package:backlog_project/features/reviews/presentation/game_reviews_section.dart';
import 'package:backlog_project/features/reviews/presentation/reviews_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeCatalogRepo implements CatalogRepository {
  _FakeCatalogRepo(this.game);

  final Game game;

  @override
  Future<CatalogSearchResult> searchGames({
    String query = '',
    Set<CatalogPlatformFilter> platforms = const <CatalogPlatformFilter>{},
    CatalogContentFilters contentFilters = CatalogContentFilters.defaults,
    int limit = 20,
    int offset = 0,
  }) async {
    return CatalogSearchResult(
      games: <Game>[game],
      isStaleCache: false,
      hasMore: false,
    );
  }

  @override
  Future<Game> getGameById(int igdbId, {bool forceRefresh = false}) async {
    return game;
  }
}

class _FakeReviewsRepo implements ReviewsRepository {
  _FakeReviewsRepo(this._reviews);

  final List<GameReview> _reviews;

  @override
  Future<List<GameReview>> getReviewsForGame(int gameId) async {
    return _reviews.where((GameReview r) => r.gameId == gameId).toList();
  }

  @override
  Future<List<UserReviewSummary>> getReviewsByUser(String userId) async {
    return _reviews
        .where((GameReview r) => r.userId == userId)
        .map(
          (GameReview r) => UserReviewSummary(
            id: r.id,
            gameId: r.gameId,
            gameTitle: 'Hollow Knight: Silksong',
            rating: r.rating,
            body: r.body,
            hasSpoilers: r.hasSpoilers,
            createdAt: r.createdAt,
          ),
        )
        .toList();
  }

  @override
  Future<GameReview> createReview({
    required String userId,
    required int gameId,
    required double rating,
    required String body,
    required bool hasSpoilers,
  }) async {
    final created = GameReview(
      id: 'rev-new',
      userId: userId,
      gameId: gameId,
      rating: rating,
      body: body.trim(),
      hasSpoilers: hasSpoilers,
      authorUsername: 'player1',
      authorDisplayName: 'Player 1',
      createdAt: DateTime.utc(2026, 12, 17),
      updatedAt: DateTime.utc(2026, 12, 17),
    );
    _reviews.add(created);
    return created;
  }

  @override
  Future<GameReview> updateReview({
    required String reviewId,
    required double rating,
    required String body,
    required bool hasSpoilers,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> deleteReview({required String reviewId}) async {
    _reviews.removeWhere((GameReview r) => r.id == reviewId);
  }
}

class _FakeProfileRepo implements ProfileRepository {
  _FakeProfileRepo(this.profile);

  final UserProfile profile;

  @override
  Future<UserProfile?> getProfile(String userId) async => profile;

  @override
  Future<bool> isUsernameAvailable(
    String username, {
    String? excludeUserId,
  }) async => true;

  @override
  Future<UserProfile> updateProfile({
    required String userId,
    required String displayName,
    required String username,
    required String bio,
  }) async => profile;

  @override
  Future<UserProfile> uploadAvatar({
    required String userId,
    required AvatarFile file,
  }) async => profile;

  @override
  Future<UserProfile> removeAvatar({required String userId}) async => profile;

  @override
  Future<UserProfile> uploadBanner({
    required String userId,
    required AvatarFile file,
  }) async => profile;

  @override
  Future<UserProfile> removeBanner({required String userId}) async => profile;

  @override
  Future<void> updateThemePreference({
    required String userId,
    required String? themeId,
  }) async {}
}

void main() {
  test('filterAndSortReviews filters and sorts reviews properly', () {
    final reviews = <GameReview>[
      GameReview(
        id: 'r1',
        userId: 'u1',
        gameId: 1,
        rating: 2.5,
        body: 'Tiene spoilers del jefe final.',
        hasSpoilers: true,
        authorUsername: 'a',
        authorDisplayName: 'A',
        createdAt: DateTime.utc(2026, 12, 10),
        updatedAt: DateTime.utc(2026, 12, 10),
      ),
      GameReview(
        id: 'r2',
        userId: 'u2',
        gameId: 1,
        rating: 5.0,
        body: '',
        hasSpoilers: false,
        authorUsername: 'b',
        authorDisplayName: 'B',
        createdAt: DateTime.utc(2026, 12, 15),
        updatedAt: DateTime.utc(2026, 12, 15),
      ),
      GameReview(
        id: 'r3',
        userId: 'u3',
        gameId: 1,
        rating: 4.5,
        body: 'Obra maestra sin spoilers.',
        hasSpoilers: false,
        authorUsername: 'c',
        authorDisplayName: 'C',
        createdAt: DateTime.utc(2026, 12, 12),
        updatedAt: DateTime.utc(2026, 12, 12),
      ),
    ];

    expect(
      filterAndSortReviews(
        reviews,
        sortOption: ReviewsSortOption.highestRated,
        onlySpoilerFree: false,
        onlyWithText: false,
      ).map((r) => r.id),
      <String>['r2', 'r3', 'r1'],
    );

    expect(
      filterAndSortReviews(
        reviews,
        sortOption: ReviewsSortOption.lowestRated,
        onlySpoilerFree: false,
        onlyWithText: false,
      ).map((r) => r.id),
      <String>['r1', 'r3', 'r2'],
    );

    expect(
      filterAndSortReviews(
        reviews,
        sortOption: ReviewsSortOption.newest,
        onlySpoilerFree: true,
        onlyWithText: true,
      ).map((r) => r.id),
      <String>['r3'],
    );
  });

  testWidgets(
    'GameDetail supports expandable summary, rate-now CTA, editor discard guard, histogram & review filters',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();

      final longSummary =
          'Una aventura épica llena de exploración, secretos, combates exigentes y música inolvidable. ' *
          5;
      final game = Game(
        igdbId: 777,
        title: 'Hollow Knight: Silksong',
        summary: longSummary,
        developer: 'Team Cherry',
        releaseDate: DateTime.utc(2025, 9, 4),
        platforms: const <GamePlatform>[
          GamePlatform(id: 6, name: 'PC', abbreviation: 'PC'),
        ],
      );

      final seededReviews = <GameReview>[
        GameReview(
          id: 'rev-1',
          userId: 'other-1',
          gameId: 777,
          rating: 5.0,
          body: 'Spoiler: el acto final es increíble.',
          hasSpoilers: true,
          authorUsername: 'ana',
          authorDisplayName: 'Ana',
          createdAt: DateTime.utc(2026, 12, 16),
          updatedAt: DateTime.utc(2026, 12, 16),
        ),
        GameReview(
          id: 'rev-2',
          userId: 'other-2',
          gameId: 777,
          rating: 4.0,
          body: '',
          hasSpoilers: false,
          authorUsername: 'luis',
          authorDisplayName: 'Luis',
          createdAt: DateTime.utc(2026, 12, 15),
          updatedAt: DateTime.utc(2026, 12, 15),
        ),
      ];

      final reviewsRepo = _FakeReviewsRepo(seededReviews);
      const user = AuthSessionUser(id: 'me-1', email: 'me@example.com');

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            supabaseStatusProvider.overrideWithValue(
              const SupabaseStatus.configured(),
            ),
            authSessionProvider.overrideWithValue(user),
            catalogRepositoryProvider.overrideWithValue(_FakeCatalogRepo(game)),
            reviewsRepositoryProvider.overrideWithValue(reviewsRepo),
            gameMembershipsProvider.overrideWith((Ref ref, int igdbId) {
              return const AsyncData<List<GameListMembership>>(
                <GameListMembership>[
                  GameListMembership(
                    listId: 'l-fin',
                    listName: 'Terminados',
                    kind: 'finished',
                    isExclusive: true,
                    containsGame: true,
                  ),
                ],
              );
            }),
            gameReviewsSectionBuilderProvider.overrideWithValue(
              (
                BuildContext context, {
                required int igdbId,
                required String gameTitle,
                required bool isGameFinished,
              }) => GameReviewsSection(
                igdbId: igdbId,
                gameTitle: gameTitle,
                isGameFinished: isGameFinished,
              ),
            ),
            hasCurrentUserReviewedGameProvider.overrideWith(
              (Ref ref, int igdbId) => false,
            ),
            openReviewEditorCallbackProvider.overrideWithValue(
              (
                BuildContext context, {
                required int igdbId,
                required String gameTitle,
              }) => openGameReviewEditorSheet(
                context,
                igdbId: igdbId,
                gameTitle: gameTitle,
              ),
            ),
          ],
          child: const BacklogApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Navigate to Search and open Game Detail.
      await tester.tap(find.text('Buscar'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey<String>('catalog-search-field')),
        'Silksong',
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('game-card-777')));
      await tester.pumpAndSettle();

      // Share button present.
      expect(
        find.byKey(const ValueKey<String>('game-detail-share-button')),
        findsOneWidget,
      );

      // Expandable summary toggle ("Ver más" -> "Ver menos").
      final summaryToggle = find.byKey(
        const ValueKey<String>('game-detail-summary-toggle'),
      );
      await tester.scrollUntilVisible(summaryToggle, 200);
      expect(find.text('Ver más'), findsOneWidget);
      await tester.tap(summaryToggle);
      await tester.pumpAndSettle();
      expect(find.text('Ver menos'), findsOneWidget);

      // Histogram and filter chips present.
      final histogram = find.byKey(
        const ValueKey<String>('reviews-rating-histogram'),
      );
      await tester.scrollUntilVisible(histogram, 250);
      expect(histogram, findsOneWidget);

      // Filter by Spoiler-free + With text -> 0 results -> Clear filters recovers.
      final spoilerFreeChip = find.byKey(
        const ValueKey<String>('reviews-filter-spoiler-free'),
      );
      final withTextChip = find.byKey(
        const ValueKey<String>('reviews-filter-with-text'),
      );
      await tester.scrollUntilVisible(spoilerFreeChip, 200);
      await tester.tap(spoilerFreeChip);
      await tester.pumpAndSettle();
      await tester.tap(withTextChip);
      await tester.pumpAndSettle();

      final clearFilters = find.byKey(
        const ValueKey<String>('reviews-clear-filters-button'),
      );
      await tester.scrollUntilVisible(clearFilters, 200);
      expect(clearFilters, findsOneWidget);
      await tester.tap(clearFilters);
      await tester.pumpAndSettle();

      // Scroll back up to "Valorar ahora" CTA and test unsaved-changes discard guard.
      await tester.drag(find.byType(ListView).first, const Offset(0, 900));
      await tester.pumpAndSettle();
      final rateNowBtn = find.byKey(
        const ValueKey<String>('game-detail-rate-now-button'),
      );
      expect(rateNowBtn, findsOneWidget);
      await tester.tap(rateNowBtn);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey<String>('review-body-field')),
        'Borrador sin publicar',
      );
      await tester.pumpAndSettle();

      // Tapping close shows discard confirmation dialog.
      await tester.tap(
        find.byKey(const ValueKey<String>('review-editor-close-button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('¿Descartar reseña?'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('review-editor-confirm-discard')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('review-editor-sheet')),
        findsNothing,
      );
    },
  );

  testWidgets('Profile displays user reviews with spoiler curtain and reveal', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    const user = AuthSessionUser(id: 'me-1', email: 'me@example.com');
    const profile = UserProfile(
      id: 'me-1',
      username: 'player1',
      displayName: 'Player One',
      bio: 'Amante de los RPG',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          supabaseStatusProvider.overrideWithValue(
            const SupabaseStatus.configured(),
          ),
          authSessionProvider.overrideWithValue(user),
          profileRepositoryProvider.overrideWithValue(
            _FakeProfileRepo(profile),
          ),
          reviewsByUserProvider.overrideWith((Ref ref, String userId) async {
            return <UserReviewSummary>[
              UserReviewSummary(
                id: 'prof-rev-1',
                gameId: 777,
                gameTitle: 'Hollow Knight: Silksong',
                rating: 4.5,
                body: 'El final secreto es brutal.',
                hasSpoilers: true,
                createdAt: DateTime.utc(2026, 12, 16),
              ),
            ];
          }),
        ],
        child: const BacklogApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();

    final revealBtn = find.byKey(
      const ValueKey<String>('profile-review-reveal-prof-rev-1'),
    );
    await tester.scrollUntilVisible(revealBtn, 200);
    await tester.pumpAndSettle();
    expect(find.text('Hollow Knight: Silksong'), findsOneWidget);
    expect(find.text('El final secreto es brutal.'), findsNothing);

    await tester.tap(revealBtn);
    await tester.pumpAndSettle();
    expect(find.text('El final secreto es brutal.'), findsOneWidget);
  });
}
