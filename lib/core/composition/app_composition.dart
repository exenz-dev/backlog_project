import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../../features/auth/presentation/auth_providers.dart';
import '../../features/lists/presentation/lists_controller.dart';
import '../../features/profile/domain/profile_repository.dart';
import '../../features/profile/presentation/profile_controller.dart';
import '../auth/auth_session.dart';
import '../lists/lists_ports.dart';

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
      final listsAsync = ref.watch(myListsProvider);
      return listsAsync.whenData(
        (snapshot) => mapMembershipsForGame(snapshot.lists, igdbId),
      );
    }),
    myPublicListsProvider.overrideWith((Ref ref) {
      final listsAsync = ref.watch(myListsProvider);
      return listsAsync.whenData(
        (snapshot) => mapPublicListSummaries(snapshot.lists),
      );
    }),
  ];
}
