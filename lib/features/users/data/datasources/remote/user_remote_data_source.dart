import 'package:dio/dio.dart';

import '../../../../../core/errors/exception.dart';
import '../../../../../core/network/dio_client.dart';
import '../../models/user_model.dart';

abstract class UserRemoteDataSource {
  Future<UserListResponse> getUsers(int page, int perPage);
}

class UserRemoteDataSourceImpl implements UserRemoteDataSource {
  final DioClient dioClient;

  UserRemoteDataSourceImpl({required this.dioClient});

  @override
  Future<UserListResponse> getUsers(int page, int perPage) async {
    try {
      final response = await dioClient.get(
        '/users',
        queryParameters: {
          'page': page,
          'per_page': perPage,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;

        if (data is Map<String, dynamic> && data.containsKey('data')) {
          return UserListResponse.fromJson(data);
        } else {
          throw ServerException('Invalid API response format: missing data field');
        }
      } else {
        throw ServerException('Failed to load users: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw ServerException('Network error: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to fetch users: $e');
    }
  }
}
