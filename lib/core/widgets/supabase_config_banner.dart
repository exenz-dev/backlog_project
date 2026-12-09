import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/supabase_provider.dart';
import '../l10n/l10n.dart';
import '../theme/theme.dart';

class SupabaseConfigBanner extends ConsumerWidget {
  const SupabaseConfigBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(supabaseStatusProvider);
    if (status.isConfigured) {
      return const SizedBox.shrink();
    }

    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;

    final isError = status.state != SupabaseConnectionState.missingConfig;
    final backgroundColor = isError
        ? colorScheme.errorContainer
        : colorScheme.tertiaryContainer;
    final foregroundColor = isError
        ? colorScheme.onErrorContainer
        : colorScheme.onTertiaryContainer;

    final (String title, String message) = switch (status.state) {
      SupabaseConnectionState.missingConfig => (
        l10n.supabaseMissingConfigTitle,
        l10n.supabaseMissingConfigMessage(status.missingKeys.join(', ')),
      ),
      SupabaseConnectionState.invalidConfig => (
        l10n.supabaseInvalidConfigTitle,
        l10n.supabaseInvalidConfigMessage,
      ),
      SupabaseConnectionState.initializationError => (
        l10n.supabaseInitErrorTitle,
        l10n.supabaseInitErrorMessage,
      ),
      SupabaseConnectionState.configured => ('', ''),
    };

    return Semantics(
      liveRegion: true,
      container: true,
      child: Material(
        color: backgroundColor,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: spacing.md,
              vertical: spacing.sm + spacing.xs,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  isError ? Icons.error_outline : Icons.warning_amber_rounded,
                  color: foregroundColor,
                  size: spacing.iconSm,
                ),
                SizedBox(width: spacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        title,
                        style: context.textTheme.labelLarge?.copyWith(
                          color: foregroundColor,
                        ),
                      ),
                      SizedBox(height: spacing.xs),
                      Text(
                        message,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: foregroundColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
