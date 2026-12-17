enum AuthFailureCode {
  invalidCredentials,
  invalidPassword,
  emailAlreadyInUse,
  usernameAlreadyTaken,
  invalidUsername,
  weakPassword,
  rateLimited,
  unauthenticated,
  notConfigured,
  unknown,
}

enum CatalogFailureCode {
  serviceNotConfigured,
  serviceUnavailable,
  notFound,
  unknown,
}

enum ListsFailureCode {
  duplicateName,
  fixedListProtected,
  exclusiveConflict,
  notFound,
  offlineWriteRejected,
  unknown,
}

enum ReviewsFailureCode {
  gameNotFinished,
  invalidRating,
  bodyTooLong,
  duplicateReview,
  notFound,
  unknown,
}

enum ModerationFailureCode {
  alreadyReported,
  cannotReportOwnContent,
  cannotBlockSelf,
  invalidReason,
  unknown,
}

enum FeedbackFailureCode {
  invalidDescription,
  dailyLimitReached,
  serviceNotConfigured,
  deliveryFailed,
  unknown,
}

sealed class AppFailure implements Exception {
  const AppFailure({required this.message, this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => '$runtimeType($message)';
}

final class AuthFailure extends AppFailure {
  const AuthFailure({
    required this.code,
    super.message = '',
    super.cause,
  });

  final AuthFailureCode code;
}

final class CatalogFailure extends AppFailure {
  const CatalogFailure({
    required this.code,
    super.message = '',
    super.cause,
  });

  final CatalogFailureCode code;
}

final class ListsFailure extends AppFailure {
  const ListsFailure({
    required this.code,
    super.message = '',
    super.cause,
  });

  final ListsFailureCode code;
}

final class ReviewsFailure extends AppFailure {
  const ReviewsFailure({
    required this.code,
    super.message = '',
    super.cause,
  });

  final ReviewsFailureCode code;
}

final class ModerationFailure extends AppFailure {
  const ModerationFailure({
    required this.code,
    super.message = '',
    super.cause,
  });

  final ModerationFailureCode code;
}

final class FeedbackFailure extends AppFailure {
  const FeedbackFailure({
    required this.code,
    super.message = '',
    super.cause,
  });

  final FeedbackFailureCode code;
}

final class ValidationFailure extends AppFailure {
  const ValidationFailure({required super.message, super.cause});
}

final class StorageFailure extends AppFailure {
  const StorageFailure({required super.message, super.cause});
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure({required super.message, super.cause});
}

final class ServerFailure extends AppFailure {
  const ServerFailure({required super.message, super.cause});
}

final class CacheFailure extends AppFailure {
  const CacheFailure({required super.message, super.cause});
}

final class ConfigurationFailure extends AppFailure {
  const ConfigurationFailure({required super.message, super.cause});
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure({required super.message, super.cause});
}
