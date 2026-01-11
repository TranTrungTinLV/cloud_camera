import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Use case cho việc đăng nhập bằng Apple
/// 
/// Flow:
/// 1. Flutter app lấy authorization từ Apple Sign-In
/// 2. Gọi use case này với countryCode, idToken và extraInfo
/// 3. Repository gọi native platform (iOS/Android)
/// 4. Native platform gọi Tuya SDK với loginByAuth2(type: "ap")
/// 5. Trả về User entity nếu thành công
class AppleLoginUser {
  final AuthRepository repository;

  AppleLoginUser(this.repository);

  /// Thực hiện đăng nhập bằng Apple
  /// 
  /// [countryCode] - Mã quốc gia (ví dụ: "1" cho Mỹ, "84" cho Việt Nam)
  /// [idToken] - Identity Token nhận được từ Apple Sign-In SDK
  /// [extraInfo] - Thông tin bổ sung (userIdentifier, email, nickname)
  /// 
  /// Returns: User entity nếu đăng nhập thành công
  /// Throws: Exception nếu đăng nhập thất bại
  Future<User> call(String countryCode, String idToken, Map<String, dynamic> extraInfo) {
    return repository.loginApple(countryCode, idToken, extraInfo);
  }
}
