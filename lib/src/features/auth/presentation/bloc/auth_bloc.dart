import 'package:camera_app/src/features/auth/domain/usecases/cancel_account_usecase.dart';
import 'package:camera_app/src/features/auth/domain/usecases/reset_password.dart';
import 'package:camera_app/src/features/auth/domain/usecases/send_verifyCode_use_case.dart';
import 'package:camera_app/src/features/auth/domain/usecases/verify_code_usecase.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/apple_login_user.dart';
import '../../domain/usecases/auto_login.dart';
import '../../domain/usecases/complete_registration.dart';
import '../../domain/usecases/facebook_login_user.dart';
import '../../domain/usecases/google_login_user.dart';
import '../../domain/usecases/login_user.dart';
import '../../domain/usecases/logout_user.dart';
import '../../domain/usecases/register_user.dart';
import 'auth_event.dart';
import 'auth_state.dart';

/// -------------------------------------------------------------------------
/// 📦 AuthBloc
///
/// ✅ Mục đích:
/// Quản lý toàn bộ logic xác thực người dùng bao gồm đăng nhập, đăng ký,
/// xác thực OTP, hoàn tất đăng ký, cập nhật & xoá tài khoản, auto login.
///
/// ✅ Flow chính:
/// - Auto login: AutoLoginRequested
/// - Đăng nhập: LoginRequested
/// - Đăng xuất: LogoutRequested
/// - Đăng ký + Xác thực OTP + Hoàn tất đăng ký: RegisterRequested → VerifyOtpRequested → CompleteRegistrationRequested

