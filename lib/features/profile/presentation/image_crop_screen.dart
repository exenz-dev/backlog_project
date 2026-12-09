import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/app_state_views.dart';

class ImageCropScreen extends StatefulWidget {
  const ImageCropScreen({
    super.key,
    required this.imageBytes,
    required this.title,
    required this.aspectRatio,
    required this.outputWidth,
    required this.outputHeight,
    this.isCircular = false,
  });

  final Uint8List imageBytes;
  final String title;
  final double aspectRatio;
  final int outputWidth;
  final int outputHeight;
  final bool isCircular;

  @override
  State<ImageCropScreen> createState() => _ImageCropScreenState();
}

class _ImageCropScreenState extends State<ImageCropScreen> {
  static const double _minScale = 1.0;
  static const double _maxScale = 4.0;
  static const double _doubleTapScale = 2.0;

  final TransformationController _transformationController =
      TransformationController();

  late Uint8List _displayBytes;
  ui.Image? _decodedImage;
  bool _loadFailed = false;
  bool _exporting = false;
  bool _rotating = false;
  bool _initialTransformSet = false;
  Size _lastViewportSize = Size.zero;
  double _currentScale = _minScale;

  @override
  void initState() {
    super.initState();
    _displayBytes = widget.imageBytes;
    _transformationController.addListener(_onTransformChanged);
    _decodeImage(_displayBytes);
  }

  @override
  void dispose() {
    _decodedImage?.dispose();
    _transformationController.removeListener(_onTransformChanged);
    _transformationController.dispose();
    super.dispose();
  }

  void _onTransformChanged() {
    final scale = _transformationController.value
        .getMaxScaleOnAxis()
        .clamp(_minScale, _maxScale);
    if ((scale - _currentScale).abs() > 0.01 && mounted) {
      setState(() {
        _currentScale = scale;
      });
    }
  }

