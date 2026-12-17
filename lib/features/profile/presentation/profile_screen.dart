import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/auth_session.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/lists/lists_ports.dart';
import '../../../core/reviews/reviews_ports.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_state_views.dart';
import '../domain/user_profile.dart';
import 'profile_controller.dart';
import 'profile_header_card.dart';
import 'profile_reviews_section.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(authSessionProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileTitle),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.settingsOpenTooltip,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.go(AppRoutes.settings),
          ),
        ],
      ),
      body: session == null
          ? const _GuestProfileBody()
          : const _AuthenticatedProfileBody(),
    );
  }
}

class _GuestProfileBody extends StatelessWidget {
  const _GuestProfileBody();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;

    return EmptyStateView(
      icon: Icons.person_outline,
      title: l10n.profileGuestTitle,
      subtitle: l10n.profileGuestSubtitle,
      action: Wrap(
        spacing: spacing.sm,
        runSpacing: spacing.sm,
        alignment: WrapAlignment.center,
        children: <Widget>[
          FilledButton(
            key: const ValueKey<String>('profile-login-button'),
            onPressed: () => context.push(AppRoutes.login),
            child: Text(l10n.authLoginTitle),
          ),
          OutlinedButton(
            key: const ValueKey<String>('profile-register-button'),
            onPressed: () => context.push(AppRoutes.register),
            child: Text(l10n.authRegisterTitle),
          ),
        ],
      ),
    );
  }
}

class _AuthenticatedProfileBody extends ConsumerWidget {
  const _AuthenticatedProfileBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(myProfileProvider);
    final l10n = context.l10n;

    return profileAsync.when(
      loading: () => const LoadingStateView(),
      error: (Object error, StackTrace _) {
        if (error is NetworkFailure) {
          return OfflineStateView(
            onRetry: () => ref.read(myProfileProvider.notifier).refreshProfile(),
          );
        }
        return ErrorStateView(
          subtitle: localizedFailureMessage(error, l10n),
          onRetry: () => ref.read(myProfileProvider.notifier).refreshProfile(),
        );
      },
      data: (UserProfile? profile) {
        if (profile == null) {
          return EmptyStateView(
            icon: Icons.person_off_outlined,
            title: l10n.stateEmptyTitle,
            subtitle: l10n.stateEmptySubtitle,
            action: FilledButton.tonal(
              onPressed: () =>
                  ref.read(myProfileProvider.notifier).refreshProfile(),
              child: Text(l10n.actionRetry),
            ),
          );
        }

        return _ProfileContent(profile: profile);
      },
    );
  }
}

class _ProfileContent extends ConsumerWidget {
  const _ProfileContent({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final publicListsAsync = ref.watch(myPublicListsProvider);

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(myProfileProvider.notifier).refreshProfile();
        ref.invalidate(reviewsByUserProvider(profile.id));
      },
      child: ListView(
        padding: EdgeInsets.all(spacing.md),
        children: <Widget>[
          ProfileHeaderCard(
            profile: profile,
            enableCopyUsername: true,
            action: FilledButton.tonalIcon(
              key: const ValueKey<String>('profile-edit-button'),
              onPressed: () => context.go(AppRoutes.editProfile),
              icon: const Icon(Icons.edit_outlined),
              label: Text(l10n.profileEditButton),
            ),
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
              padding: EdgeInsets.symmetric(vertical: spacing.lg),
              child: const Center(child: CircularProgressIndicator()),
            ),
            error: (Object _, StackTrace _) => _EmptyPublicListsCard(
              onManage: () => context.go(AppRoutes.library),
            ),
            data: (List<GameListSummary> publicLists) {
              if (publicLists.isEmpty) {
                return _EmptyPublicListsCard(
                  onManage: () => context.go(AppRoutes.library),
                );
              }
              return Column(
                key: const ValueKey<String>('profile-public-lists-section'),
                children: <Widget>[
                  for (final list in publicLists)
                    Padding(
                      padding: EdgeInsets.only(bottom: spacing.sm),
                      child: _PublicListSummaryCard(
                        summary: list,
                        onTap: () => context.push(AppRoutes.listDetail(list.id)),
                      ),
                    ),
                ],
              );
            },
          ),
          SizedBox(height: spacing.lg),
          ProfileReviewsSection(userId: profile.id, isOwnProfile: true),
        ],
      ),
    );
  }
}

class _EmptyPublicListsCard extends StatelessWidget {
  const _EmptyPublicListsCard({required this.onManage});

  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(spacing.lg),
        child: Column(
          children: <Widget>[
            Icon(
              Icons.collections_bookmark_outlined,
              size: spacing.iconLg,
              color: colorScheme.onSurfaceVariant,
            ),
            SizedBox(height: spacing.sm),
            Text(
              l10n.profilePublicListsEmptyTitle,
              style: context.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: spacing.xs),
            Text(
              l10n.profilePublicListsEmptySubtitle,
              style: context.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: spacing.md),
            FilledButton.tonalIcon(
              key: const ValueKey<String>('profile-manage-lists-button'),
              onPressed: onManage,
              icon: const Icon(Icons.collections_bookmark_outlined),
              label: Text(l10n.profilePublicListsManageButton),
            ),
          ],
        ),
      ),
    );
  }
}

class _PublicListSummaryCard extends StatelessWidget {
  const _PublicListSummaryCard({
    required this.summary,
    required this.onTap,
  });

  final GameListSummary summary;
  final VoidCallback onTap;

  IconData _iconForKind(String kind) {
    return switch (kind) {
      'backlog' => Icons.inbox_outlined,
      'playing' => Icons.sports_esports_outlined,
      'finished' => Icons.check_circle_outline,
      'favorites' => Icons.favorite_outline,
      _ => Icons.collections_bookmark_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;

    return Card(
      key: ValueKey<String>('profile-public-list-card-${summary.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(spacing.md),
          child: Row(
            children: <Widget>[
              Container(
                width: spacing.xl + spacing.xs,
                height: spacing.xl + spacing.xs,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(spacing.radiusMd),
                ),
                child: Icon(
                  _iconForKind(summary.kind),
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              SizedBox(width: spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      summary.name,
                      style: context.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: spacing.xs),
                    Text(
                      l10n.listsGamesCount(summary.gameCount),
                      style: context.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: colorScheme.onSurfaceVariant,
                size: spacing.iconSm,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