/// -------------------------------------------------------------------------
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AutoLogin autoLogin;
  final LoginUser loginUser;
  final LogoutAccountUseCase logoutUser;
  final RegisterUser registerUser;
  // final VerifyOtp verifyOtp;
  final CompleteRegistration completeRegistration;
  final ResetPassword resetPassword;
  final VerifyCodeUseCase verifyCodeTuYa;
  final SendVerifyCodeUseCase sendVerifyCodeUseCase;
  final CancelAccount cancelAccount;
  final FacebookLoginUser facebookLoginUser;
  final GoogleLoginUser googleLoginUser;
  final AppleLoginUser appleLoginUser;
  bool isValidEmailOrPhone(String input) {
    // Email regex
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    // Phone number regex (Vietnam format)
    final phoneRegex = RegExp(r'^(0|\+84)([0-9]{9,10})$');

    return emailRegex.hasMatch(input) || phoneRegex.hasMatch(input);
  }

  bool isValidPassword(String password) {
    return password.length >= 6;
  }

  bool isValidName(String name) {
    return name.length >= 2;
  }

  bool isValidOtp(String otp) {
    // Kiểm tra OTP có phải là 6 chữ số
    final otpRegex = RegExp(r'^[0-9]{6}$');
    return otpRegex.hasMatch(otp);
  }

  AuthBloc({
    required this.autoLogin,
    required this.loginUser,
    required this.logoutUser,
    required this.registerUser,
    // required this.verifyOtp,
    required this.completeRegistration,
    required this.resetPassword,
    required this.verifyCodeTuYa,
    required this.sendVerifyCodeUseCase,
    required this.cancelAccount,
    required this.facebookLoginUser,
    required this.googleLoginUser,
    required this.appleLoginUser,
  }) : super(AuthInitial()) {
    /// 👉 Xử lý auto login khi mở ứng dụng
    on<AutoLoginRequested>((event, emit) async {
      emit(AutoLoginInProgress());
      try {
        final user = await autoLogin();
        if (user != null) {
          emit(AutoLoginSuccess(user));
        } else {
          emit(AutoLoginFailure());
        }
      } catch (e) {
        emit(AutoLoginFailure());
      }
    });

    /// 👉 Xử lý đăng nhập người dùng
    on<LoginRequested>((e, emit) async {
      if (!isValidEmailOrPhone(e.email)) {
        emit(AuthFailure('invalid_format'));
        return;
      }
      if (!isValidPassword(e.password)) {
        emit(AuthFailure('format_password'));
        return;
      }

      emit(AuthLoading());
      try {
        final user = await loginUser(e.email, e.password, e.countryCode);
        emit(Authenticated(user));
      } catch (e) {
        emit(AuthFailure(e.toString()));
      }
    });

    on<SendVerifyCodeRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        await sendVerifyCodeUseCase(event.email, event.countryCode, event.type);
        emit(VerifyCodeSuccess("success", event.email));
      } on PlatformException catch (e) {
        debugPrint("❌ Send verify code error: ${e.message}");
        emit(AuthFailure(e.message!));
      } catch (e) {
        debugPrint("❌ Send verify code general error: $e");
        emit(AuthFailure(e.toString()));
      }
    });

    on<VerifyCodeRequested>((event, emit) async {
      emit(VerifyCodeLoading());
      try {
        await verifyCodeTuYa(event.email, event.countryCode, event.code, event.type);
        emit(VerifyCodeSuccess("success", event.email));
      } catch (e) {
        debugPrint("❌ Verify code general error: $e");
        emit(AuthFailure(e.toString()));
      }
    });

    on<LogoutAccountRequested>(_onLogoutAccountRequested);
    on<CancelAccountRequested>(_onCancelAccountRequested);

    /// 👉 Xử lý đăng nhập bằng Facebook
    on<FacebookLoginRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        final user = await facebookLoginUser(event.countryCode, event.token);
        emit(Authenticated(user));
      } catch (e) {
        emit(AuthFailure(e.toString()));
      }
    });

    /// 👉 Xử lý đăng nhập bằng Google
    on<GoogleLoginRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        final user = await googleLoginUser(event.countryCode, event.idToken);
        emit(Authenticated(user));
      } catch (e) {
        emit(AuthFailure(e.toString()));
      }
    });

    /// 👉 Xử lý đăng nhập bằng Apple
    on<AppleLoginRequested>((event, emit) async {
      emit(AuthLoading());
      try {
        final user = await appleLoginUser(event.countryCode, event.idToken, event.extraInfo);
        emit(Authenticated(user));
      } catch (e) {
        emit(AuthFailure(e.toString()));
      }
    });

    /// 👉 Hoàn tất đăng ký: validate dữ liệu & gọi usecase completeRegistration
    on<CompleteRegistrationRequested>((e, emit) async {
      if (!isValidPassword(e.password)) {
        emit(RegistrationFailure('auth_password_min_length'));
        return;
      }

      emit(RegistrationLoadding());
      try {
        await verifyCodeTuYa(e.email, e.countryCode, e.otp, 1); // <- verify OK rồi
        final user = await completeRegistration(
          email: e.email,
          otp: e.otp,
          countryCode: e.countryCode,
          password: e.password,
        );
        emit(RegistrationComplete(user));
      } catch (e, stacktrace) {
        debugPrint("❌ Registration failed: $e");
        emit(RegistrationFailure(e.toString()));
      }
    });

    on<ResetPasswordRequested>((e, emit) async {
      emit(ResetPasswordLoading());
      try {
        await resetPassword(e.countryCode, e.email, e.otp, e.newPassword);
        emit(ResetPasswordSuccess("auth_reset_password_success"));
      } on PlatformException catch (e) {
        debugPrint("❌ Reset password error: ${e.message}");
        emit(AuthFailure('auth_reset_password_error'));
      } catch (e) {
        debugPrint("❌ Reset password general error: $e");
        emit(AuthFailure(e.toString()));
      }
    });
  }

  // ! Logout Account
  Future<void> _onLogoutAccountRequested(LogoutAccountRequested event, Emitter<AuthState> emit) async {
    emit(LogoutLoading());
    try {
      await logoutUser();
      emit(LogoutSuccess(message: "auth_logout_success"));
    } catch (e) {
      debugPrint("❌ Logout error: ${e.toString()}");
      emit(LogoutFailure(message: 'auth_logout_error'));
    }
  }

  // ! Cancel Account
  Future<void> _onCancelAccountRequested(CancelAccountRequested event, Emitter<AuthState> emit) async {
    emit(CancelAccountLoading());
    try {
      await cancelAccount();
      emit(CancelAccountSuccess(message: "auth_cancel_account_success"));
    } catch (e) {
      debugPrint("❌ Cancel account error: ${e.toString()}");
      emit(CancelAccountFailure(message: 'auth_cancel_account_error'));
    }
  }
}
