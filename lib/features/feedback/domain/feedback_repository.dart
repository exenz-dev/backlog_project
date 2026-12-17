import 'feedback_models.dart';

abstract interface class FeedbackRepository {
  Future<void> submitFeedback(FeedbackSubmission submission);
}

abstract interface class DeviceMetadataProvider {
  Future<FeedbackDeviceMetadata> loadMetadata();
}
