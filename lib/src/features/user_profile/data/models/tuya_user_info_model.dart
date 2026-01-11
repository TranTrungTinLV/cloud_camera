/// -------------------------------------------------------------------------
/// 📁 File: tuya_user_info_model.dart
///
/// ✅ Mục đích:
/// Model để parse dữ liệu từ platform channel và convert sang entity.
///
/// ✅ Cấu trúc:
/// Chứa fromMap để convert từ Map nhận từ iOS platform channel.
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/user_profile/domain/entities/tuya_user_info.dart';

class TuyaUserInfoModel extends TuyaUserInfo {
  const TuyaUserInfoModel({
    required super.uid,
    required super.userName,
    required super.nickname,
    required super.headIconUrl,
    required super.phoneNumber,
    required super.email,
    required super.countryCode,
    required super.timezoneId,
    required super.tempUnit,
  });

  /// Convert từ Map nhận từ iOS platform channel
  factory TuyaUserInfoModel.fromMap(Map<String, dynamic> map) {
    return TuyaUserInfoModel(
      uid: map['uid'] ?? '',
      userName: map['userName'] ?? '',
      nickname: map['nickname'] ?? '',
      headIconUrl: map['headIconUrl'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      email: map['email'] ?? '',
      countryCode: map['countryCode'] ?? '',
      timezoneId: map['timezoneId'] ?? '',
      tempUnit: map['tempUnit'] ?? 0,
    );
  }

  /// Convert sang Map để gửi về platform channel (nếu cần)
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'userName': userName,
      'nickname': nickname,
      'headIconUrl': headIconUrl,
      'phoneNumber': phoneNumber,
      'email': email,
      'countryCode': countryCode,
      'timezoneId': timezoneId,
      'tempUnit': tempUnit,
    };
  }
}
