abstract class AuthEvent {}

/// Event yêu cầu tự động đăng nhập khi mở ứng dụng
class AutoLoginRequested extends AuthEvent {}

class LoginRequested extends AuthEvent {
  final String email;
  final String password;

  /// Sử dụng countryCode để xác định quốc gia của người dùng
  final String countryCode;
  LoginRequested(this.email, this.password, this.countryCode);
}

class LogoutAccountRequested extends AuthEvent {}

/// Event yêu cầu đăng ký người dùng mới
///
/// Được phát ra khi người dùng muốn tạo tài khoản mới trong hệ thống
class RegisterRequested extends AuthEvent {
  /// Email người dùng đăng ký
  final String email;
  final String password;
  final String countryCode;
  final String code;

  RegisterRequested(this.email, this.password, this.countryCode, this.code);
}

class SendVerifyCodeRequested extends AuthEvent {
  final String email;
  final String countryCode;
  final int type;

  SendVerifyCodeRequested(this.email, this.countryCode, this.type);
}

class CancelAccountRequested extends AuthEvent {}

class VerifyCodeRequested extends AuthEvent {
  final String email;
  final String countryCode;
  final String code;
  final int type;

  VerifyCodeRequested(this.email, this.countryCode, this.code, this.type);
}

/// Event yêu cầu xác thực mã OTP
///
/// Được phát ra khi người dùng nhập mã OTP để xác thực tài khoản
// class VerifyOtpRequested extends AuthEvent {
//   /// Email người dùng đã đăng ký
//   final String email;

//   /// Mã OTP người dùng nhập
//   final String otp;

//   final String type; // ✅ thêm

//   VerifyOtpRequested(this.email, this.otp, {this.type = 'register'});
// }

/// Event hoàn tất quá trình đăng ký
///
/// Được phát ra khi người dùng nhập đầy đủ thông tin đăng ký bao gồm
/// email, OTP, tên, mật khẩu và xác nhận mật khẩu
class CompleteRegistrationRequested extends AuthEvent {
  /// Email đã được xác thực
  final String email;

  /// Mã OTP đã được xác thực
  final String otp;

  /// Tên người dùng
  final String countryCode;

  /// Mật khẩu
  final String password;

  CompleteRegistrationRequested({
    required this.email,
    required this.otp,
    required this.countryCode,
    required this.password,
  });
}

class ResetPasswordRequested extends AuthEvent {
  final String email;
  final String otp;
  final String newPassword;
  final String countryCode;
  ResetPasswordRequested({
    required this.email,
    required this.otp,
    required this.newPassword,
    required this.countryCode,
  });
}

/// Event yêu cầu đăng nhập bằng Facebook
class FacebookLoginRequested extends AuthEvent {
  final String countryCode;
  final String token;

  FacebookLoginRequested(this.countryCode, this.token);
}

/// Event yêu cầu đăng nhập bằng Google
class GoogleLoginRequested extends AuthEvent {
  final String countryCode;
  final String idToken;

  GoogleLoginRequested(this.countryCode, this.idToken);
}

/// Event yêu cầu đăng nhập bằng Apple
class AppleLoginRequested extends AuthEvent {
  final String countryCode;
  final String idToken;
  final Map<String, dynamic> extraInfo;

  AppleLoginRequested(this.countryCode, this.idToken, this.extraInfo);
}
