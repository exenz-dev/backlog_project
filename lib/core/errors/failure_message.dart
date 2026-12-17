import '../l10n/l10n.dart';
import 'app_failure.dart';

String localizedFailureMessage(Object error, AppLocalizations l10n) {
  if (error is NetworkFailure) {
    return l10n.stateOfflineSubtitle;
  }
  if (error is AuthFailure) {
    return switch (error.code) {
      AuthFailureCode.usernameAlreadyTaken => l10n.authErrorUsernameTaken,
      AuthFailureCode.emailAlreadyInUse => l10n.authErrorEmailInUse,
      AuthFailureCode.invalidCredentials => l10n.authErrorInvalidCredentials,
      AuthFailureCode.invalidPassword => l10n.authErrorInvalidPassword,
      AuthFailureCode.invalidUsername => l10n.validationUsernameInvalid,
      AuthFailureCode.weakPassword => l10n.validationPasswordTooShort,
      AuthFailureCode.rateLimited => l10n.authErrorRateLimited,
      AuthFailureCode.unauthenticated => l10n.authErrorUnauthenticated,
      AuthFailureCode.notConfigured => l10n.authErrorSupabaseNotConfigured,
      AuthFailureCode.unknown => l10n.authErrorGeneric,
    };
  }
  if (error is CatalogFailure) {
    return switch (error.code) {
      CatalogFailureCode.serviceNotConfigured => l10n.catalogErrorNotConfigured,
      CatalogFailureCode.serviceUnavailable => l10n.catalogErrorIgdbUnavailable,
      CatalogFailureCode.notFound => l10n.catalogErrorGameNotFound,
      CatalogFailureCode.unknown => l10n.stateErrorSubtitle,
    };
  }
  if (error is ListsFailure) {
    return switch (error.code) {
      ListsFailureCode.duplicateName => l10n.listsErrorDuplicateName,
      ListsFailureCode.fixedListProtected => l10n.listsErrorFixedProtected,
      ListsFailureCode.exclusiveConflict => l10n.listsErrorExclusiveConflict,
      ListsFailureCode.notFound => l10n.listsErrorNotFound,
      ListsFailureCode.offlineWriteRejected => l10n.listsErrorOfflineWrite,
      ListsFailureCode.unknown => l10n.stateErrorSubtitle,
    };
  }
  if (error is ReviewsFailure) {
    return switch (error.code) {
      ReviewsFailureCode.gameNotFinished => l10n.reviewsErrorGameNotFinished,
      ReviewsFailureCode.invalidRating => l10n.reviewsErrorInvalidRating,
      ReviewsFailureCode.bodyTooLong => l10n.reviewsErrorBodyTooLong,
      ReviewsFailureCode.duplicateReview => l10n.reviewsErrorDuplicate,
      ReviewsFailureCode.notFound => l10n.reviewsErrorNotFound,
      ReviewsFailureCode.unknown => l10n.stateErrorSubtitle,
    };
  }
  if (error is ModerationFailure) {
    return switch (error.code) {
      ModerationFailureCode.alreadyReported =>
        l10n.moderationErrorAlreadyReported,
      ModerationFailureCode.cannotReportOwnContent =>
        l10n.moderationErrorCannotReportOwn,
      ModerationFailureCode.cannotBlockSelf =>
        l10n.moderationErrorCannotBlockSelf,
      ModerationFailureCode.invalidReason => l10n.moderationErrorInvalidReason,
      ModerationFailureCode.unknown => l10n.stateErrorSubtitle,
    };
  }
  if (error is FeedbackFailure) {
    return switch (error.code) {
      FeedbackFailureCode.invalidDescription => l10n.feedbackDescriptionRequired,
      FeedbackFailureCode.dailyLimitReached => l10n.feedbackErrorDailyLimit,
      FeedbackFailureCode.serviceNotConfigured =>
        l10n.feedbackErrorNotConfigured,
      FeedbackFailureCode.deliveryFailed => l10n.feedbackErrorDeliveryFailed,
      FeedbackFailureCode.unknown => l10n.stateErrorSubtitle,
    };
  }
  if (error is ValidationFailure) {
    return error.message.isNotEmpty ? error.message : l10n.authErrorGeneric;
  }
  if (error is StorageFailure) {
    return error.message.isNotEmpty ? error.message : l10n.authErrorGeneric;
  }
  return l10n.authErrorGeneric;
}
