import '../../domain/entities/user.dart';

abstract class AuthState {}

class AuthInitial extends AuthState {}

/// Trạng thái kiểm tra auto login
class AutoLoginInProgress extends AuthState {}

/// Trạng thái auto login thành công
class AutoLoginSuccess extends AuthState {
  final User user;
  AutoLoginSuccess(this.user);
}

/// Trạng thái auto login thất bại (không có session)
class AutoLoginFailure extends AuthState {}

class AuthLoading extends AuthState {}

class VerifiOtpLoading extends AuthState {}

class VerifiOtpSuccess extends AuthState {}

class VerifiOtpFailure extends AuthState {
  final String error;
  VerifiOtpFailure(this.error);
}

class Authenticated extends AuthState {
  final User user;
  final String? message;
  Authenticated(this.user, {this.message});
}

class AuthFailure extends AuthState {
  final String error;
  AuthFailure(this.error);
}

class Unauthenticated extends AuthState {}

class LogoutLoading extends AuthState {}

class LogoutSuccess extends AuthState {
  final String? message;
  LogoutSuccess({this.message});
}

class LogoutFailure extends AuthState {
  final String? message;
  LogoutFailure({this.message});
}

class CancelAccountLoading extends AuthState {}

class CancelAccountSuccess extends AuthState {
  final String? message;
  CancelAccountSuccess({this.message});
}

class CancelAccountFailure extends AuthState {
  final String? message;
  CancelAccountFailure({this.message});
}

/// Trạng thái chờ xác thực OTP
///
/// Được sử dụng khi người dùng đã đăng ký và đang chờ nhập mã OTP
class WaitingForOtp extends AuthState {
  /// Email người dùng đã đăng ký
  final String email;

  WaitingForOtp(this.email);
}

/// Trạng thái tất đăng ký
class RegistrationLoadding extends AuthState {}

/// Được sử dụng khi người dùng đã hoàn tất toàn bộ quá trình đăng ký
class RegistrationComplete extends AuthState {
  /// Người dùng đã đăng ký thành công
  final User user;

  RegistrationComplete(this.user);
}

class RegistrationFailure extends AuthState {
  final String error;
  RegistrationFailure(this.error);
}

class ResetPasswordLoading extends AuthState {}

class ResetPasswordSuccess extends AuthState {
  final String message;
  ResetPasswordSuccess(this.message);
}

class VerifyCodeSuccess extends AuthState {
  final String message;
  final String account;
  VerifyCodeSuccess(this.message, this.account);
}

class VerifyCodeLoading extends AuthState {}
