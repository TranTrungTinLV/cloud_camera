/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/auth/presentation/views/forgot_password.dart
///
/// ✅ Mục đích:
/// Màn hình nhập email để đặt lại mật khẩu.
///
/// ✅ Flow:
/// 1. Nhập email.
/// 2. Nhấn "Check Email".
/// 3. Điều hướng đến màn hình OTP với param `from: forgot_password`.
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/constants/contry_code.dart';
import 'package:camera_app/src/core/constants/key.storage.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/loading_indicator.dart';
import 'package:camera_app/src/core/utils/shared_preferences.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_event.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_state.dart';
import 'package:camera_app/src/features/auth/presentation/views/widgets/contry_picker_widget.dart';
import 'package:camera_app/src/widgets/CountryCodePicker.dart';
import 'package:camera_app/src/widgets/textFeild/textFormFeild.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailPhoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isEmailNotEmpty = false;

  String selectedCountryCode = "84"; // Default Vietnam
  String selectedCountryName = "Việt Nam"; // Default Vietnam

  @override
  void initState() {
    super.initState();
    _loadSavedCountryCode();
    _emailPhoneController.addListener(() {
      final isNotEmpty = _emailPhoneController.text.isNotEmpty;
      if (isNotEmpty != _isEmailNotEmpty) {
        setState(() {
          _isEmailNotEmpty = isNotEmpty;
        });
      }
    });
  }

  void _loadSavedCountryCode() async {
    final savedCode = await getItem(KeyStorage.selectedCountryCode);
    final savedName = await getItem(KeyStorage.selectedCountryName);

    if (savedCode != null && savedName != null) {
      setState(() {
        selectedCountryCode = savedCode;
        selectedCountryName = savedName;
      });
    }
  }

  void _showCountryCodePicker() {
    showModalBottomSheet(
      context: context,
      builder:
          (context) => CountryCodePicker(
            onCountrySelected: (code) async {
              final country = countryCodes.firstWhere((c) => c['code'] == code);
              setState(() {
                selectedCountryCode = code;
                selectedCountryName = country['country']!;
              });

              // Lưu vào SharedPreferences để đồng bộ với các màn hình khác
              await setItem(KeyStorage.selectedCountryCode, code);
              await setItem(KeyStorage.selectedCountryName, country['country']!);
            },
          ),
    );
  }

  @override
  void dispose() {
    // TODO: implement dispose
    _emailPhoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,

      appBar: AppBar(
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark, // Icon màu tối cho nền sáng
          statusBarBrightness: Brightness.light, // iOS
        ),
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthLoading) {
            LoaddingIndicator.show(context);
          }
          if (state is AuthFailure) {
            LoaddingIndicator.hide(context);
          } else if (state is VerifyCodeSuccess) {
            LoaddingIndicator.hide(context);
            Navigator.pushNamed(
              context,
              '/verify-otp',
              arguments: {
                'type': 'reset-password',
                'email': _emailPhoneController.text,
                'countryCode': selectedCountryCode,
              },
            );
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 30.w, vertical: 30.h),
                  child: Column(
                    spacing: 18.sp,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        S.of(context)!.retrieve_password,
                        style: GoogleFonts.inter(
                          color: AppTheme.lightTextSecondaryColor,
                          fontWeight: FontWeight.w500,
                          fontSize: 36.sp, // maintain scaling if needed
                        ),
                      ),
                      // Country picker - user có thể chọn country code
                      CountryPickerField(
                        selectedCountryName: selectedCountryName,
                        selectedCountryCode: selectedCountryCode,
                        onTap: _showCountryCodePicker,
                      ),
                      Form(
                        key: _formKey,
                        child: CustomTextFormField(
                          label: "Email",
                          color: AppTheme.lightTextSecondaryColor,
                          controller: _emailPhoneController,
                          onValidate: (value) {
                            if (value == null || value.isEmpty) {
                              return S.of(context)!.required_field;
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(right: 30.w),
                  child: GestureDetector(
                    onTap: () {
                      if (_formKey.currentState!.validate()) {
                        context.read<AuthBloc>().add(
                          SendVerifyCodeRequested(
                            _emailPhoneController.text,
                            selectedCountryCode, // sử dụng selectedCountryCode thay vì hard code
                            3, // type=3 để báo đang gọi sendVerifyCode cho reset password
                          ),
                        );
                      }
                    },
                    child: Container(
                      padding: EdgeInsets.all(10.w),
                      decoration: BoxDecoration(
                        color:
                            _isEmailNotEmpty
                                ? AppTheme.lightPrimaryColor
                                : AppTheme.lightTextSecondaryColor.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.arrow_forward, size: 30.w, weight: 600, color: AppTheme.lightBackgroundColor),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
