/// -------------------------------------------------------------------------
/// 📁 File: user_model.dart
///
/// ✅ Mục đích:
/// Model kế thừa từ `User`, dùng để convert dữ liệu từ JSON và ngược lại.
/// -------------------------------------------------------------------------
library;

import '../../domain/entities/user.dart';

class UserModel extends User {
  UserModel({
    required super.id, //là uid trong tuya
    super.name,
    required super.email,
    super.profilePicture,
    super.phone,
    super.countryCode,
    super.sessionId, //Là SID trong tuya
    super.token,
  });

  /// 👉 Parse JSON thành UserModel
  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'],
    name: json['name'],
    email: json['email'],
    phone: json['phone'],
    countryCode: json['countryCode'],
    profilePicture: json['profilePicture'],
    sessionId: json['sessionId'], // Thêm sessionId nếu có
    token: json['token'], // Thêm token nếu có
  );

  /// 👉 Chuyển UserModel thành JSON để lưu trữ/ghi file
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'countryCode': countryCode,
    'profilePicture': profilePicture,
    'sessionId': sessionId,
    'token': token,
  };
}
