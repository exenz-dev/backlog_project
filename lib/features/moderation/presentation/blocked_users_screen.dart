import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_state_views.dart';
import '../domain/blocked_user.dart';
import 'moderation_controller.dart';

class BlockedUsersScreen extends ConsumerWidget {
  const BlockedUsersScreen({super.key});

  Future<void> _unblock(
    BuildContext context,
    WidgetRef ref,
    BlockedUser user,
  ) async {
    final l10n = context.l10n;
    try {
      await ref
          .read(blockedUsersProvider.notifier)
          .unblockUser(userId: user.blockedId);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(l10n.moderationUnblockedMessage(user.username)),
            ),
          );
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(localizedFailureMessage(error, l10n))),
          );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final blockedAsync = ref.watch(blockedUsersProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.blockedUsersTitle)),
      body: blockedAsync.when(
        loading: () => const LoadingStateView(),
        error: (Object error, StackTrace _) {
          if (error is NetworkFailure) {
            return OfflineStateView(
              onRetry: () => ref.read(blockedUsersProvider.notifier).refresh(),
            );
          }
          return ErrorStateView(
            subtitle: localizedFailureMessage(error, l10n),
            onRetry: () => ref.read(blockedUsersProvider.notifier).refresh(),
          );
        },
        data: (List<BlockedUser> users) {
          if (users.isEmpty) {
            return EmptyStateView(
              icon: Icons.block_outlined,
              title: l10n.blockedUsersEmptyTitle,
              subtitle: l10n.blockedUsersEmptySubtitle,
            );
          }

          return RefreshIndicator(
            onRefresh: () => ref.read(blockedUsersProvider.notifier).refresh(),
            child: ListView.separated(
              key: const ValueKey<String>('blocked-users-list'),
              padding: EdgeInsets.all(spacing.md),
              itemCount: users.length,
              separatorBuilder: (BuildContext _, int _) =>
                  SizedBox(height: spacing.sm),
              itemBuilder: (BuildContext context, int index) {
                final user = users[index];
                return Card(
                  key: ValueKey<String>('blocked-user-card-${user.blockedId}'),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: colorScheme.primaryContainer,
                      foregroundColor: colorScheme.onPrimaryContainer,
                      child: Text(user.initial),
                    ),
                    title: Text(user.effectiveName),
                    subtitle: user.username.isNotEmpty
                        ? Text('@${user.username}')
                        : null,
                    trailing: TextButton(
                      key: ValueKey<String>(
                        'unblock-user-button-${user.blockedId}',
                      ),
                      onPressed: () => _unblock(context, ref, user),
                      child: Text(l10n.moderationUnblockUserAction),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
