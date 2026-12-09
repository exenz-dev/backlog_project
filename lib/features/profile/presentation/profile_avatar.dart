import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.initial,
    this.avatarUrl,
    this.radius,
  });

  final String initial;
  final String? avatarUrl;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = radius ?? context.spacing.xl + context.spacing.sm;
    final url = avatarUrl?.trim();
    final hasImage = url != null && url.isNotEmpty;

    return CircleAvatar(
      radius: effectiveRadius,
      backgroundColor: context.colorScheme.primaryContainer,
      foregroundColor: context.colorScheme.onPrimaryContainer,
      foregroundImage: hasImage ? NetworkImage(url) : null,
      onForegroundImageError: hasImage ? (Object _, StackTrace? _) {} : null,
      child: Text(
        initial,
        style: context.textTheme.headlineMedium?.copyWith(
          color: context.colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }
}
