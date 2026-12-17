import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/auth_session.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/lists/lists_ports.dart';
import '../../../core/moderation/moderation_ports.dart';
import '../../../core/reviews/reviews_ports.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_state_views.dart';
import '../domain/user_profile.dart';
import 'profile_controller.dart';
import 'profile_header_card.dart';
import 'profile_reviews_section.dart';
import 'profile_skeleton.dart';
import 'profile_stats_row.dart';

final publicProfileByIdProvider =
    FutureProvider.autoDispose.family<UserProfile?, String>((
      Ref ref,
      String userId,
    ) async {
      final blockedIds = ref.watch(blockedUserIdsProvider);
      if (blockedIds.contains(userId)) {
        return null;
      }
      final repository = ref.watch(profileRepositoryProvider);
      if (repository == null) {
        return null;
      }
      return repository.getProfile(userId);
    });

enum _PublicProfileMenuAction { report, block }

/// Perfil público de otro usuario (RF-05, RF-16): tarjeta, listas públicas
/// y acciones de denuncia / bloqueo.
class PublicProfileScreen extends ConsumerWidget {
  const PublicProfileScreen({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final session = ref.watch(authSessionProvider);
    final profileAsync = ref.watch(publicProfileByIdProvider(userId));
    final publicListsAsync = ref.watch(publicListsByUserProvider(userId));
    final reviewsAsync = ref.watch(reviewsByUserProvider(userId));
    final canModerate = session != null && session.id != userId;
    final loadedProfile = profileAsync.asData?.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loadedProfile != null
              ? '@${loadedProfile.username}'
              : l10n.publicProfileTitle,
        ),
        actions: <Widget>[
          if (canModerate && loadedProfile != null)
            PopupMenuButton<_PublicProfileMenuAction>(
              key: const ValueKey<String>('public-profile-menu'),
              onSelected: (_PublicProfileMenuAction action) async {
                final uiPort = ref.read(moderationUiPortProvider);
                if (uiPort == null) {
                  return;
                }
                switch (action) {
                  case _PublicProfileMenuAction.report:
                    await uiPort.showReportDialog(
                      context,
                      profileId: loadedProfile.id,
                      targetLabel: '@${loadedProfile.username}',
                    );
                  case _PublicProfileMenuAction.block:
                    final blocked = await uiPort.showBlockUserDialog(
                      context,
                      userId: loadedProfile.id,
                      username: loadedProfile.username,
                    );
                    if (blocked && context.mounted) {
                      context.pop();
                    }
                }
              },
              itemBuilder: (BuildContext context) {
                return <PopupMenuEntry<_PublicProfileMenuAction>>[
                  PopupMenuItem<_PublicProfileMenuAction>(
                    value: _PublicProfileMenuAction.report,
                    child: Text(l10n.moderationReportProfileAction),
                  ),
                  PopupMenuItem<_PublicProfileMenuAction>(
                    value: _PublicProfileMenuAction.block,
                    child: Text(
                      l10n.moderationBlockUserAction,
                      style: TextStyle(color: colorScheme.error),
                    ),
                  ),
                ];
              },
            ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: profileAsync.when(
          loading: () => const ProfileSkeleton(),
          error: (Object error, StackTrace _) {
            if (error is NetworkFailure) {
              return OfflineStateView(
                onRetry: () => ref.invalidate(publicProfileByIdProvider(userId)),
              );
            }
            return ErrorStateView(
              subtitle: localizedFailureMessage(error, l10n),
              onRetry: () => ref.invalidate(publicProfileByIdProvider(userId)),
            );
          },
          data: (UserProfile? profile) {
            if (profile == null) {
              return EmptyStateView(
                icon: Icons.person_off_outlined,
                title: l10n.publicProfileNotFoundTitle,
                subtitle: l10n.publicProfileNotFoundSubtitle,
              );
            }

            final publicListsData =
                publicListsAsync.asData?.value ?? const <GameListSummary>[];
            final publicGamesCount = publicListsData.fold<int>(
              0,
              (int acc, GameListSummary l) => acc + l.gameCount,
            );
            final reviewsCount = reviewsAsync.asData?.value.length ?? 0;

            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(publicProfileByIdProvider(userId));
                ref.invalidate(publicListsByUserProvider(userId));
                ref.invalidate(reviewsByUserProvider(userId));
                await ref.read(publicProfileByIdProvider(userId).future);
              },
              child: ListView(
                padding: EdgeInsets.all(spacing.md),
                children: <Widget>[
                  ProfileHeaderCard(
                    profile: profile,
                    enableCopyUsername: true,
                    enableAvatarViewer: true,
                  ),
                  SizedBox(height: spacing.md),
                  ProfileStatsRow(
                    publicListsCount: publicListsData.length,
                    publicGamesCount: publicGamesCount,
                    reviewsCount: reviewsCount,
                  ),
                  SizedBox(height: spacing.lg),
              Semantics(
                header: true,
                child: Text(
                  l10n.profilePublicListsSection,
                  style: context.textTheme.titleSmall?.copyWith(
                    color: colorScheme.primary,
                  ),
                ),
              ),
              SizedBox(height: spacing.sm),
              publicListsAsync.when(
                loading: () => Padding(
                  padding: EdgeInsets.symmetric(vertical: spacing.md),
                  child: const Center(child: CircularProgressIndicator()),
                ),
                error: (Object _, StackTrace _) => const SizedBox.shrink(),
                data: (List<GameListSummary> lists) {
                  if (lists.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: EdgeInsets.all(spacing.md),
                        child: Text(
                          l10n.profilePublicListsEmptyTitle,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: <Widget>[
                      for (final list in lists)
                        Padding(
                          padding: EdgeInsets.only(bottom: spacing.sm),
                          child: Card(
                            child: ListTile(
                              leading: Icon(_iconForListKind(list.kind)),
                              title: Text(list.name),
                              subtitle: Text(
                                l10n.listsGamesCount(list.gameCount),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              SizedBox(height: spacing.lg),
              ProfileReviewsSection(userId: profile.id, isOwnProfile: false),
            ],
          ),
          );
        },
      ),
      ),
    );
  }

  IconData _iconForListKind(String kind) {
    return switch (kind) {
      'backlog' => Icons.inbox_outlined,
      'playing' => Icons.sports_esports_outlined,
      'finished' => Icons.check_circle_outline,
      'favorites' => Icons.favorite_outline,
      _ => Icons.collections_bookmark_outlined,
    };
  }
}
