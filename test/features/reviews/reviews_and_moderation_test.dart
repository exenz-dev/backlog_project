import 'package:backlog_project/app.dart';
import 'package:backlog_project/core/auth/auth_session.dart';
import 'package:backlog_project/core/config/supabase_provider.dart';
import 'package:backlog_project/core/errors/app_failure.dart';
import 'package:backlog_project/core/lists/lists_ports.dart';
import 'package:backlog_project/core/moderation/moderation_ports.dart';
import 'package:backlog_project/core/reviews/reviews_ports.dart';
import 'package:backlog_project/features/catalog/domain/catalog_repository.dart';
import 'package:backlog_project/features/catalog/domain/catalog_search_result.dart';
import 'package:backlog_project/features/catalog/domain/content_filters.dart';
import 'package:backlog_project/features/catalog/domain/game.dart';
import 'package:backlog_project/features/catalog/domain/platform_filter.dart';
import 'package:backlog_project/features/catalog/presentation/catalog_providers.dart';
import 'package:backlog_project/features/moderation/domain/blocked_user.dart';
import 'package:backlog_project/features/moderation/domain/moderation_repository.dart';
import 'package:backlog_project/features/moderation/presentation/moderation_controller.dart';
import 'package:backlog_project/features/moderation/presentation/moderation_dialogs.dart';
import 'package:backlog_project/features/profile/domain/avatar_file.dart';
import 'package:backlog_project/features/profile/domain/profile_repository.dart';
import 'package:backlog_project/features/profile/domain/user_profile.dart';
import 'package:backlog_project/features/profile/presentation/profile_controller.dart';
import 'package:backlog_project/features/reviews/domain/game_review.dart';
import 'package:backlog_project/features/reviews/domain/reviews_repository.dart';
import 'package:backlog_project/features/reviews/presentation/game_reviews_section.dart';
import 'package:backlog_project/features/reviews/presentation/reviews_controller.dart';
import 'package:backlog_project/features/settings/presentation/theme_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeReviewsRepository implements ReviewsRepository {
  _FakeReviewsRepository({
    List<GameReview> initial = const <GameReview>[],
    this.finishedGameIds = const <int>{},
  }) : _reviews = List<GameReview>.from(initial);

  final List<GameReview> _reviews;
  final Set<int> finishedGameIds;
  int _nextId = 1;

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
            gameTitle: 'Game #${r.gameId}',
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
    if (!finishedGameIds.contains(gameId)) {
      throw const ReviewsFailure(code: ReviewsFailureCode.gameNotFinished);
    }
    if (!GameReview.isValidRating(rating)) {
      throw const ReviewsFailure(code: ReviewsFailureCode.invalidRating);
    }
    if (_reviews.any((GameReview r) => r.userId == userId && r.gameId == gameId)) {
      throw const ReviewsFailure(code: ReviewsFailureCode.duplicateReview);
    }
    final now = DateTime.utc(2026, 12, 17, 10, 0);
    final created = GameReview(
      id: 'rev-${_nextId++}',
      userId: userId,
      gameId: gameId,
      rating: rating,
      body: body.trim(),
      hasSpoilers: hasSpoilers,
      authorUsername: 'Exenz',
      authorDisplayName: 'Sergio',
      createdAt: now,
      updatedAt: now,
    );
    _reviews.insert(0, created);
    return created;
  }

  @override
  Future<GameReview> updateReview({
    required String reviewId,
    required double rating,
    required String body,
    required bool hasSpoilers,
  }) async {
    final idx = _reviews.indexWhere((GameReview r) => r.id == reviewId);
    if (idx < 0) {
      throw const ReviewsFailure(code: ReviewsFailureCode.notFound);
    }
    final edited = _reviews[idx].copyWith(
      rating: rating,
      body: body.trim(),
      hasSpoilers: hasSpoilers,
      updatedAt: DateTime.utc(2026, 12, 17, 10, 5),
    );
    _reviews[idx] = edited;
    return edited;
  }

  @override
  Future<void> deleteReview({required String reviewId}) async {
    _reviews.removeWhere((GameReview r) => r.id == reviewId);
  }
}

class _FakeModerationRepository implements ModerationRepository {
  final Set<String> _reportedReviewKeys = <String>{};
  final Set<String> _reportedProfileKeys = <String>{};
  final List<BlockedUser> _blocked = <BlockedUser>[];

  @override
  Future<void> reportReview({
    required String reporterId,
    required String reviewId,
    required String reason,
  }) async {
    final key = '$reporterId:$reviewId';
    if (_reportedReviewKeys.contains(key)) {
      throw const ModerationFailure(code: ModerationFailureCode.alreadyReported);
    }
    _reportedReviewKeys.add(key);
  }

