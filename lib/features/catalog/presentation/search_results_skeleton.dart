import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';

class SearchResultsSkeleton extends StatefulWidget {
  const SearchResultsSkeleton({super.key, this.itemCount = 6});

  final int itemCount;

  @override
  State<SearchResultsSkeleton> createState() => _SearchResultsSkeletonState();
}

class _SearchResultsSkeletonState extends State<SearchResultsSkeleton>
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

    return Semantics(
      label: context.l10n.stateLoading,
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? _) {
          final pulseColor = Color.lerp(
            colorScheme.surfaceContainerHighest,
            colorScheme.surfaceContainerHigh,
            _controller.value,
          )!;

          return ListView.separated(
            padding: EdgeInsets.all(spacing.md),
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.itemCount,
            separatorBuilder: (BuildContext _, int _) =>
                SizedBox(height: spacing.sm),
            itemBuilder: (BuildContext context, int _) {
              return Card(
                child: Padding(
                  padding: EdgeInsets.all(spacing.sm + spacing.xs),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _SkeletonBox(
                        width: spacing.xl * 2,
                        height: spacing.xl * 2 + spacing.lg,
                        color: pulseColor,
                        radius: spacing.radiusSm,
                      ),
                      SizedBox(width: spacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _SkeletonBox(
                              width: double.infinity,
                              height: spacing.md,
                              color: pulseColor,
                              radius: spacing.xs,
                            ),
                            SizedBox(height: spacing.sm),
                            _SkeletonBox(
                              width: spacing.xl * 4,
                              height: spacing.sm + spacing.xs,
                              color: pulseColor,
                              radius: spacing.xs,
                            ),
                            SizedBox(height: spacing.md),
                            _SkeletonBox(
                              width: spacing.xl * 5,
                              height: spacing.sm + spacing.xs,
                              color: pulseColor,
                              radius: spacing.xs,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({
    required this.width,
    required this.height,
    required this.color,
    required this.radius,
  });

  final double width;
  final double height;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
