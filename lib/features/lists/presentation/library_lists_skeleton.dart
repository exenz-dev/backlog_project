import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

/// Esqueleto animado para el estado de carga de Mi biblioteca (RNF-11).
class LibraryListsSkeleton extends StatefulWidget {
  const LibraryListsSkeleton({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  State<LibraryListsSkeleton> createState() => _LibraryListsSkeletonState();
}

class _LibraryListsSkeletonState extends State<LibraryListsSkeleton>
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
        final color = Color.lerp(
          colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
          colorScheme.surfaceContainerHighest,
          _controller.value,
        )!;

        return ExcludeSemantics(
          child: ListView.separated(
            key: const ValueKey<String>('library-lists-skeleton'),
            padding: EdgeInsets.all(spacing.md),
            itemCount: widget.itemCount,
            separatorBuilder: (BuildContext _, int _) =>
                SizedBox(height: spacing.sm),
            itemBuilder: (BuildContext context, int _) {
              return Card(
                child: Padding(
                  padding: EdgeInsets.all(spacing.md),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: spacing.xl + spacing.sm,
                        height: spacing.xl + spacing.sm,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(spacing.radiusMd),
                        ),
                      ),
                      SizedBox(width: spacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Container(
                              height: 16,
                              width: 140,
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(
                                  spacing.radiusSm,
                                ),
                              ),
                            ),
                            SizedBox(height: spacing.sm),
                            Container(
                              height: 12,
                              width: 96,
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(
                                  spacing.radiusSm,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