  @override
  Future<void> reportProfile({
    required String reporterId,
    required String profileId,
    required String reason,
  }) async {
    final key = '$reporterId:$profileId';
    if (_reportedProfileKeys.contains(key)) {
      throw const ModerationFailure(code: ModerationFailureCode.alreadyReported);
    }
    _reportedProfileKeys.add(key);
  }

  @override
  Future<List<BlockedUser>> getBlockedUsers({required String blockerId}) async {
    return List<BlockedUser>.from(_blocked);
  }

  @override
  Future<void> blockUser({
    required String blockerId,
    required String blockedId,
  }) async {
    if (blockerId == blockedId) {
      throw const ModerationFailure(code: ModerationFailureCode.cannotBlockSelf);
    }
    if (!_blocked.any((BlockedUser u) => u.blockedId == blockedId)) {
      _blocked.add(
        BlockedUser(
          blockedId: blockedId,
          username: 'rival',
          displayName: 'Rival Gamer',
          blockedAt: DateTime.utc(2026, 12, 17),
        ),
      );
    }
  }

  @override
  Future<void> unblockUser({
    required String blockerId,
    required String blockedId,
  }) async {
    _blocked.removeWhere((BlockedUser u) => u.blockedId == blockedId);
  }
}

class _FakeCatalogRepo implements CatalogRepository {
  const _FakeCatalogRepo(this.games);

  final List<Game> games;

  @override
  Future<CatalogSearchResult> searchGames({
    required String query,
    Set<CatalogPlatformFilter> platforms = const <CatalogPlatformFilter>{},
    CatalogContentFilters contentFilters = CatalogContentFilters.defaults,
    int limit = 20,
    int offset = 0,
  }) async {
    return CatalogSearchResult(games: games);
  }

  @override
  Future<Game> getGameById(int igdbId, {bool forceRefresh = false}) async {
    return games.firstWhere((Game g) => g.igdbId == igdbId);
  }
}

class _FakeProfileRepo implements ProfileRepository {
  const _FakeProfileRepo(this.profiles);

  final Map<String, UserProfile> profiles;

  @override
  Future<UserProfile?> getProfile(String userId) async => profiles[userId];

  @override
  Future<bool> isUsernameAvailable(
    String username, {
    String? excludeUserId,
  }) async => true;

  @override
  Future<UserProfile> updateProfile({
    required String userId,
    required String username,
    required String displayName,
    required String bio,
  }) async => profiles[userId]!;

  @override
  Future<UserProfile> uploadAvatar({
    required String userId,
    required AvatarFile file,
  }) async => profiles[userId]!;

  @override
  Future<UserProfile> removeAvatar({required String userId}) async =>
      profiles[userId]!;

  @override
  Future<UserProfile> uploadBanner({
    required String userId,
    required AvatarFile file,
  }) async => profiles[userId]!;

  @override
  Future<UserProfile> removeBanner({required String userId}) async =>
      profiles[userId]!;

  @override
  Future<void> updateThemePreference({
    required String userId,
    required String? themeId,
  }) async {}
}

