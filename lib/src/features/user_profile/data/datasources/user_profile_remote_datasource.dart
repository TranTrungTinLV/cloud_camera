import 'package:camera_app/src/features/auth/domain/entities/user.dart';
import 'package:camera_app/src/features/user_profile/data/models/tuya_user_info_model.dart';
import 'package:flutter/services.dart';

abstract class UserProfileRemoteDataSource {
  Future<User> updateUser(User user);
  Future<void> deleteUser(String userId);

  // ✅ Tuya SDK methods
  Future<void> updateUserNickname(String nickname);
  Future<TuyaUserInfoModel> getUserInfo();
  Future<void> setUserLocation(String lat, String lon);

}

class UserProfileRemoteDataSourceImpl implements UserProfileRemoteDataSource {
  static const MethodChannel _channel = MethodChannel('tuya_user_profile');
  @override
  Future<User> updateUser(User user) async {
    // TODO: Implement actual API call
    // For now, just return the user as updated
    await Future.delayed(Duration(seconds: 1)); // Simulate network delay
    return user;
  }

  @override
  Future<void> deleteUser(String userId) async {
    // TODO: Implement actual API call
    await Future.delayed(Duration(seconds: 1)); // Simulate network delay
    // For now, just simulate successful deletion
  }

  @override
  Future<void> updateUserNickname(String nickname) async {
    try {
      await _channel.invokeMethod('updateNickname', {'nickname': nickname});
    } on PlatformException catch (e) {
      throw Exception('Failed to update nickname: ${e.message}');
    }
  }

  @override
  Future<TuyaUserInfoModel> getUserInfo() async {
    try {
      final result = await _channel.invokeMethod('getUserInfo');
      return TuyaUserInfoModel.fromMap(Map<String, dynamic>.from(result));
    } on PlatformException catch (e) {
      throw Exception('Failed to get user info: ${e.message}');
    }
  }

  @override
  Future<void> setUserLocation(String lat, String lon) async {
    try {
      await _channel.invokeMethod('updateUserLocation', {'lat': double.parse(lat), 'lon': double.parse(lon)});
    } on PlatformException catch (e) {
      throw Exception('Failed to set location: ${e.message}');
    }
  }
}
