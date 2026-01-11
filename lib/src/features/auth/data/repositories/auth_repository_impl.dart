import 'package:flutter/foundation.dart';

import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

/// -------------------------------------------------------------------------
/// 📦 AuthRepositoryImpl
///
/// ✅ Mục đích:
/// Triển khai interface AuthRepository, trung gian giữa tầng domain và datasource.
///
/// ✅ Chức năng:
/// - Gọi các hàm login, logout, update, delete
/// - Xử lý đăng ký, xác thực OTP và hoàn tất đăng ký với logic fallback nhẹ
/// -------------------------------------------------------------------------
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource datasource;

  AuthRepositoryImpl(this.datasource);

  @override
  /// 👉 Đăng nhập bằng email và password thông qua datasource
  Future<User> login(String email, String password, String? countryCode) {
    return datasource.login(email: email, password: password, countryCode: countryCode);
  }

  @override
  /// 👉 Gọi logout từ datasource
  Future<void> logout() => datasource.logout();

  @override
  /// 👉 Chuyển User -> UserModel và gọi cập nhật từ datasource
  Future<User> updateUser(User user) {
    final userModel = UserModel(
      id: user.id,
      name: user.name,
      email: user.email,
      phone: user.phone,
      profilePicture: user.profilePicture,
      sessionId: user.sessionId,
    );
    return datasource.updateUser(userModel);
  }

  @override
  Future<void> cancelAccount() async {
    return await datasource.cancelAccount();
  }

  @override
  /// 👉 Gọi xác thực OTP từ datasource
  /// Nếu thành công → cố gắng lấy user theo email
  /// Nếu không có → tạo user mới tạm
  // Future<User> verifyOtp(String email, String otp) async {
  //   try {
  //     final bool success = await datasource.verifyOtp(email, otp);
  //     if (success) {
  //       // Tìm hoặc tạo user mới sau khi xác thực OTP thành công
  //       try {
  //         // Tìm user với email đã đăng ký
  //         final user = await datasource.login(email, ''); // Giả định có thể lấy user bằng email
  //         return user;
  //       } catch (e) {
  //         // Nếu không tìm thấy, tạo mới user
  //         return UserModel(id: DateTime.now().toString(), name: '', email: email);
  //       }
  //     } else {
  //       throw Exception('OTP verification failed');
  //     }
  //   } catch (e) {
  //     // Đảm bảo exception từ datasource được chuyển tiếp
  //     debugPrint('Repository: Lỗi xác thực OTP: $e');
  //     rethrow;
  //   }
  // }
  @override
  /// 👉 Gọi completeRegistration từ datasource, bọc try-catch để xử lý lỗi
  Future<User> completeRegistration({
    required String email,
    required String otp,
    required String countryCode,
    required String password,
  }) async {
    try {
      // Gọi datasource để hoàn tất đăng ký
      final user = await datasource.completeRegistration(
        email: email,
        otp: otp,
        countryCode: countryCode,
        password: password,
      );

      return user;
    } catch (e) {
      throw Exception('Không thể hoàn tất đăng ký: ${e.toString()}');
    }
  }

  @override
  Future<void> sendVerifyCode(String email, String countryCode, int type) {
    return datasource.sendVerifyCode(email, countryCode, type);
  }

  @override
  Future<void> verifyCode(String email, String countryCode, String code, int type) async {
    await datasource.verifyCode(email, countryCode, code, type);
  }

  @override
  Future<void> resetPassword(String countryCode, String email, String emailCode, String newPassword) async {
    await datasource.resetPassword(countryCode, email, emailCode, newPassword);
  }

  @override
  /// 👉 Tự động đăng nhập nếu có session hợp lệ
  Future<User?> autoLogin() async {
    try {
      return await datasource.autoLogin();
    } catch (e) {
      debugPrint('Repository: Lỗi auto login: $e');
      return null;
    }
  }

  @override
  /// 👉 Đăng nhập bằng Facebook
  Future<User> loginFacebook(String countryCode, String token) {
    return datasource.loginFacebook(countryCode, token);
  }

  @override
  /// 👉 Đăng nhập bằng Google
  Future<User> loginGoogle(String countryCode, String idToken) {
    return datasource.loginGoogle(countryCode, idToken);
  }

  @override
  /// 👉 Đăng nhập bằng Apple
  Future<User> loginApple(String countryCode, String idToken, Map<String, dynamic> extraInfo) {
    return datasource.loginApple(countryCode, idToken, extraInfo);
  }

  // @override
  // Future<void> cancelAccount() async {
  //   await datasource.cancelAccount();
  // }
}