void main() {
  final eldenRing = Game(
    igdbId: 119133,
    title: 'Elden Ring',
    summary: 'RPG de acción en las Tierras Intermedias.',
    platforms: const <GamePlatform>[
      GamePlatform(id: 6, name: 'PC', abbreviation: 'PC'),
    ],
    genres: const <String>['RPG'],
    developer: 'FromSoftware',
    releaseDate: DateTime(2022, 2, 25),
  );

  test('validates half-star ratings and calculates average rating (RF-11, RF-19)', () {
    expect(GameReview.isValidRating(1.0), isTrue);
    expect(GameReview.isValidRating(3.5), isTrue);
    expect(GameReview.isValidRating(5.0), isTrue);
    expect(GameReview.isValidRating(0.5), isFalse);
    expect(GameReview.isValidRating(5.5), isFalse);
    expect(GameReview.isValidRating(3.3), isFalse);

    final summary = GameReviewsSummary(
      reviews: <GameReview>[
        GameReview(
          id: 'r1',
          userId: 'u1',
          gameId: 1,
          rating: 4.5,
          body: '',
          hasSpoilers: false,
          authorUsername: 'a',
          authorDisplayName: 'A',
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
        ),
        GameReview(
          id: 'r2',
          userId: 'u2',
          gameId: 1,
          rating: 3.5,
          body: '',
          hasSpoilers: true,
          authorUsername: 'b',
          authorDisplayName: 'B',
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
        ),
      ],
    );
    expect(summary.averageRating, 4.0);
  });

  testWidgets(
    'enforces finished-only review creation, mandatory spoilers, spoiler curtain and edit/delete (RF-11 a RF-15, CU-05)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();
      final catalogRepo = _FakeCatalogRepo(<Game>[eldenRing]);
      final reviewsRepo = _FakeReviewsRepository(
        finishedGameIds: const <int>{119133},
      );

      // 1. Cuando el juego NO está en Terminados, no permite escribir reseña (CU-05).
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            supabaseStatusProvider.overrideWithValue(
              const SupabaseStatus.configured(),
            ),
            authSessionProvider.overrideWithValue(
              const AuthSessionUser(id: 'u-1', email: 'sergio@example.com'),
            ),
            catalogRepositoryProvider.overrideWithValue(catalogRepo),
            reviewsRepositoryProvider.overrideWithValue(reviewsRepo),
            gameMembershipsProvider.overrideWith(
              (Ref ref, int _) => const AsyncData<List<GameListMembership>>(
                <GameListMembership>[],
              ),
            ),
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
          ],
          child: const BacklogApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Buscar'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey<String>('catalog-search-field')),
        'Elden',
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Elden Ring'));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView), const Offset(0, -450));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('reviews-requires-finished-banner')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('reviews-write-button')),
        findsNothing,
      );

      // 2. Con el juego en Terminados: escribir reseña, exigir spoilers, ocultar spoilers y editar/borrar.
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            supabaseStatusProvider.overrideWithValue(
              const SupabaseStatus.configured(),
            ),
            authSessionProvider.overrideWithValue(
              const AuthSessionUser(id: 'u-1', email: 'sergio@example.com'),
            ),
            catalogRepositoryProvider.overrideWithValue(catalogRepo),
            reviewsRepositoryProvider.overrideWithValue(reviewsRepo),
            gameMembershipsProvider.overrideWith(
              (Ref ref, int _) => const AsyncData<List<GameListMembership>>(
                <GameListMembership>[
                  GameListMembership(
                    listId: 'l-finished',
                    listName: 'Terminados',
                    kind: 'finished',
                    isExclusive: true,
                    containsGame: true,
                  ),
                ],
              ),
            ),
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
          ],
          child: const BacklogApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Buscar'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey<String>('catalog-search-field')),
        'Elden',
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Elden Ring'));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView), const Offset(0, -450));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey<String>('reviews-write-button')));
      await tester.pumpAndSettle();

      // Subir puntuación de 3,0 a 3,5 (+0,5).
      await tester.tap(
        find.byKey(const ValueKey<String>('review-rating-increase')),
      );
      await tester.pumpAndSettle();
      expect(find.text('3,5 / 5'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey<String>('review-body-field')),
        'El jefe final es inolvidable.',
      );

      // Intentar publicar sin marcar spoilers -> error obligatorio (RF-13).
      await tester.tap(find.byKey(const ValueKey<String>('review-submit-button')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('review-spoilers-error-text')),
        findsOneWidget,
      );

      // Marcar "Contiene spoilers" y publicar.
      await tester.tap(
        find.byKey(const ValueKey<String>('review-contains-spoilers-chip')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('review-submit-button')));
      await tester.pumpAndSettle();

      // Nota media = 3,5 y texto oculto bajo cortina de spoilers (RF-14, RF-19).
      expect(
        find.byKey(const ValueKey<String>('game-average-rating-value')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('review-spoiler-curtain-rev-1')),
        findsOneWidget,
      );
      expect(find.text('El jefe final es inolvidable.'), findsNothing);

      // Dejar pasar el SnackBar de "Reseña publicada." y revelar spoilers (RF-14).
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      final revealBtn = find.byKey(
        const ValueKey<String>('review-reveal-spoiler-rev-1'),
      );
      await tester.scrollUntilVisible(revealBtn, 200);
      await tester.pumpAndSettle();
      await tester.tap(revealBtn);
      await tester.pumpAndSettle();
      expect(find.text('El jefe final es inolvidable.'), findsOneWidget);

      // Editar reseña -> cambiar a Spoiler-free y 4,5 (RF-15).
      final editBtn = find.byKey(
        const ValueKey<String>('reviews-edit-mine-button'),
      );
      await tester.ensureVisible(editBtn);
      await tester.pumpAndSettle();
      await tester.tap(editBtn);
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('review-rating-increase')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('review-rating-increase')),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('review-spoiler-free-chip')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('review-submit-button')));
      await tester.pumpAndSettle();

      expect(find.text('El jefe final es inolvidable.'), findsOneWidget);

      // Eliminar reseña desde el editor (RF-15).
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.ensureVisible(editBtn);
      await tester.tap(editBtn);
      await tester.pumpAndSettle();
      final deleteReviewBtn = find.byKey(
        const ValueKey<String>('review-delete-button'),
      );
      await tester.ensureVisible(deleteReviewBtn);
      await tester.tap(deleteReviewBtn);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('confirm-delete-review-button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sin valoraciones todavía'), findsOneWidget);
    },
  );

  testWidgets(
    'reports review (rejects duplicate), blocks author hiding content and unblocks from Settings (RF-16, CU-08)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final preferences = await SharedPreferences.getInstance();
      final catalogRepo = _FakeCatalogRepo(<Game>[eldenRing]);
      final rivalReview = GameReview(
        id: 'rev-rival',
        userId: 'u-rival',
        gameId: 119133,
        rating: 2.0,
        body: 'Reseña con spoiler sin avisar.',
        hasSpoilers: false,
        authorUsername: 'rival',
        authorDisplayName: 'Rival Gamer',
        createdAt: DateTime.utc(2026, 12, 16),
        updatedAt: DateTime.utc(2026, 12, 16),
      );
      final reviewsRepo = _FakeReviewsRepository(
        initial: <GameReview>[rivalReview],
      );
      final moderationRepo = _FakeModerationRepository();
      final profileRepo = const _FakeProfileRepo(<String, UserProfile>{
        'u-1': UserProfile(id: 'u-1', username: 'Exenz', displayName: 'Sergio'),
        'u-rival': UserProfile(
          id: 'u-rival',
          username: 'rival',
          displayName: 'Rival Gamer',
        ),
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            supabaseStatusProvider.overrideWithValue(
              const SupabaseStatus.configured(),
            ),
            authSessionProvider.overrideWithValue(
              const AuthSessionUser(id: 'u-1', email: 'sergio@example.com'),
            ),
            catalogRepositoryProvider.overrideWithValue(catalogRepo),
            reviewsRepositoryProvider.overrideWithValue(reviewsRepo),
            moderationRepositoryProvider.overrideWithValue(moderationRepo),
            profileRepositoryProvider.overrideWithValue(profileRepo),
            moderationActionPortProvider.overrideWith((Ref ref) {
              return ModerationActionPortAdapter(
                ref.read(blockedUsersProvider.notifier),
              );
            }),
            moderationUiPortProvider.overrideWith((Ref ref) {
              return ModerationUiPortAdapter(ref);
            }),
            blockedUserIdsProvider.overrideWith((Ref ref) {
              final blocked = ref.watch(blockedUsersProvider).asData?.value;
              if (blocked == null || blocked.isEmpty) {
                return const <String>{};
              }
              return blocked.map((BlockedUser u) => u.blockedId).toSet();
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
          ],
          child: const BacklogApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Buscar'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey<String>('catalog-search-field')),
        'Elden',
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Elden Ring'));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();

      expect(find.text('Reseña con spoiler sin avisar.'), findsOneWidget);

      // 1. Denunciar reseña (1a vez OK).
      final menuBtn = find.byKey(
        const ValueKey<String>('review-card-menu-rev-rival'),
      );
      await tester.ensureVisible(menuBtn);
      await tester.tap(menuBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Denunciar reseña'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('report-reason-unmarkedSpoilers')),
      );
      await tester.tap(find.byKey(const ValueKey<String>('report-submit-button')));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Denuncia enviada. Gracias por ayudarnos a cuidar la comunidad.',
        ),
        findsOneWidget,
      );

      // 2. Denunciar la misma reseña otra vez -> aviso de ya denunciada (CU-08).
      await tester.ensureVisible(menuBtn);
      await tester.tap(menuBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Denunciar reseña'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('report-submit-button')));
      await tester.pumpAndSettle();
      expect(
        find.text('Ya has denunciado este contenido anteriormente.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      // 3. Bloquear al autor -> la reseña desaparece al instante (RF-16).
      await tester.ensureVisible(menuBtn);
      await tester.tap(menuBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bloquear usuario'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('confirm-block-user-button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Reseña con spoiler sin avisar.'), findsNothing);

      // 4. Ir a Perfil -> Ajustes -> Usuarios bloqueados y desbloquear.
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Abrir ajustes'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('settings-blocked-users-tile')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('blocked-user-card-u-rival')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('unblock-user-button-u-rival')),
      );
      await tester.pumpAndSettle();

      expect(find.text('No tienes usuarios bloqueados'), findsOneWidget);
    },
  );
}
