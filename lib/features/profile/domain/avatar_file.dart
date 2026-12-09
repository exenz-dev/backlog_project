import 'package:flutter/foundation.dart';

@immutable
class AvatarFile {
  const AvatarFile({
    required this.bytes,
    required this.fileName,
    required this.mimeType,
  });

  final Uint8List bytes;
  final String fileName;
  final String mimeType;
}
