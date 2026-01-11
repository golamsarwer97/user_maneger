import 'dart:async';

import 'package:dartz/dartz.dart' as dz;

import '../../../../core/errors/exception.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/local/user_local_data_source.dart';
import '../datasources/remote/user_remote_data_source.dart';
import '../models/user_model.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource remoteDataSource;
  final UserLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  UserRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<dz.Either<Failure, List<User>>> getUsers(int page, int perPage) async {
    try {
      if (await networkInfo.isConnected) {
        final response = await remoteDataSource.getUsers(page, perPage);
        await localDataSource.cacheUsers(response.users);
        return dz.Right(response.users.map((model) => model.toEntity()).toList());
      } else {
        final cachedUsers = await localDataSource.getCachedUsers();
        if (cachedUsers.isNotEmpty) {
          return dz.Right(cachedUsers.map((model) => model.toEntity()).toList());
        } else {
          return dz.Left(NetworkFailure());
        }
      }
    } on ServerException {
      throw dz.Left(ServerFailure());
    } on TimeoutException {
      return dz.Left(TimeoutFailure());
    } catch (e) {
      return dz.Left(UnknownFailure());
    }
  }

  @override
  Future<dz.Either<Failure, List<User>>> searchUsers(String query) async {
    try {
      final cachedUsers = await localDataSource.getCachedUsers();
      if (cachedUsers.isEmpty) {
        return dz.Left(NoDataFailure());
      }

      final filteredUsers = cachedUsers.where((user) {
        final fullName = '${user.firstName} ${user.lastName}'.toLowerCase();
        final normalizedQuery = query.toLowerCase().trim();
        return fullName.contains(normalizedQuery);
      }).toList();

      return dz.Right(filteredUsers.map((model) => model.toEntity()).toList());
    } catch (e) {
      return dz.Left(UnknownFailure());
    }
  }

  @override
  Future<void> cacheUsers(List<User> users) async {
    final userModels = users
        .map((user) => UserModel(
              id: user.id,
              email: user.email,
              firstName: user.firstName,
              lastName: user.lastName,
              avatar: user.avatar,
            ))
        .toList();

    await localDataSource.cacheUsers(userModels);
  }

  @override
  Future<List<User>> getCachedUsers() async {
    final models = await localDataSource.getCachedUsers();
    return models.map((model) => model.toEntity()).toList();
  }
}

extension on UserModel {
  User toEntity() {
    return User(
      id: id,
      email: email,
      firstName: firstName,
      lastName: lastName,
      avatar: avatar,
    );
  }
}
