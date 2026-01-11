import 'package:camera_app/src/core/constants/key.storage.dart';
import 'package:camera_app/src/core/utils/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/user_model.dart';

/// -------------------------------------------------------------------------
/// 📦 AuthRemoteDatasource
///
/// ✅ Mục đích:
/// Giao diện định nghĩa các thao tác xác thực từ remote (thường là API).
///
/// ✅ Các chức năng:
/// - login/logout
/// - cập nhật, xoá user
/// - đăng ký, xác thực OTP, hoàn tất đăng ký
/// -------------------------------------------------------------------------
abstract class AuthRemoteDatasource {
  static const MethodChannel _channel = MethodChannel('tuya_auth');
  Future<UserModel> login({required String email, required String password, String? countryCode});
  Future<void> logout();
  Future<UserModel> updateUser(UserModel user);
  Future<void> deleteUser(String id);
  Future<UserModel?> autoLogin();
  Future<void> cancelAccount();
  //   Future<void> sendVerifyCode(String email, String countryCode, int type) async {
  //     await _channel.invokeMethod('sendVerifyCode', {'email': email, 'countryCode': countryCode, 'type': type});
  //   }

  //   Future<void> verifyCode(String email, String countryCode, String code, int type) async {
  //     await _channel.invokeMethod('verifyCode', {'email': email, 'countryCode': countryCode, 'code': code, 'type': type});
  //   }

  /// Đăng ký người dùng mới
  Future<void> sendVerifyCode(String email, String countryCode, int type);

  // Xác thực mã xác thực (Tuya SDK)
  Future<void> verifyCode(String email, String countryCode, String code, int type);

  Future<UserModel> completeRegistration({
    required String email,
    required String otp,
    required String countryCode,
    required String password,
  });

  Future<void> resetPassword(String countryCode, String email, String emailCode, String newPassword);

  /// Đăng nhập bằng Facebook
  Future<UserModel> loginFacebook(String countryCode, String token);

  /// Đăng nhập bằng Google
  Future<UserModel> loginGoogle(String countryCode, String idToken);

  /// Đăng nhập bằng Apple
  Future<UserModel> loginApple(String countryCode, String idToken, Map<String, dynamic> extraInfo);
}

class AuthRemoteDatasourceImpl implements AuthRemoteDatasource {
  static const MethodChannel _channel = AuthRemoteDatasource._channel;
  @override
  Future<UserModel> login({required String email, required String password, String? countryCode}) async {
    try {
      final response = await _channel.invokeMethod("tuya_login", {
        "account": email,
        "password": password,
        "countryCode": countryCode,
        "method": "email",
      });

      if (response["success"] == true) {
        final sid = response["sid"] as String?;
        final uid = response["uid"] as String?;

        String userName = response["username"] ?? "";
        userName = userName.contains('@') ? userName.split('@')[0] : "@_${response["uid"]}";
        if (sid != null && uid != null) {
          await setItem(KeyStorage.tuyasid, sid); // Lưu sid
          await setItem(KeyStorage.tuyauid, uid); // Lưu uid
          await setItem(KeyStorage.username, userName); // Lưu userName
        }
        final userLogin = UserModel(
          id: uid ?? '',
          name: userName ?? '',
          email: email ?? '',
          phone: response["phone"],
          sessionId: sid,
        );
        return userLogin;
      } else {
        throw Exception("Đăng nhập thất bại1: ${response["message"]}");
      }
    } on PlatformException catch (e) {
      debugPrint("❌ Lỗi native: ${e.code} - ${e.message}");
      throw Exception("Lỗi native: ${e.message}");
    }
  }

