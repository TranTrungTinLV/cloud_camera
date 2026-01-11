import 'package:camera_app/src/features/auth/domain/entities/user.dart';
import 'package:camera_app/src/features/user_profile/domain/entities/tuya_user_info.dart';

abstract class UserProfileRepository {
  Future<User> updateUser(User user);
  Future<void> deleteUser(String userId);
  Future<void> updateUserNickname(String nickname);
  Future<TuyaUserInfo> getUserInfo();
  Future<void> setUserLocation(String lat, String lon);

}
