/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/auth/presentation/views/register_final_screen.dart
///
/// ✅ Mục đích:
/// Bước cuối cùng trong quá trình đăng ký tài khoản.
///
/// ✅ Flow:
/// 1. Nhận `email` và `otp` từ màn hình OTP.
/// 2. Người dùng nhập tên + mật khẩu.
/// 3. Gửi event `CompleteRegistrationRequested` đến AuthBloc.
/// 4. Nếu thành công, chuyển về màn hình Login.
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/error_handler.dart';
import 'package:camera_app/src/core/utils/loading_indicator.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_event.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_state.dart';
import 'package:camera_app/src/widgets/textFeild/textFormFeild.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class RegisterFinalScreen extends StatefulWidget {
  const RegisterFinalScreen({super.key});

  @override
  State<RegisterFinalScreen> createState() => _RegisterFinalScreenState();
}

class _RegisterFinalScreenState extends State<RegisterFinalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  late String? email;
  late String? otp;
  late String countryCode;

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isPasswordNotEmpty = false;
  bool _isConfirmPasswordNotEmpty = false;

  late String? type;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(() {
      final isNotEmpty = _passwordController.text.isNotEmpty;
      if (isNotEmpty != _isPasswordNotEmpty) {
        setState(() {
          _isPasswordNotEmpty = isNotEmpty;
        });
      }
    });
    _confirmPasswordController.addListener(() {
      final isNotEmpty = _confirmPasswordController.text.isNotEmpty;
      if (isNotEmpty != _isConfirmPasswordNotEmpty) {
        setState(() {
          _isConfirmPasswordNotEmpty = isNotEmpty;
        });
      }
    });
  }

  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    type = args?['type'] ?? 'register';
    debugPrint("type là $type");
    email = args?['email'] ?? '';
    otp = args?['otp'] as String? ?? '';
    countryCode = args?['countryCode'] as String;
    debugPrint("countryCode là $countryCode");
  }

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  /// 👉 Kiểm tra dữ liệu form trước khi gửi: tên, mật khẩu, xác nhận mật khẩu.
  bool _validateForm() {
    final localizations = S.of(context)!;

    if (type != 'reset-password' && _nameController.text.isEmpty) {
      _showError(localizations.required_field);
      return false;
    }

    if (_passwordController.text.isEmpty) {
      _showError(localizations.required_field);
      return false;
    }

    if (_passwordController.text.length < 6) {
      _showError(localizations.auth_password_min_length);
      return false;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showError(localizations.verification_does_not_match);
      return false;
    }

    return true;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.red));
  }

  /// 👉 Lấy email + otp từ route, gửi event hoàn tất đăng ký.
  void _submitForm() {
    if (!_validateForm()) return;

    // Lấy email và otp từ tham số route
    if (email!.isEmpty || otp!.isEmpty) {
      _showError(S.of(context)!.miss_registration_infomation);
      return;
    }
    if (type == 'reset-password') {
      context.read<AuthBloc>().add(
        ResetPasswordRequested(
          email: email!,
          otp: otp!,
          newPassword: _passwordController.text,
          countryCode: countryCode,
        ),
      );
      return;
    }

    // Nếu không phải reset-password thì mới đăng ký
    context.read<AuthBloc>().add(
      CompleteRegistrationRequested(
        email: email!,
        otp: otp!,
        countryCode: countryCode,
        password: _passwordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context)!;

    return PopScope(
      canPop: true,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
        ),
        body: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            debugPrint('state register: $state');
            if (state is RegistrationLoadding || state is ResetPasswordLoading) {
              LoaddingIndicator.show(context);
            } else if (state is RegistrationComplete || state is ResetPasswordSuccess) {
              if (!mounted) return;
              // Chuyển đến màn hình đăng nhập
              WidgetsBinding.instance.addPostFrameCallback((_) {
                LoaddingIndicator.hide(context); // <-- hide trước
                Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
              });
            } else if (state is RegistrationFailure) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                LoaddingIndicator.hide(context);
                handleError(context, state.error);
              });
            } else if (state is AuthFailure) {
              if (!mounted) return;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                LoaddingIndicator.hide(context);
                handleError(context, state.error);
              });
            }
          },
          builder: (context, state) {
            return SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: constraints.maxHeight),
                        child: Container(
                          margin: EdgeInsets.symmetric(horizontal: 30.w, vertical: 10.h),
                          child: Column(
                            spacing: 10.h,
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Hướng dẫn
                              Container(
                                child: Text(
                                  localizations.retrieve_password,
                                  style: GoogleFonts.inter(
                                    color: AppTheme.lightTextSecondaryColor,
                                    fontSize: 36.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              // Tên của bạn
                              if (type == 'register')
                                Container(
                                  child: CustomTextFormField(
                                    controller: _nameController,
                                    label: localizations.your_name,
                                    onValidate: (value) {
                                      if (value == null || value.isEmpty) {
                                        return localizations.required_field;
                                      }
                                      return null;
                                    },
                                  ),
                                ),

                              // Mật khẩu
                              Container(
                                child: TextFormField(
                                  controller: _passwordController,
                                  obscureText: !_isPasswordVisible,
                                  style: TextStyle(color: AppTheme.lightTextSecondaryColor),
                                  decoration: InputDecoration(
                                    hintText: localizations.your_password,
                                    hintStyle: TextStyle(color: AppTheme.lightTextSecondaryColor),
                                    prefixIcon: Icon(Icons.lock_outline, color: AppTheme.lightTextSecondaryColor),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                                        color: AppTheme.lightTextSecondaryColor,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _isPasswordVisible = !_isPasswordVisible;
                                        });
                                      },
                                    ),
                                    border: OutlineInputBorder(),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return localizations.required_field;
                                    }
                                    if (value.length < 6) {
                                      return localizations.auth_password_min_length;
                                    }
                                    return null;
                                  },
                                ),
                              ),

                              // Xác nhận mật khẩu
                              Container(
                                child: TextFormField(
                                  controller: _confirmPasswordController,
                                  obscureText: !_isConfirmPasswordVisible,
                                  style: TextStyle(color: AppTheme.lightTextSecondaryColor),
                                  decoration: InputDecoration(
                                    hintText: localizations.confirm_password,
                                    hintStyle: TextStyle(color: AppTheme.lightTextSecondaryColor),
                                    prefixIcon: Icon(Icons.lock_outline, color: AppTheme.lightTextSecondaryColor),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _isConfirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
                                        color: AppTheme.lightTextSecondaryColor,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                                        });
                                      },
                                    ),
                                    border: OutlineInputBorder(),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return localizations.required_field;
                                    }
                                    if (value != _passwordController.text) {
                                      return localizations.verification_does_not_match;
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              // Submit button section
                              Column(
                                children: [
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: GestureDetector(
                                      onTap: () {
                                        if (state is! AuthLoading) {
                                          _submitForm();
                                        }
                                      },
                                      child: Container(
                                        padding: EdgeInsets.all(10.w),
                                        decoration: BoxDecoration(
                                          color:
                                              (_isPasswordNotEmpty && _isConfirmPasswordNotEmpty)
                                                  ? AppTheme.getPrimaryColor(context)
                                                  : AppTheme.lightTextSecondaryColor.withOpacity(0.2),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.arrow_forward,
                                          size: 40,
                                          color: AppTheme.lightBackgroundColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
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
          },
        ),
      ),
    );
  }
}
