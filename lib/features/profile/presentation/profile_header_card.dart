import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../domain/user_profile.dart';
import 'profile_avatar.dart';

abstract final class ProfileBannerSpec {
  /// Relación de aspecto compartida entre la tarjeta del perfil,
  /// la previsualización en Editar perfil y el recortador de banner.
  static const double aspectRatio = 4 / 3;
  static const int outputWidth = 1200;
  static const int outputHeight = 900;
}

class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({
    super.key,
    required this.profile,
    this.action,
    this.isBannerLoading = false,
    this.showBannerPlaceholderIcon = false,
  });

  final UserProfile profile;
  final Widget? action;
  final bool isBannerLoading;
  final bool showBannerPlaceholderIcon;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bannerUrl = profile.bannerUrl?.trim();
    final hasBanner = bannerUrl != null && bannerUrl.isNotEmpty;
    final bioText = profile.bio.trim();

    final Color primaryTextColor = hasBanner && !isDark
        ? colorScheme.onInverseSurface
        : colorScheme.onSurface;
    final Color secondaryTextColor = hasBanner
        ? (isDark
              ? colorScheme.onSurface
              : colorScheme.onInverseSurface.withValues(alpha: 0.9))
        : colorScheme.onSurfaceVariant;
    final List<Shadow>? bannerTextShadows = hasBanner && !isDark
        ? <Shadow>[
            Shadow(
              color: colorScheme.scrim.withValues(alpha: 0.45),
              blurRadius: 4,
            ),
          ]
        : null;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 360.0;
        final minCardHeight = width / ProfileBannerSpec.aspectRatio;

        return Card(
          key: const ValueKey<String>('profile-header-card'),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minCardHeight),
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                if (hasBanner)
                  Positioned.fill(
                    child: Image.network(
                      bannerUrl,
                      key: const ValueKey<String>('profile-banner-image'),
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                      errorBuilder: (
                        BuildContext _,
                        Object _,
                        StackTrace? _,
                      ) =>
                          const SizedBox.shrink(),
                    ),
                  )
                else if (showBannerPlaceholderIcon)
                  Positioned.fill(
                    child: Container(
                      color: colorScheme.surfaceContainerHighest,
                      alignment: Alignment.topRight,
                      padding: EdgeInsets.all(spacing.md),
                      child: Icon(
                        Icons.panorama_outlined,
                        size: spacing.iconMd,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                if (hasBanner)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const <double>[0.0, 0.45, 1.0],
                          colors: isDark
                              ? <Color>[
                                  colorScheme.surface.withValues(alpha: 0.18),
                                  colorScheme.surface.withValues(alpha: 0.58),
                                  colorScheme.surface.withValues(alpha: 0.88),
                                ]
                              : <Color>[
                                  colorScheme.scrim.withValues(alpha: 0.12),
                                  colorScheme.scrim.withValues(alpha: 0.42),
                                  colorScheme.scrim.withValues(alpha: 0.76),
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
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        ProfileAvatar(
                          initial: profile.initial,
                          avatarUrl: profile.avatarUrl,
                        ),
                        SizedBox(height: spacing.md),
                        Text(
                          profile.effectiveDisplayName,
                          style: context.textTheme.headlineSmall?.copyWith(
                            color: primaryTextColor,
                            shadows: bannerTextShadows,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: spacing.xs),
                        Text(
                          '@${profile.username}',
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: secondaryTextColor,
                            shadows: bannerTextShadows,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (bioText.isNotEmpty) ...<Widget>[
                          SizedBox(height: spacing.md),
                          Text(
                            bioText,
                            key: const ValueKey<String>('profile-bio-text'),
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: primaryTextColor,
                              shadows: bannerTextShadows,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                        if (action != null) ...<Widget>[
                          SizedBox(height: spacing.md),
                          action!,
                        ],
                      ],
                    ),
                  ),
                ),
                if (isBannerLoading)
                  Positioned.fill(
                    child: Container(
                      color: colorScheme.surface.withValues(alpha: 0.6),
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