  @override
  Future<UserModel?> autoLogin() async {
    final sid = await getItem(KeyStorage.tuyasid);
    final uid = await getItem(KeyStorage.tuyauid);
    final name = await getItem(KeyStorage.username);

    if (sid != null && uid != null && name != null) {
      try {
        final response = await _channel.invokeMethod("check_session", {});
        debugPrint("📱 Check session response: $response");

        if (response["isLogin"] == true && response["sid"] == sid) {
          // Cập nhật thông tin từ native response
          final newUid = response["uid"] ?? uid;
          final newName = response["username"] ?? name;
          final newPhone = response["phone"] ?? "";
          final newEmail = response["email"] ?? name;

          // Lưu lại thông tin mới
          if (newUid != uid) await setItem(KeyStorage.tuyauid, newUid);
          if (newName != name) await setItem(KeyStorage.username, newName);
          if (newEmail.isNotEmpty && newEmail != name) await setItem(KeyStorage.email, newEmail);
          return UserModel(
            id: newUid,
            name: newName,
            email: newEmail.isNotEmpty ? newEmail : name,
            phone: newPhone.isNotEmpty ? newPhone : null,
            sessionId: sid,
          );
        } else {
          // Session không hợp lệ, xóa session data và yêu cầu đăng nhập lại
          await delItem(KeyStorage.tuyasid);
          await delItem(KeyStorage.tuyauid);
          await delItem(KeyStorage.email);
          await delItem(KeyStorage.username);
          return null;
        }
      } on PlatformException catch (e) {
        debugPrint("❌ Lỗi khi kiểm tra session: ${e.message}");
        throw Exception("Kiểm tra phiên lỗi: ${e.message}");
      }
    } else {
      debugPrint("❌ Không có thông tin session được lưu");
    }
    return null;
  }

  @override
  Future<void> logout() async {
    try {
      await _channel.invokeMethod('logout');
    } on PlatformException catch (e) {
      throw Exception('Failed to logout: ${e.message}');
    }
  }

  @override
  /// 👉 Cập nhật user: mock, trả lại chính user truyền vào.
  Future<UserModel> updateUser(UserModel user) async => user;

  @override
  /// 👉 Xoá user: mock không làm gì.
  Future<void> deleteUser(String id) async {}

  @override
  Future<void> resetPassword(String countryCode, String email, String emailCode, String newPassword) async {
    await _channel.invokeMethod("reset_password", {
      "email": email,
      "countryCode": countryCode,
      "emailCode": emailCode,
      "newPassword": newPassword,
      "method": "email",
    });
  }

  /// 👉 Hoàn tất đăng ký: xác thực OTP → kiểm tra dữ liệu đầu vào → tạo user mới.
  @override
  Future<UserModel> completeRegistration({
    required String email,
    required String otp,
    required String countryCode,
    required String password,
  }) async {
    // Xác thực OTP - ném ngoại lệ nếu OTP không phải là "123456"
    try {
      if (email.isEmpty) {
        throw Exception('Email không được để trống');
      }

      if (password.length < 6) {
        throw Exception('Mật khẩu phải có ít nhất 6 ký tự');
      }
      final response = await _channel.invokeMethod('registerWithEmail', {
        'email': email,
        'password': password,
        'countryCode': countryCode,
        'code': otp,
        'method': 'email',
      });
      return UserModel(
        id: response["id"] ?? '',
        name: response["name"] ?? '',
        email: email,
        phone: response["phone"],
        profilePicture: response["profilePicture"],
      );
    } on PlatformException catch (e) {
      debugPrint("❌ Native error: ${e.code} - ${e.message}");
      debugPrint("🔍 Details: ${e.details}");
      throw Exception('Đăng ký thất bại: ${e.message}');
    }
  }

  @override
  Future<void> sendVerifyCode(String email, String countryCode, int type) async {
    await _channel.invokeMethod('sendVerifyCode', {'email': email, 'countryCode': "84", 'type': type});
  }

  @override
  // Xác thực mã xác thực (Tuya SDK)
  Future<void> verifyCode(String email, String countryCode, String code, int type) async {
    await _channel.invokeMethod('verifyCode', {'email': email, 'countryCode': countryCode, 'code': code, 'type': type});
  }

