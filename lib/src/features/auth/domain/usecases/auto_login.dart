/// -------------------------------------------------------------------------
/// 📁 auto_login.dart
///
/// ✅ Mục đích:
/// UseCase để thực hiện tự động đăng nhập khi mở ứng dụng.
/// Kiểm tra session đã lưu và thực hiện đăng nhập tự động nếu hợp lệ.
///
/// ✅ Chức năng:
/// - Kiểm tra session token đã lưu
/// - Thực hiện đăng nhập tự động nếu session hợp lệ
/// - Trả về User nếu thành công, null nếu thất bại
/// -------------------------------------------------------------------------
library;

import 'package:flutter/foundation.dart';

import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class AutoLogin {
  final AuthRepository repository;

  AutoLogin(this.repository);

  /// Thực hiện tự động đăng nhập
  /// Trả về User nếu thành công, null nếu không có session hoặc session không hợp lệ
  Future<User?> call() async {
    try {
      return await repository.autoLogin();
    } catch (e) {
      debugPrint('AutoLogin UseCase: Lỗi auto login: $e');
      return null;
    }
  }
}
