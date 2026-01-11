import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final StackTrace? stackTrace;

  const Failure(this.message, [this.stackTrace]);

  @override
  List<Object?> get props => [message, stackTrace];

  @override
  String toString() => '$runtimeType: $message';
}

class ServerFailure extends Failure {
  const ServerFailure([
    super.message = 'Server error occurred',
    super.stackTrace,
  ]);
}

class CacheFailure extends Failure {
  const CacheFailure([
    super.message = 'Cache error occurred',
    super.stackTrace,
  ]);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure([
    super.message = 'Request timed out',
    super.stackTrace,
  ]);
}

class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'No internet connection',
    super.stackTrace,
  ]);
}

class ValidationFailure extends Failure {
  const ValidationFailure([
    super.message = 'Invalid data provided',
    super.stackTrace,
  ]);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([
    super.message = 'Unauthorized access',
    super.stackTrace,
  ]);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([
    super.message = 'Resource not found',
    super.stackTrace,
  ]);
}

class NoDataFailure extends Failure {
  const NoDataFailure([
    super.message = 'No data available',
    super.stackTrace,
  ]);
}

class UnknownFailure extends Failure {
  const UnknownFailure([
    super.message = 'An unknown error occurred',
    super.stackTrace,
  ]);
}
