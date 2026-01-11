import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/user_entity.dart';

abstract class UserRepository {
  Future<Either<Failure, List<User>>> getUsers(int page, int perPage);
  Future<Either<Failure, List<User>>> searchUsers(String query);
  Future<void> cacheUsers(List<User> users);
  Future<List<User>> getCachedUsers();
}