  @override
  Future<void> cancelAccount() async {
    try {
      await _channel.invokeMethod('cancel_account');
    } on PlatformException catch (e) {
      throw Exception('Failed to cancelAccount: ${e.message}');
    }
  }

  @override
  Future<UserModel> loginFacebook(String countryCode, String token) async {
    try {
      final response = await _channel.invokeMethod("loginFacebook", {"countryCode": countryCode, "token": token});

      if (response["success"] == true) {
        final sid = response["sid"] as String?;
        final uid = response["uid"] as String?;

        String userName = response["username"] ?? "";
        userName = userName.contains('@') ? userName.split('@')[0] : "@_${response["uid"]}";

        if (sid != null && uid != null) {
          await setItem(KeyStorage.tuyasid, sid); // Lưu sid
          await setItem(KeyStorage.tuyauid, uid); // Lưu uid
          await setItem(KeyStorage.username, userName); // Lưu userName
        }

        final userLogin = UserModel(
          id: uid ?? '',
          name: userName ?? '',
          email: userName ?? '',
          phone: response["phone"],
          sessionId: sid,
        );
        return userLogin;
      } else {
        throw Exception("Đăng nhập Facebook thất bại: ${response["message"]}");
      }
    } on PlatformException catch (e) {
      debugPrint("❌ Lỗi Facebook login native: ${e.code} - ${e.message}");
      throw Exception("Lỗi Facebook login: ${e.message}");
    }
  }

  @override
  Future<UserModel> loginGoogle(String countryCode, String idToken) async {
    try {
      final response = await _channel.invokeMethod("loginGoogle", {"countryCode": countryCode, "idToken": idToken});

      if (response["success"] == true) {
        final sid = response["sid"] as String?;
        final uid = response["uid"] as String?;

        String userName = response["username"] ?? "";
        userName = userName.contains('@') ? userName.split('@')[0] : "@_${response["uid"]}";

        if (sid != null && uid != null) {
          await setItem(KeyStorage.tuyasid, sid); // Lưu sid
          await setItem(KeyStorage.tuyauid, uid); // Lưu uid
          await setItem(KeyStorage.username, userName); // Lưu userName
        }

        final userLogin = UserModel(
          id: uid ?? '',
          name: userName ?? '',
          email: userName ?? '',
          phone: response["phone"],
          sessionId: sid,
        );
        return userLogin;
      } else {
        throw Exception("Đăng nhập Google thất bại: ${response["message"]}");
      }
    } on PlatformException catch (e) {
      debugPrint("❌ Lỗi Google login native: ${e.code} - ${e.message}");
      throw Exception("Lỗi Google login: ${e.message}");
    }
  }

  @override
  Future<UserModel> loginApple(String countryCode, String idToken, Map<String, dynamic> extraInfo) async {
    try {
      final response = await _channel.invokeMethod("loginApple", {
        "countryCode": countryCode,
        "idToken": idToken,
        "extraInfo": extraInfo,
      });

      if (response["success"] == true) {
        final sid = response["sid"] as String?;
        final uid = response["uid"] as String?;

        String userName = response["username"] ?? "";
        userName = userName.contains('@') ? userName.split('@')[0] : "@_${response["uid"]}";

        if (sid != null && uid != null) {
          await setItem(KeyStorage.tuyasid, sid); // Lưu sid
          await setItem(KeyStorage.tuyauid, uid); // Lưu uid
          await setItem(KeyStorage.username, userName); // Lưu userName
        }

        final userLogin = UserModel(
          id: uid ?? '',
          name: userName ?? '',
          email: userName ?? '',
          phone: response["phone"],
          sessionId: sid,
        );
        return userLogin;
      } else {
        throw Exception("Đăng nhập Apple thất bại: ${response["message"]}");
      }
    } on PlatformException catch (e) {
      debugPrint("❌ Lỗi Apple login native: ${e.code} - ${e.message}");
      throw Exception("Lỗi Apple login: ${e.message}");
    }
  }
}
