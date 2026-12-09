import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

class ListEntryCover extends StatelessWidget {
  const ListEntryCover({
    super.key,
    this.coverUrl,
    this.width = 52,
    this.height = 70,
  });

  final String? coverUrl;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final url = coverUrl?.trim();
    final hasCover = url != null && url.isNotEmpty;

    return ClipRRect(
      borderRadius: BorderRadius.circular(spacing.radiusSm),
      child: Container(
        width: width,
        height: height,
        color: colorScheme.surfaceContainerHighest,
        child: hasCover
            ? Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (BuildContext _, Object _, StackTrace? _) =>
                    _placeholder(context),
              )
            : _placeholder(context),
      ),
    );
  }

  Widget _placeholder(BuildContext context) {
    return Center(
      child: Icon(
        Icons.sports_esports_outlined,
        size: context.spacing.iconSm,
        color: context.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
