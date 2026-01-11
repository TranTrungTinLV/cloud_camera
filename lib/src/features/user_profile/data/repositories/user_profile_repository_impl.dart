import 'package:camera_app/src/features/auth/domain/entities/user.dart';
import 'package:camera_app/src/features/user_profile/data/datasources/user_profile_remote_datasource.dart';
import 'package:camera_app/src/features/user_profile/domain/entities/tuya_user_info.dart';
import 'package:camera_app/src/features/user_profile/domain/repositories/user_profile_repository.dart';

class UserProfileRepositoryImpl implements UserProfileRepository {
  final UserProfileRemoteDataSource remoteDataSource;

  UserProfileRepositoryImpl({required this.remoteDataSource});

  @override
  Future<User> updateUser(User user) async {
    return await remoteDataSource.updateUser(user);
  }

  @override
  Future<void> deleteUser(String userId) async {
    return await remoteDataSource.deleteUser(userId);
  }

  @override
  Future<void> updateUserNickname(String nickname) async {
    return await remoteDataSource.updateUserNickname(nickname);
  }

  @override
  Future<TuyaUserInfo> getUserInfo() async {
    return await remoteDataSource.getUserInfo();
  }

  @override
  Future<void> setUserLocation(String lat, String lon) async {
    return await remoteDataSource.setUserLocation(lat, lon);
  }



  @override
  Future<void> logout() {
    // TODO: implement logout
    throw UnimplementedError();
  }
}
