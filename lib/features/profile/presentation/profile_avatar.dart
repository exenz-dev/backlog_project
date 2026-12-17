import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_network_image.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.initial,
    this.avatarUrl,
    this.imageBytes,
    this.radius,
  });

  final String initial;
  final String? avatarUrl;
  final Uint8List? imageBytes;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = radius ?? context.spacing.xl + context.spacing.sm;
    final url = avatarUrl?.trim();
    final ImageProvider<Object>? foregroundImage;
    if (imageBytes != null) {
      foregroundImage = MemoryImage(imageBytes!);
    } else if (url != null && url.isNotEmpty) {
      foregroundImage = cachedResizedImageProvider(
        context,
        url: url,
        logicalWidth: effectiveRadius * 2,
      );
    } else {
      foregroundImage = null;
    }

    return CircleAvatar(
      radius: effectiveRadius,
      backgroundColor: context.colorScheme.primaryContainer,
      foregroundColor: context.colorScheme.onPrimaryContainer,
      foregroundImage: foregroundImage,
      onForegroundImageError: foregroundImage != null
          ? (Object _, StackTrace? _) {}
          : null,
      child: Text(
        initial,
        style: context.textTheme.headlineMedium?.copyWith(
          color: context.colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }
}
