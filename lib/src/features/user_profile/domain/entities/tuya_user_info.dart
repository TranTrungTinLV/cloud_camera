/// -------------------------------------------------------------------------
/// 📁 File: tuya_user_info.dart
///
/// ✅ Mục đích:
/// Entity định nghĩa dữ liệu user info từ Tuya SDK.
///
/// ✅ Cấu trúc:
/// Chứa tất cả thông tin user từ Tuya SDK như uid, nickname, email, etc.
/// -------------------------------------------------------------------------
library;

class TuyaUserInfo {
  final String uid;
  final String userName;
  final String nickname;
  final String headIconUrl;
  final String phoneNumber;
  final String email;
  final String countryCode;
  final String timezoneId;
  final int tempUnit;

  const TuyaUserInfo({
    required this.uid,
    required this.userName,
    required this.nickname,
    required this.headIconUrl,
    required this.phoneNumber,
    required this.email,
    required this.countryCode,
    required this.timezoneId,
    required this.tempUnit,
  });

  @override
  String toString() {
    return 'TuyaUserInfo(uid: $uid, userName: $userName, nickname: $nickname, email: $email, phone: $phoneNumber)';
  }
}
