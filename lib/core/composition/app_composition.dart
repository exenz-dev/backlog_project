import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../../features/auth/presentation/auth_providers.dart';
import '../../features/lists/presentation/lists_controller.dart';
import '../../features/moderation/presentation/moderation_controller.dart';
import '../../features/moderation/presentation/moderation_dialogs.dart';
import '../../features/profile/domain/profile_repository.dart';
import '../../features/profile/presentation/profile_controller.dart';
import '../../features/reviews/presentation/game_reviews_section.dart';
import '../../features/reviews/presentation/reviews_controller.dart';
import '../auth/auth_session.dart';
import '../lists/lists_ports.dart';
import '../moderation/moderation_ports.dart';
import '../reviews/reviews_ports.dart';

class _ProfileRemoteThemeSync implements RemoteThemeSyncPort {
  const _ProfileRemoteThemeSync({
    required this.userId,
    required this.repository,
  });

  final String userId;
  final ProfileRepository repository;

  @override
  Future<void> syncTheme(String? themeId) {
    return repository.updateThemePreference(userId: userId, themeId: themeId);
  }
}

/// Conecta los contratos definidos en `core/auth/auth_session.dart` con los
/// módulos concretos (`auth`, `profile`) en un único punto de composición.
List<Override> buildFeatureCompositionOverrides() {
  return <Override>[
    authSessionProvider.overrideWith((Ref ref) {
      final authState = ref.watch(authStateStreamProvider);
      return authState.asData?.value;
    }),
    accountActionsPortProvider.overrideWith((Ref ref) {
      return ref.watch(authRepositoryProvider);
    }),
    currentUsernameProvider.overrideWith((Ref ref) {
      return ref.watch(myProfileProvider).asData?.value?.username;
    }),
    currentAvatarUrlProvider.overrideWith((Ref ref) {
      return ref.watch(myProfileProvider).asData?.value?.avatarUrl;
    }),
    remoteThemeSyncPortProvider.overrideWith((Ref ref) {
      final session = ref.watch(authSessionProvider);
      final repository = ref.watch(profileRepositoryProvider);
      if (session == null || repository == null) {
        return null;
      }
      return _ProfileRemoteThemeSync(
        userId: session.id,
        repository: repository,
      );
    }),
    gameListsActionPortProvider.overrideWith((Ref ref) {
      return ListsActionPortAdapter(ref.read(myListsProvider.notifier));
    }),
    gameMembershipsProvider.overrideWith((Ref ref, int igdbId) {
      final indexAsync = ref.watch(myListsMembershipsIndexProvider);
      return indexAsync.whenData(
        (GameMembershipsIndex index) => index.membershipsFor(igdbId),
      );
    }),
    myPublicListsProvider.overrideWith((Ref ref) {
      final listsAsync = ref.watch(myListsProvider);
      return listsAsync.whenData(
        (snapshot) => mapPublicListSummaries(snapshot.lists),
      );
    }),
    publicListsByUserProvider.overrideWith((Ref ref, String userId) async {
      final repository = ref.watch(listsRepositoryProvider);
      if (repository == null) {
        return const <GameListSummary>[];
      }
      final lists = await repository.getPublicListsForUser(userId: userId);
      return mapPublicListSummaries(lists);
    }),
    gameReviewsSectionBuilderProvider.overrideWithValue(
      (
        BuildContext context, {
        required int igdbId,
        required String gameTitle,
        required bool isGameFinished,
      }) {
        return GameReviewsSection(
          igdbId: igdbId,
          gameTitle: gameTitle,
          isGameFinished: isGameFinished,
        );
      },
    ),
    hasCurrentUserReviewedGameProvider.overrideWith((Ref ref, int igdbId) {
      final session = ref.watch(authSessionProvider);
      if (session == null) {
        return false;
      }
      final summary = ref.watch(gameReviewsProvider(igdbId)).asData?.value;
      return summary?.reviewByUser(session.id) != null;
    }),
    openReviewEditorCallbackProvider.overrideWithValue(
      (
        BuildContext context, {
        required int igdbId,
        required String gameTitle,
      }) {
        return openGameReviewEditorSheet(
          context,
          igdbId: igdbId,
          gameTitle: gameTitle,
        );
      },
    ),
    reviewsByUserProvider.overrideWith((Ref ref, String userId) async {
      final blockedIds = ref.watch(blockedUserIdsProvider);
      if (blockedIds.contains(userId)) {
        return const <UserReviewSummary>[];
      }
      final repository = ref.watch(reviewsRepositoryProvider);
      if (repository == null) {
        return const <UserReviewSummary>[];
      }
      return repository.getReviewsByUser(userId);
    }),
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
      return blocked.map((u) => u.blockedId).toSet();
    }),
  ];
}
