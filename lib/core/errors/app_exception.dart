/// Typed application exceptions kept separate from UI error messages.
sealed class AppException implements Exception {
  const AppException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

final class DatabaseException extends AppException {
  const DatabaseException(super.message, [super.cause]);
}

final class NetworkException extends AppException {
  const NetworkException(super.message, [super.cause]);
}

final class SyncException extends AppException {
  const SyncException(super.message, [super.cause]);
}

final class ValidationException extends AppException {
  const ValidationException(super.message, [super.cause]);
}
