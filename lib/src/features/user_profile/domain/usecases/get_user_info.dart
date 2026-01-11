/// -------------------------------------------------------------------------
/// 📁 File: get_user_info.dart
///
/// ✅ Mục đích:
/// UseCase để lấy thông tin user từ Tuya SDK.
///
/// ✅ Flow:
/// Repository → DataSource → Platform Channel → iOS Native Code
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/user_profile/domain/entities/tuya_user_info.dart';
import 'package:camera_app/src/features/user_profile/domain/repositories/user_profile_repository.dart';

class GetUserInfo {
  final UserProfileRepository repository;

  GetUserInfo(this.repository);

  Future<TuyaUserInfo> call() async {
    return await repository.getUserInfo();
  }
}
