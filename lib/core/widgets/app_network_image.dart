import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// Devuelve un `ImageProvider` con caché persistente en disco y decodificación
/// redimensionada a los píxeles reales del dispositivo para ahorrar RAM y GPU.
ImageProvider<Object> cachedResizedImageProvider(
  BuildContext context, {
  required String url,
  double? logicalWidth,
  double? logicalHeight,
}) {
  final dpr = MediaQuery.devicePixelRatioOf(context);
  final int? cacheW =
      (logicalWidth != null && logicalWidth.isFinite && logicalWidth > 0)
      ? (logicalWidth * dpr).round().clamp(32, 1600)
      : null;
  final int? cacheH =
      (logicalHeight != null && logicalHeight.isFinite && logicalHeight > 0)
      ? (logicalHeight * dpr).round().clamp(32, 1600)
      : null;

  return ResizeImage.resizeIfNeeded(
    cacheW,
    cacheH,
    CachedNetworkImageProvider(url),
  );
}

/// Imagen remota centralizada con caché en disco (`cached_network_image`) y
/// decodificación ajustada a la densidad de píxeles para scroll fluido a 60–120 fps.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.maxDecodeWidth,
    this.placeholder,
    this.errorWidget,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;
  final double? maxDecodeWidth;
  final Widget? placeholder;
  final Widget? errorWidget;

  int? _resolveMemCacheDimension(double? logicalSize, double dpr) {
    if (logicalSize == null || !logicalSize.isFinite || logicalSize <= 0) {
      return null;
    }
    return (logicalSize * dpr).round().clamp(32, 1600);
  }

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final memCacheWidth = _resolveMemCacheDimension(
      maxDecodeWidth ?? width,
      dpr,
    );
    final memCacheHeight = memCacheWidth == null
        ? _resolveMemCacheDimension(height, dpr)
        : null;

    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      memCacheWidth: memCacheWidth,
      memCacheHeight: memCacheHeight,
      fadeInDuration: const Duration(milliseconds: 120),
      fadeOutDuration: const Duration(milliseconds: 80),
      filterQuality: FilterQuality.medium,
      placeholder: placeholder == null
          ? null
          : (BuildContext _, String _) => placeholder!,
      errorWidget: errorWidget == null
          ? null
          : (BuildContext _, String _, Object _) => errorWidget!,
    );
  }
}
