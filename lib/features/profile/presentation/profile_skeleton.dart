import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

/// Esqueleto animado para el estado de carga de Perfil y Perfil público (RNF-11).
class ProfileSkeleton extends StatefulWidget {
  const ProfileSkeleton({super.key});

  @override
  State<ProfileSkeleton> createState() => _ProfileSkeletonState();
}

class _ProfileSkeletonState extends State<ProfileSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;

    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? _) {
        final baseColor = colorScheme.surfaceContainerHighest;
        final highlightColor = colorScheme.surfaceContainerHigh;
        final fill = Color.lerp(baseColor, highlightColor, _controller.value)!;

        Widget bar({double? width, required double height}) {
          return Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(spacing.radiusSm),
            ),
          );
        }

        return ListView(
          key: const ValueKey<String>('profile-loading-skeleton'),
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.all(spacing.md),
          children: <Widget>[
            Card(
              child: Padding(
                padding: EdgeInsets.all(spacing.lg),
                child: Column(
                  children: <Widget>[
                    Container(
                      width: spacing.xl * 2 + spacing.md,
                      height: spacing.xl * 2 + spacing.md,
                      decoration: BoxDecoration(
                        color: fill,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(height: spacing.md),
                    bar(width: 160, height: 22),
                    SizedBox(height: spacing.xs),
                    bar(width: 110, height: 14),
                    SizedBox(height: spacing.md),
                    bar(width: 220, height: 14),
                    SizedBox(height: spacing.md),
                    bar(width: 140, height: 36),
                  ],
                ),
              ),
            ),
            SizedBox(height: spacing.md),
            Row(
              children: <Widget>[
                Expanded(child: bar(height: 32)),
                SizedBox(width: spacing.sm),
                Expanded(child: bar(height: 32)),
                SizedBox(width: spacing.sm),
                Expanded(child: bar(height: 32)),
              ],
            ),
            SizedBox(height: spacing.lg),
            bar(width: 120, height: 16),
            SizedBox(height: spacing.sm),
            for (var i = 0; i < 2; i++) ...<Widget>[
              Card(
                child: Padding(
                  padding: EdgeInsets.all(spacing.md),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: spacing.xl + spacing.xs,
                        height: spacing.xl + spacing.xs,
                        decoration: BoxDecoration(
                          color: fill,
                          borderRadius: BorderRadius.circular(spacing.radiusMd),
                        ),
                      ),
                      SizedBox(width: spacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            bar(width: 150, height: 16),
                            SizedBox(height: spacing.xs),
                            bar(width: 90, height: 12),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: spacing.sm),
            ],
          ],
        );
      },
    );
  }
}
