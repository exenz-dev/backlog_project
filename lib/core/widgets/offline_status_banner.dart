import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../network/connectivity_status.dart';
import '../theme/theme.dart';

/// Barra global sutil que aparece automáticamente cuando se detecta pérdida de conexión.
class OfflineStatusBanner extends ConsumerStatefulWidget {
  const OfflineStatusBanner({super.key});

  @override
  ConsumerState<OfflineStatusBanner> createState() =>
      _OfflineStatusBannerState();
}

class _OfflineStatusBannerState extends ConsumerState<OfflineStatusBanner> {
  bool _checking = false;

  Future<void> _retry() async {
    if (_checking) {
      return;
    }
    setState(() => _checking = true);
    try {
      await ref.read(connectivityStatusProvider.notifier).checkNow();
    } finally {
      if (mounted) {
        setState(() => _checking = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = ref.watch(connectivityStatusProvider);
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;

    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      child: isOnline
          ? const SizedBox.shrink()
          : Material(
              key: const ValueKey<String>('global-offline-banner'),
              color: colorScheme.errorContainer,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: spacing.md,
                    vertical: spacing.xs,
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.wifi_off_outlined,
                        size: spacing.iconSm,
                        color: colorScheme.onErrorContainer,
                      ),
                      SizedBox(width: spacing.sm),
                      Expanded(
                        child: Text(
                          l10n.globalOfflineBannerMessage,
                          style: context.textTheme.labelMedium?.copyWith(
                            color: colorScheme.onErrorContainer,
                          ),
                        ),
                      ),
                      if (_checking)
                        Padding(
                          padding: EdgeInsets.all(spacing.xs),
                          child: SizedBox(
                            width: spacing.md,
                            height: spacing.md,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colorScheme.onErrorContainer,
                            ),
                          ),
                        )
                      else
                        IconButton(
                          key: const ValueKey<String>(
                            'global-offline-retry-button',
                          ),
                          visualDensity: VisualDensity.compact,
                          tooltip: l10n.globalOfflineRetryTooltip,
                          icon: Icon(
                            Icons.refresh,
                            size: spacing.iconSm,
                            color: colorScheme.onErrorContainer,
                          ),
                          onPressed: _retry,
                        ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
