abstract class AppException implements Exception {
  final String message;
  final StackTrace? stackTrace;

  const AppException(this.message, [this.stackTrace]);

  @override
  String toString() => '$runtimeType: $message';
}

class ServerException extends AppException {
  const ServerException([
    super.message = 'Server error occurred',
    super.stackTrace,
  ]);
}

class CacheException extends AppException {
  const CacheException([
    super.message = 'Cache error occurred',
    super.stackTrace,
  ]);
}

class TimeoutException extends AppException {
  const TimeoutException([
    super.message = 'Request timed out',
    super.stackTrace,
  ]);
}

class NetworkException extends AppException {
  const NetworkException([
    super.message = 'No internet connection',
    super.stackTrace,
  ]);
}

class ValidationException extends AppException {
  const ValidationException([
    super.message = 'Invalid data provided',
    super.stackTrace,
  ]);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([
    super.message = 'Unauthorized access',
    super.stackTrace,
  ]);
}

class NotFoundException extends AppException {
  const NotFoundException([
    super.message = 'Resource not found',
    super.stackTrace,
  ]);
}
