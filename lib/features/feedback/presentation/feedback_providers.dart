import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/supabase_provider.dart';
import '../data/device_metadata_provider_impl.dart';
import '../data/supabase_feedback_repository.dart';
import '../domain/feedback_models.dart';
import '../domain/feedback_repository.dart';

final feedbackRepositoryProvider = Provider<FeedbackRepository?>((Ref ref) {
  final client = ref.watch(supabaseClientProvider);
  if (client == null) {
    return null;
  }
  return SupabaseFeedbackRepository(client);
});

final deviceMetadataProviderProvider = Provider<DeviceMetadataProvider>(
  (Ref ref) => const PlatformDeviceMetadataProvider(),
);

final feedbackDeviceMetadataProvider =
    FutureProvider.autoDispose<FeedbackDeviceMetadata>((Ref ref) {
      return ref.watch(deviceMetadataProviderProvider).loadMetadata();
    });
