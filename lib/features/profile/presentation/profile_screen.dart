import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/auth_session.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_state_views.dart';
import '../domain/user_profile.dart';
import 'profile_avatar.dart';
import 'profile_controller.dart';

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
    final bannerUrl = profile.bannerUrl?.trim();
    final hasBanner = bannerUrl != null && bannerUrl.isNotEmpty;
    final bioText = profile.bio.trim();

    return RefreshIndicator(
      onRefresh: () => ref.read(myProfileProvider.notifier).refreshProfile(),
      child: ListView(
        padding: EdgeInsets.all(spacing.md),
        children: <Widget>[
          Card(
            key: const ValueKey<String>('profile-header-card'),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: <Widget>[
                if (hasBanner)
                  Positioned.fill(
                    child: Image.network(
                      bannerUrl,
                      key: const ValueKey<String>('profile-banner-image'),
                      fit: BoxFit.cover,
                      errorBuilder: (
                        BuildContext _,
                        Object _,
                        StackTrace? _,
                      ) =>
                          const SizedBox.shrink(),
                    ),
                  ),
                if (hasBanner)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                            colorScheme.surface.withValues(alpha: 0.55),
                            colorScheme.surface.withValues(alpha: 0.88),
                          ],
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.all(spacing.lg),
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(
                      children: <Widget>[
                        ProfileAvatar(
                          initial: profile.initial,
                          avatarUrl: profile.avatarUrl,
                        ),
                        SizedBox(height: spacing.md),
                        Text(
                          profile.effectiveDisplayName,
                          style: context.textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: spacing.xs),
                        Text(
                          '@${profile.username}',
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (bioText.isNotEmpty) ...<Widget>[
                          SizedBox(height: spacing.md),
                          Text(
                            bioText,
                            key: const ValueKey<String>('profile-bio-text'),
                            style: context.textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                        ],
                        SizedBox(height: spacing.md),
                        FilledButton.tonalIcon(
                          key: const ValueKey<String>('profile-edit-button'),
                          onPressed: () => context.go(AppRoutes.editProfile),
                          icon: const Icon(Icons.edit_outlined),
                          label: Text(l10n.profileEditButton),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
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
          Card(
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
