import 'package:flutter/foundation.dart';

enum FeedbackType {
  bug('bug'),
  suggestion('suggestion');

  const FeedbackType(this.apiKey);

  final String apiKey;
}

@immutable
class FeedbackDeviceMetadata {
  const FeedbackDeviceMetadata({
    required this.appVersion,
    required this.os,
    required this.device,
  });

  final String appVersion;
  final String os;
  final String device;
}

@immutable
class FeedbackSubmission {
  const FeedbackSubmission({
    required this.type,
    required this.description,
    required this.metadata,
  });

  static const int maxDescriptionLength = 2000;

  final FeedbackType type;
  final String description;
  final FeedbackDeviceMetadata metadata;
}
