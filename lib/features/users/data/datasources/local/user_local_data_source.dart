import 'package:hive/hive.dart';

import '../../../../../core/errors/exception.dart';
import '../../models/user_model.dart';

abstract class UserLocalDataSource {
  Future<void> cacheUsers(List<UserModel> users);
  Future<List<UserModel>> getCachedUsers();
  Future<void> clearCache();
  Future<bool> isCacheValid({Duration maxAge = const Duration(hours: 1)});
}

class UserLocalDataSourceImpl implements UserLocalDataSource {
  static const String _boxName = 'users_box';
  static const String _cacheTimestampKey = 'cache_timestamp';

  Future<Box<UserModel>> _openBox() async {
    return await Hive.openBox<UserModel>(_boxName);
  }

  Future<Box> _openSettingsBox() async {
    return await Hive.openBox('app_settings');
  }

  @override
  Future<void> cacheUsers(List<UserModel> users) async {
    try {
      final box = await _openBox();
      final settingsBox = await _openSettingsBox();

      // Clear existing cache
      await box.clear();

      // Store users
      for (final user in users) {
        await box.put(user.id, user);
      }

      // Store cache timestamp
      await settingsBox.put(_cacheTimestampKey, DateTime.now().toIso8601String());

      await box.close();
      await settingsBox.close();
    } catch (e) {
      throw CacheException('Failed to cache users: $e');
    }
  }

  @override
  Future<List<UserModel>> getCachedUsers() async {
    try {
      final box = await _openBox();
      final users = box.values.toList();
      await box.close();
      return users;
    } catch (e) {
      throw CacheException('Failed to get cached users: $e');
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      final box = await _openBox();
      final settingsBox = await _openSettingsBox();

      await box.clear();
      await settingsBox.delete(_cacheTimestampKey);

      await box.close();
      await settingsBox.close();
    } catch (e) {
      throw CacheException('Failed to clear cache: $e');
    }
  }

  @override
  Future<bool> isCacheValid({Duration maxAge = const Duration(hours: 1)}) async {
    try {
      final settingsBox = await _openSettingsBox();
      final timestampString = settingsBox.get(_cacheTimestampKey) as String?;
      await settingsBox.close();

      if (timestampString == null) {
        return false;
      }

      final timestamp = DateTime.parse(timestampString);
      final now = DateTime.now();
      final difference = now.difference(timestamp);

      return difference <= maxAge;
    } catch (e) {
      return false;
    }
  }
}
