sealed class AppFailure {
  const AppFailure({required this.message, this.cause});

  final String message;
  final Object? cause;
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
