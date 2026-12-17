import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import '../domain/feedback_models.dart';
import '../domain/feedback_repository.dart';

class SupabaseFeedbackRepository implements FeedbackRepository {
  const SupabaseFeedbackRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> submitFeedback(FeedbackSubmission submission) async {
    final trimmed = submission.description.trim();
    if (trimmed.isEmpty ||
        trimmed.length > FeedbackSubmission.maxDescriptionLength) {
      throw const FeedbackFailure(code: FeedbackFailureCode.invalidDescription);
    }

    if (_client.auth.currentSession == null) {
      throw const AuthFailure(code: AuthFailureCode.unauthenticated);
    }

    try {
      final response = await _client.functions.invoke(
        'send-feedback',
        method: HttpMethod.post,
        body: <String, dynamic>{
          'type': submission.type.apiKey,
          'description': trimmed,
          'appVersion': submission.metadata.appVersion,
          'os': submission.metadata.os,
          'device': submission.metadata.device,
        },
      );

      if (response.status < 200 || response.status >= 300) {
        final data = response.data is Map
            ? Map<String, dynamic>.from(response.data as Map)
            : const <String, dynamic>{};
        throw _mapStatusFailure(response.status, data['error'] as String?);
      }
    } on AppFailure {
      rethrow;
    } catch (error) {
      throw mapFeedbackException(error);
    }
  }
}

AppFailure _mapStatusFailure(int status, String? errorCode) {
  final code = (errorCode ?? '').toLowerCase().trim();
  if (status == 401 || code == 'unauthenticated') {
    return const AuthFailure(code: AuthFailureCode.unauthenticated);
  }
  if (status == 429 || code == 'daily_limit_reached') {
    return const FeedbackFailure(code: FeedbackFailureCode.dailyLimitReached);
  }
  if (status == 503 || code == 'feedback_not_configured') {
    return const FeedbackFailure(code: FeedbackFailureCode.serviceNotConfigured);
  }
  if (status == 502 || code == 'email_delivery_failed') {
    return const FeedbackFailure(code: FeedbackFailureCode.deliveryFailed);
  }
  if (status == 400 ||
      code == 'invalid_description' ||
      code == 'invalid_type') {
    return const FeedbackFailure(code: FeedbackFailureCode.invalidDescription);
  }
  return FeedbackFailure(
    code: FeedbackFailureCode.unknown,
    message: errorCode ?? 'HTTP $status',
  );
}

AppFailure mapFeedbackException(Object error) {
  if (error is AppFailure) {
    return error;
  }
  if (error is SocketException ||
      error is TimeoutException ||
      error.runtimeType.toString().contains('ClientException')) {
    return NetworkFailure(message: error.toString(), cause: error);
  }
  if (error is FunctionException) {
    String? errorCode;
    final details = error.details;
    if (details is Map) {
      errorCode = details['error']?.toString();
    }
    return _mapStatusFailure(error.status, errorCode);
  }
  return FeedbackFailure(
    code: FeedbackFailureCode.unknown,
    message: error.toString(),
    cause: error,
  );
}
