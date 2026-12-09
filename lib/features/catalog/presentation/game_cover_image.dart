import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

class GameCoverImage extends StatelessWidget {
  const GameCoverImage({
    super.key,
    required this.coverUrl,
    required this.width,
    required this.height,
  });

  final String? coverUrl;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final url = coverUrl?.trim();
    final hasImage = url != null && url.isNotEmpty;

    return ClipRRect(
      borderRadius: BorderRadius.circular(spacing.radiusSm),
      child: Container(
        width: width,
        height: height,
        color: colorScheme.surfaceContainerHighest,
        child: hasImage
            ? Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (BuildContext _, Object _, StackTrace? _) =>
                    _CoverPlaceholder(iconColor: colorScheme.onSurfaceVariant),
              )
            : _CoverPlaceholder(iconColor: colorScheme.onSurfaceVariant),
      ),
    );
  }
}

class _CoverPlaceholder extends StatelessWidget {
  const _CoverPlaceholder({required this.iconColor});

  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(
        Icons.sports_esports_outlined,
        size: context.spacing.iconMd,
        color: iconColor,
      ),
    );
  }
}
