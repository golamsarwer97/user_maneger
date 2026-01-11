import 'package:dartz/dartz.dart';

import '../errors/failures.dart';

abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

class NoParams {
  const NoParams();
}

abstract class SyncUseCase<Type, Params> {
  Either<Failure, Type> call(Params params);
}

abstract class StreamUseCase<Type, Params> {
  Stream<Either<Failure, Type>> call(Params params);
}

extension UseCaseExtensions on UseCase {
  Future<Either<Failure, dynamic>> execute() {
    return call(const NoParams());
  }
}

extension SyncUseCaseExtensions on SyncUseCase {
  Either<Failure, dynamic> executeSync() {
    return call(const NoParams());
  }
}