  Future<void> _decodeImage(Uint8List bytes) async {
    try {
      final completer = Completer<ui.Image>();
      ui.decodeImageFromList(bytes, completer.complete);
      final decoded = await completer.future;
      if (!mounted) {
        decoded.dispose();
        return;
      }
      _decodedImage?.dispose();
      setState(() {
        _decodedImage = decoded;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loadFailed = true;
        });
      }
    }
  }

  Size _fittedImageSize(Size viewportSize, ui.Image image) {
    final coverScale = math.max(
      viewportSize.width / image.width,
      viewportSize.height / image.height,
    );
    return Size(image.width * coverScale, image.height * coverScale);
  }

  void _centerTransform(Size viewportSize, ui.Image image) {
    final fitted = _fittedImageSize(viewportSize, image);
    final dx = -(fitted.width - viewportSize.width) / 2;
    final dy = -(fitted.height - viewportSize.height) / 2;
    _transformationController.value = Matrix4.translationValues(dx, dy, 0);
    _currentScale = _minScale;
  }

  void _setScale(double targetScale) {
    final image = _decodedImage;
    if (image == null || _lastViewportSize == Size.zero) {
      return;
    }

    final clampedScale = targetScale.clamp(_minScale, _maxScale);
    final current = _transformationController.value;
    final oldScale = current.getMaxScaleOnAxis();
    final oldTx = current.storage[12];
    final oldTy = current.storage[13];

    final centerX = _lastViewportSize.width / 2;
    final centerY = _lastViewportSize.height / 2;

    final contentCenterX = (centerX - oldTx) / oldScale;
    final contentCenterY = (centerY - oldTy) / oldScale;

    final fitted = _fittedImageSize(_lastViewportSize, image);
    final minTx = _lastViewportSize.width - fitted.width * clampedScale;
    final minTy = _lastViewportSize.height - fitted.height * clampedScale;

    final newTx = (centerX - contentCenterX * clampedScale).clamp(minTx, 0.0);
    final newTy = (centerY - contentCenterY * clampedScale).clamp(minTy, 0.0);

    final matrix = Matrix4.identity();
    matrix.storage[0] = clampedScale;
    matrix.storage[5] = clampedScale;
    matrix.storage[12] = newTx;
    matrix.storage[13] = newTy;

    _transformationController.value = matrix;
    setState(() {
      _currentScale = clampedScale;
    });
  }

  void _toggleDoubleTapZoom() {
    if (_rotating || _exporting) {
      return;
    }
    final nextScale = _currentScale < 1.5 ? _doubleTapScale : _minScale;
    _setScale(nextScale);
  }

  void _resetCrop() {
    final image = _decodedImage;
    if (image == null || _lastViewportSize == Size.zero) {
      return;
    }
    setState(() {
      _centerTransform(_lastViewportSize, image);
    });
  }

  Future<void> _rotateClockwise() async {
    final image = _decodedImage;
    if (image == null || _rotating || _exporting) {
      return;
    }

    setState(() {
      _rotating = true;
    });

    try {
      final newWidth = image.height;
      final newHeight = image.width;

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.translate(newWidth.toDouble(), 0);
      canvas.rotate(math.pi / 2);
      canvas.drawImage(
        image,
        Offset.zero,
        Paint()..filterQuality = FilterQuality.high,
      );

      final picture = recorder.endRecording();
      final rotatedImage = await picture.toImage(newWidth, newHeight);
      final byteData = await rotatedImage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      picture.dispose();

      if (!mounted || byteData == null) {
        rotatedImage.dispose();
        return;
      }

      image.dispose();
      setState(() {
        _decodedImage = rotatedImage;
        _displayBytes = byteData.buffer.asUint8List();
        _initialTransformSet = false;
        _rotating = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _rotating = false;
        });
      }
    }
  }

  Future<void> _applyCrop() async {
    final image = _decodedImage;
    if (image == null ||
        _lastViewportSize == Size.zero ||
        _exporting ||
        _rotating) {
      return;
    }

    setState(() {
      _exporting = true;
    });

    try {
      final coverScale = math.max(
        _lastViewportSize.width / image.width,
        _lastViewportSize.height / image.height,
      );
      final matrix = _transformationController.value;
      final scale = matrix.getMaxScaleOnAxis();
      final tx = matrix.storage[12];
      final ty = matrix.storage[13];

      final rawWidth = (_lastViewportSize.width / scale) / coverScale;
      final rawHeight = (_lastViewportSize.height / scale) / coverScale;
      final srcWidth = rawWidth.clamp(1.0, image.width.toDouble()).toDouble();
      final srcHeight = rawHeight
          .clamp(1.0, image.height.toDouble())
          .toDouble();
      final srcLeft = ((-tx / scale) / coverScale)
          .clamp(0.0, math.max(0.0, image.width - srcWidth))
          .toDouble();
      final srcTop = ((-ty / scale) / coverScale)
          .clamp(0.0, math.max(0.0, image.height - srcHeight))
          .toDouble();

      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(srcLeft, srcTop, srcWidth, srcHeight),
        Rect.fromLTWH(
          0,
          0,
          widget.outputWidth.toDouble(),
          widget.outputHeight.toDouble(),
        ),
        Paint()..filterQuality = FilterQuality.high,
      );

      final picture = recorder.endRecording();
      final croppedImage = await picture.toImage(
        widget.outputWidth,
        widget.outputHeight,
      );
      final byteData = await croppedImage.toByteData(
        format: ui.ImageByteFormat.png,
      );
      croppedImage.dispose();
      picture.dispose();

      if (!mounted) {
        return;
      }

      if (byteData == null) {
        setState(() {
          _exporting = false;
        });
        return;
      }

      Navigator.of(context).pop(byteData.buffer.asUint8List());
    } catch (_) {
      if (mounted) {
        setState(() {
          _exporting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colorScheme = context.colorScheme;
    final busy = _exporting || _rotating;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: <Widget>[
          TextButton(
            key: const ValueKey<String>('image-crop-apply-button'),
            onPressed: _decodedImage == null || busy ? null : _applyCrop,
            child: _exporting
                ? SizedBox(
                    width: spacing.iconSm,
                    height: spacing.iconSm,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.imageCropApplyButton),
          ),
        ],
      ),
      body: _loadFailed
          ? ErrorStateView(subtitle: l10n.imageCropErrorLoad)
          : _decodedImage == null
          ? const LoadingStateView()
          : SafeArea(
              child: Column(
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      spacing.md,
                      spacing.sm,
                      spacing.md,
                      spacing.sm,
                    ),
                    child: Text(
                      l10n.imageCropInstructions,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (BuildContext context, BoxConstraints constraints) {
                        final maxW = math.max(
                          120.0,
                          constraints.maxWidth - spacing.lg * 2,
                        );
                        final maxH = math.max(
                          120.0,
                          constraints.maxHeight - spacing.lg * 2,
                        );

                        double cropW = maxW;
                        double cropH = cropW / widget.aspectRatio;
                        if (cropH > maxH) {
                          cropH = maxH;
                          cropW = cropH * widget.aspectRatio;
                        }
                        final viewportSize = Size(cropW, cropH);
                        final fitted = _fittedImageSize(
                          viewportSize,
                          _decodedImage!,
                        );

                        if (!_initialTransformSet ||
                            (_lastViewportSize.width - viewportSize.width)
                                    .abs() >
                                1 ||
                            (_lastViewportSize.height - viewportSize.height)
                                    .abs() >
                                1) {
                          _lastViewportSize = viewportSize;
                          _initialTransformSet = true;
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted && _decodedImage != null) {
                              _centerTransform(viewportSize, _decodedImage!);
                            }
                          });
                        }

                        final viewer = GestureDetector(
                          key: const ValueKey<String>('image-crop-viewport'),
                          onDoubleTap: _toggleDoubleTapZoom,
                          child: SizedBox(
                            width: viewportSize.width,
                            height: viewportSize.height,
                            child: InteractiveViewer(
                              transformationController:
                                  _transformationController,
                              constrained: false,
                              minScale: _minScale,
                              maxScale: _maxScale,
                              boundaryMargin: EdgeInsets.zero,
                              child: SizedBox(
                                width: fitted.width,
                                height: fitted.height,
                                child: Image.memory(
                                  _displayBytes,
                                  fit: BoxFit.fill,
                                  gaplessPlayback: true,
                                ),
                              ),
                            ),
                          ),
                        );

                        return Center(
                          child: Container(
                            decoration: BoxDecoration(
                              shape: widget.isCircular
                                  ? BoxShape.circle
                                  : BoxShape.rectangle,
                              borderRadius: widget.isCircular
                                  ? null
                                  : BorderRadius.circular(spacing.radiusMd),
                              border: Border.all(
                                color: colorScheme.primary,
                                width: 2,
                              ),
                            ),
                            child: widget.isCircular
                                ? ClipOval(child: viewer)
                                : ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                      spacing.radiusMd,
                                    ),
                                    child: viewer,
                                  ),
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(spacing.md),
                    child: Card(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: spacing.sm,
                          vertical: spacing.xs,
                        ),
                        child: Row(
                          children: <Widget>[
                            IconButton(
                              key: const ValueKey<String>(
                                'image-crop-zoom-out-button',
                              ),
                              tooltip: l10n.imageCropZoomOutTooltip,
                              icon: const Icon(Icons.zoom_out_outlined),
                              onPressed: busy || _currentScale <= _minScale
                                  ? null
                                  : () => _setScale(_currentScale - 0.25),
                            ),
                            Expanded(
                              child: Slider(
                                key: const ValueKey<String>(
                                  'image-crop-zoom-slider',
                                ),
                                value: _currentScale,
                                min: _minScale,
                                max: _maxScale,
                                onChanged: busy ? null : _setScale,
                              ),
                            ),
                            IconButton(
                              key: const ValueKey<String>(
                                'image-crop-zoom-in-button',
                              ),
                              tooltip: l10n.imageCropZoomInTooltip,
                              icon: const Icon(Icons.zoom_in_outlined),
                              onPressed: busy || _currentScale >= _maxScale
                                  ? null
                                  : () => _setScale(_currentScale + 0.25),
                            ),
                            IconButton(
                              key: const ValueKey<String>(
                                'image-crop-rotate-button',
                              ),
                              tooltip: l10n.imageCropRotateTooltip,
                              icon: const Icon(Icons.rotate_right_outlined),
                              onPressed: busy ? null : _rotateClockwise,
                            ),
                            IconButton(
                              key: const ValueKey<String>(
                                'image-crop-reset-button',
                              ),
                              tooltip: l10n.imageCropResetTooltip,
                              icon: const Icon(Icons.restart_alt_outlined),
                              onPressed: busy ? null : _resetCrop,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
