import '../entities/user.dart';

abstract class AuthRepository {
  Future<User> login(String email, String password, String countryCode);
  Future<void> logout();
  Future<User> updateUser(User user);

  Future<void> resetPassword(String countryCode, String email, String emailCode, String newPassword);
  Future<void> cancelAccount();

  /// Tự động đăng nhập nếu có session hợp lệ
  Future<User?> autoLogin();

  /// Hoàn tất quá trình đăng ký với đầy đủ thông tin của người dùng
  Future<User> completeRegistration({
    required String email,
    required String otp,
    required String countryCode,
    required String password,
  });
  // send verifyCode
  Future<void> sendVerifyCode(String email, String countryCode, int type);
  // verify_code
  Future<void> verifyCode(String email, String countryCode, String code, int type);

  /// Đăng nhập bằng Facebook
  /// [countryCode] - Mã quốc gia
  /// [token] - Access Token từ Facebook SDK
  Future<User> loginFacebook(String countryCode, String token);

  /// Đăng nhập bằng Google
  /// [countryCode] - Mã quốc gia
  /// [idToken] - ID Token từ Google Sign-In SDK
  Future<User> loginGoogle(String countryCode, String idToken);

  /// Đăng nhập bằng Apple
  /// [countryCode] - Mã quốc gia
  /// [idToken] - Identity Token từ Apple Sign-In SDK
  /// [extraInfo] - Thông tin bổ sung (userIdentifier, email, nickname)
  Future<User> loginApple(String countryCode, String idToken, Map<String, dynamic> extraInfo);
}
