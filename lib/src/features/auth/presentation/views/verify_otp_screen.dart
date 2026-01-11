/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/auth/presentation/views/verify_otp_screen.dart
///
/// ✅ Mục đích:
/// Màn hình nhập mã xác thực OTP sau khi người dùng đăng ký.
///
/// ✅ Flow chính:
/// - Nhận email từ tham số truyền vào.
/// - Cho phép người dùng nhập mã OTP gồm 6 chữ số.
/// - Cho phép gửi lại mã sau thời gian chờ.
/// - Gửi sự kiện xác thực OTP đến AuthBloc.
/// -------------------------------------------------------------------------
library;

import 'dart:async';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/error_handler.dart';
import 'package:camera_app/src/core/utils/loading_indicator.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_event.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_state.dart';
import 'package:camera_app/src/widgets/alert/custom_top_alert.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 👉 Widget màn hình OTP, yêu cầu người dùng nhập mã xác thực được gửi đến email.
class OTPScreen extends StatefulWidget {
  final String email;
  final String type;
  final String? password;
  final String countryCode;
  const OTPScreen({super.key, required this.email, required this.type, this.password, required this.countryCode});
  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  final List<TextEditingController> _controllers = List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());

  // Thêm biến đếm ngược và timer
  int _countdownSeconds = 30;
  bool _isResendEnabled = false;
  Timer? _timer;

  /// 👉 Thiết lập ban đầu, set focus ô đầu tiên và bắt đầu đếm ngược.
  @override
  void initState() {
    super.initState();
    // Thiết lập focus cho node đầu tiên
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNodes[0].requestFocus();
    });
    debugPrint('🔍 OTPScreen opened with type=${widget.type}');
    // Bắt đầu bộ đếm ngược
    _startCountdown();
  }

  /// 👉 Bắt đầu hoặc khởi động lại đồng hồ đếm ngược gửi lại mã OTP.
  void _startCountdown() {
    setState(() {
      _countdownSeconds = 180;
      _isResendEnabled = false;
    });

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_countdownSeconds > 0) {
          _countdownSeconds--;
        } else {
          _isResendEnabled = true;
          timer.cancel();
        }
      });
    });
  }

  /// 👉 Dọn dẹp timer, controller và focus node khi huỷ widget.
  @override
  void dispose() {
    _timer?.cancel();
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  /// 👉 Ghép các ký tự người dùng nhập thành 1 chuỗi mã OTP hoàn chỉnh.
  String get _otpCode {
    return _controllers.map((c) => c.text).join();
  }

  /// 👉 Xử lý sự kiện khi người dùng bấm nút xác thực.
  /// Nếu mã OTP đủ 6 chữ số thì gửi sự kiện `VerifyOtpRequested`.
  void _handleVerify(String resen_text) {
    if (_otpCode.length == 6) {
      if (widget.type == 'reset-password') {
        context.read<AuthBloc>().add(
          VerifyCodeRequested(
            widget.email,
            widget.countryCode,
            _otpCode,
            3, // type = 3 cho reset password
          ),
        );
      } else if (widget.type == 'register') {
        // Bình thường thì đăng ký luôn
        context.read<AuthBloc>().add(
          CompleteRegistrationRequested(
            email: widget.email,
            otp: _otpCode,
            countryCode: widget.countryCode,
            password: widget.password!,
          ),
        );
      } else {}
    } else {
      TopAlertManager.showError(context, resen_text);
    }
  }

  /// 👉 Xử lý gửi lại mã OTP và khởi động lại bộ đếm nếu được phép.
  void _resendOtp(String resend_otp) {
    if (!_isResendEnabled) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          resend_otp,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.lightSecondButtonColor),
        ),
      ),
    );

    // Bắt đầu đếm ngược lại
    _startCountdown();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context)!;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
      ),
      resizeToAvoidBottomInset: false,
      body: BlocConsumer<AuthBloc, AuthState>(
        /// 👉 Lắng nghe state từ AuthBloc và chuyển màn hình nếu OTP hợp lệ.
        /// Hoặc hiển thị lỗi nếu OTP sai.
        listener: (context, state) {
          if (state is RegistrationComplete) {
            if (!mounted) return;
            // LoaddingIndicator.hide(context);
            // Chuyển đến màn hình đăng ký cuối cùng kèm theo dữ liệu email và OTP
            WidgetsBinding.instance.addPostFrameCallback((_) {
              LoaddingIndicator.hide(context); // <-- đừng để bị comment
              Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
            });
          } else if (state is RegistrationFailure) {
            LoaddingIndicator.hide(context);
            handleError(context, state.error);
          } else if (state is RegistrationLoadding) {
            // Hiển thị loading indicator
            LoaddingIndicator.show(context);
          } else if (state is WaitingForOtp) {
            // Bắt đầu đếm ngược lại khi nhận được trạng thái WaitingForOtp
            _startCountdown();
            // Set lại giá trị OTP mặc định
          } else if (state is VerifyCodeSuccess) {
            LoaddingIndicator.hide(context);
            // Chuyển đến màn hình đăng ký cuối cùng kèm theo dữ liệu email và OTP
            Navigator.pushReplacementNamed(
              context,
              '/register-final',
              arguments: {
                'email': widget.email,
                'otp': _otpCode,
                'type': widget.type,
                'countryCode': widget.countryCode,
              },
            );
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height - MediaQuery.of(context).padding.top,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: EdgeInsets.only(left: 10.h),
                        child: RichText(
                          // textAlign: TextAlign.center,
                          text: TextSpan(
                            text: "${localizations.verification_code_sent}\n",
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(color: AppTheme.lightTextSecondaryColor, fontSize: 16.sp),
                            children: [
                              TextSpan(
                                text: widget.email,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppTheme.lightTextSecondaryColor.withOpacity(0.8),
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          TextButton(
                            onPressed: _isResendEnabled ? () => _resendOtp(S.of(context)!.resend_otp) : null,
                            style: TextButton.styleFrom(
                              foregroundColor:
                                  _isResendEnabled
                                      ? AppTheme.lightSecondButtonColor
                                      : AppTheme.lightSecondButtonColor.withOpacity(0.5),
                            ),
                            child: Text(
                              S.of(context)!.resend_otp,
                              style: Theme.of(
                                context,
                              ).textTheme.bodySmall?.copyWith(fontSize: 16.sp, color: AppTheme.lightSecondButtonColor),
                            ),
                          ),
                          if (!_isResendEnabled)
                            Text(
                              " (${_countdownSeconds}s)",
                              style: TextStyle(color: AppTheme.lightTextSecondaryColor, fontSize: 16.sp),
                            ),
                        ],
                      ),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(6, (index) => _buildOtpBox(context, index)),
                      ),
                      SizedBox(height: 30.h),

                      SizedBox(height: 40.h),

                      Padding(
                        padding: EdgeInsets.only(
                          bottom: MediaQuery.of(context).viewInsets.bottom + 24.h,
                        ), // 👈 đẩy theo bàn phím),

                        child: CustomBottom(
                          onPressed: () => _handleVerify(S.of(context)!.required_otp),
                          title: localizations.confirm,
                          horizontal: 30.w,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// 👉 Tạo từng ô nhập OTP, hỗ trợ tự focus sang ô tiếp theo khi nhập.
  /// Giới hạn 1 ký tự số cho mỗi ô.
  Widget _buildOtpBox(BuildContext context, int index) {
    return SizedBox(
      height: 65.h,
      width: 50.w,
      child: TextFormField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        onChanged: (value) {
          if (value.isNotEmpty) {
            // Khi nhập ký tự mới, chuyển focus sang ô tiếp theo
            if (index < 5) {
              _focusNodes[index + 1].requestFocus();
            }
          } else {
            // Khi xóa ký tự (value rỗng), chuyển focus về ô trước
            if (index > 0) {
              _focusNodes[index - 1].requestFocus();
            }
          }
        },
        onTap: () {
          // Đặt cursor ở cuối text khi tap vào ô
          _controllers[index].selection = TextSelection.fromPosition(
            TextPosition(offset: _controllers[index].text.length),
          );
        },

        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: AppTheme.lightTextSecondaryColor.withOpacity(0.2),
          contentPadding: EdgeInsets.zero,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppTheme.lightSurfaceColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppTheme.lightSecondButtonColor, width: 2),
          ),
        ),
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(1),
          // Custom formatter để xử lý backspace
          TextInputFormatter.withFunction((oldValue, newValue) {
            // Nếu text mới rỗng và text cũ có ký tự, đây là thao tác xóa
            if (newValue.text.isEmpty && oldValue.text.isNotEmpty) {
              // Chuyển focus về ô trước nếu có thể
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (index > 0) {
                  _focusNodes[index - 1].requestFocus();
                }
              });
            }
            return newValue;
          }),
        ],

        style: TextStyle(color: AppTheme.lightSurfaceColor, fontSize: 24.sp, fontWeight: FontWeight.bold),
      ),
    );
  }
}
