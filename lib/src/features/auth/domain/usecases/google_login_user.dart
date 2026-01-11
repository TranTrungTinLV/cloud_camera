import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Use case cho việc đăng nhập bằng Google
/// 
/// Flow:
/// 1. Flutter app lấy ID Token từ Google Sign-In
/// 2. Gọi use case này với countryCode và idToken
/// 3. Repository gọi native platform (iOS/Android)
/// 4. Native platform gọi Tuya SDK với loginByAuth2(type: "gg")
/// 5. Trả về User entity nếu thành công
class GoogleLoginUser {
  final AuthRepository repository;

  GoogleLoginUser(this.repository);

  /// Thực hiện đăng nhập bằng Google
  /// 
  /// [countryCode] - Mã quốc gia (ví dụ: "1" cho Mỹ, "84" cho Việt Nam)
  /// [idToken] - ID Token nhận được từ Google Sign-In SDK
  /// 
  /// Returns: User entity nếu đăng nhập thành công
  /// Throws: Exception nếu đăng nhập thất bại
  Future<User> call(String countryCode, String idToken) {
    return repository.loginGoogle(countryCode, idToken);
  }
}
