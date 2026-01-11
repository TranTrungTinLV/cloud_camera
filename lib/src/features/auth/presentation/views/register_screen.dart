/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/auth/presentation/views/register_screen.dart
///
/// ✅ Mục đích:
/// Màn hình đăng ký tài khoản người dùng mới.
///
/// ✅ Flow:
/// 1. Người dùng chọn quốc gia và nhập email/số điện thoại.
/// 2. Tick đồng ý điều khoản.
/// 3. Gửi event `RegisterRequested` đến AuthBloc.
/// 4. Bloc trả về `WaitingForOtp` → chuyển đến màn hình xác thực OTP.
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/constants/contry_code.dart';
import 'package:camera_app/src/core/constants/key.storage.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/error_handler.dart';
import 'package:camera_app/src/core/utils/loading_indicator.dart';
import 'package:camera_app/src/core/utils/shared_preferences.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_event.dart';
import 'package:camera_app/src/features/auth/presentation/views/widgets/contry_picker_widget.dart';
import 'package:camera_app/src/routes/app_routes.dart';
import 'package:camera_app/src/widgets/CountryCodePicker.dart';
import 'package:camera_app/src/widgets/textFeild/textFormFeild.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  bool isCheckedTerms = false;
  bool isCheckedEmail = false;
  String selectedCountryCode = "+84"; // Default Vietnam
  String selectedCountryName = "Việt Nam"; // Default Vietnam
  bool isChecked = false;
  final TextEditingController passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final TextEditingController _emailPhoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSavedCountryCode();
  }

  void _loadSavedCountryCode() async {
    final savedCode = await getItem(KeyStorage.selectedCountryCode);
    final savedName = await getItem(KeyStorage.selectedCountryName);

    if (savedCode != null && savedName != null && savedCode.isNotEmpty && savedName.isNotEmpty) {
      setState(() {
        selectedCountryCode = savedCode.startsWith('+') ? savedCode : '+$savedCode';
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
                selectedCountryCode = '+$code';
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
    _emailPhoneController.dispose();
    super.dispose();
  }

  /// 👉 Xử lý nút "Tiếp tục": kiểm tra form + điều khoản, gửi event đăng ký.
  void _handleRegister() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Yêu cầu tick checkbox giống bên login
    if (!isChecked) {
      handleError(context, S.of(context)!.please_accept_terms);
      return;
    }
    context.read<AuthBloc>().add(
      SendVerifyCodeRequested(
        _emailPhoneController.text,
        selectedCountryCode.replaceAll('+', ''),
        1, // type=1 để báo đang gọi sendVerifyCode bên Kotlin SDK
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = S.of(context);
    return Scaffold(
      // Allow content to resize when keyboard appears
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AppTheme.lightTextColor),
        actionsPadding: EdgeInsets.only(right: 23.w),
        actions: [
          TextButton(
            onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false),
            child: Text(
              localization!.login,
              style: GoogleFonts.inter(fontSize: 16.sp, color: AppTheme.lightPrimaryColor, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthLoading) {
            LoaddingIndicator.show(context);
          }
          if (state is AuthFailure) {
            LoaddingIndicator.hide(context);
            handleError(context, state.error);
          } else if (state is VerifyCodeSuccess) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              LoaddingIndicator.hide(context);
              // Chuyển đến màn hình xác thực OTP
              Navigator.pushNamed(
                context,
                '/verify-otp',
                arguments: {
                  'email': _emailPhoneController.text,
                  'password': passwordController.text,
                  'countryCode': selectedCountryCode.replaceAll('+', ''),
                  'type': 'register', // type=register để báo đang gọi verifyCodeTuYa bên Kotlin SDK
                },
              );
            });
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: Form(
              key: _formKey,
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 60.h, horizontal: 30.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  spacing: 18.h,
                  children: [
                    _buildHeader(localization),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            spacing: 15.h,
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              // Country picker - user có thể chọn country code
                              CountryPickerField(
                                selectedCountryName: selectedCountryName,
                                selectedCountryCode: selectedCountryCode.replaceAll('+', ''),
                                onTap: _showCountryCodePicker,
                              ),

                              /// 👉 Field nhập email hoặc số điện thoại có validate định dạng.
                              _buildEmailPhoneField(),
                              CustomTextFormField(
                                controller: passwordController,
                                isPassword: true,
                                label: localization.password,
                                color: AppTheme.getTextFeildColor(context),
                                onValidate: (value) {
                                  if (value == null || value.isEmpty) {
                                    return S.of(context)!.required_field;
                                  }
                                  if (value.length < 6) {
                                    return S.of(context)!.password_too_short; // nhớ thêm key này vào S.of
                                  }

                                  return null;
                                },
                              ),
                              CustomTextFormField(
                                controller: _confirmPasswordController,
                                label: localization.confirm_password,
                                color: AppTheme.getTextFeildColor(context),
                                isPassword: true,
                                onChanged: (_) => setState(() {}),
                                onValidate: (value) {
                                  if (value == null || value.isEmpty) {
                                    return S.of(context)!.required_field;
                                  }
                                  if (value != passwordController.text) {
                                    return S.of(context)!.password_not_match; // thêm key này vào localization
                                  }
                                  return null;
                                },
                              ),

                              // SizedBox(height: 20.h),
                              GestureDetector(
                                onTap: () {
                                  _handleRegister();
                                },
                                child: Container(
                                  padding: EdgeInsets.all(10.w),
                                  decoration: BoxDecoration(
                                    color:
                                        (_emailPhoneController.text.isNotEmpty &&
                                                passwordController.text.isNotEmpty &&
                                                _confirmPasswordController.text.isNotEmpty &&
                                                isChecked)
                                            ? AppTheme.lightPrimaryColor
                                            : AppTheme.lightTextSecondaryColor.withOpacity(0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.arrow_forward,
                                    size: 40,
                                    weight: 600,
                                    color: AppTheme.lightBackgroundColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          _buildButtons(localization, state),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Xây dựng tiêu đề trang đăng ký
  Widget _buildHeader(S? localization) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.h),
      child: Text(
        localization?.register ?? "Register",
        style: Theme.of(
          context,
        ).textTheme.displaySmall?.copyWith(color: AppTheme.lightTextSecondaryColor, fontSize: 36.sp),
      ),
    );
  }

  /// 👉 Field nhập email hoặc số điện thoại có validate định dạng.
  Widget _buildEmailPhoneField() {
    return CustomTextFormField(
      controller: _emailPhoneController,
      color: AppTheme.lightTextSecondaryColor,
      label: S.of(context)!.email_phone,
      onValidate: (value) {
        if (value == null || value.isEmpty) {
          return S.of(context)!.required_field;
        }

        // Kiểm tra định dạng email
        final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
        final phoneRegex = RegExp(r'^(0|\+84)([0-9]{9,10})$');

        if (!emailRegex.hasMatch(value) && !phoneRegex.hasMatch(value)) {
          return S.of(context)?.invalid_format;
        }

        return null;
      },
    );
  }

  Widget _buildCheckboxes(S? localization) {
    return Column(
      children: [
        /// 👉 Hiển thị một checkbox với văn bản tùy chỉnh.
        _buildCheckboxRow(
          value: isCheckedTerms,
          onChanged: (value) => setState(() => isCheckedTerms = value!),
          text: RichText(
            text: TextSpan(
              text: '${localization?.agree} ',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppTheme.lightSurfaceColor, fontSize: 15.sp),
              children: [
                TextSpan(
                  text: '${localization?.user_agreement} ',
                  style: TextStyle(color: AppTheme.lightSecondButtonColor),
                ),
                TextSpan(text: '& '),
                TextSpan(
                  text: localization?.privacy_protection,
                  style: TextStyle(color: AppTheme.lightSecondButtonColor),
                ),
              ],
            ),
          ),
        ),

        /// 👉 Hiển thị một checkbox với văn bản tùy chỉnh.
        _buildCheckboxRow(
          value: isCheckedEmail,
          onChanged: (value) => setState(() => isCheckedEmail = value!),
          text: Text(
            localization?.agree_receive_email ?? "Agree to receive promotional emails",
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.lightSurfaceColor, fontSize: 15.sp),
          ),
        ),
      ],
    );
  }

  /// 👉 Hiển thị một checkbox với văn bản tùy chỉnh.
  Widget _buildCheckboxRow({required bool value, required ValueChanged<bool?> onChanged, required Widget text}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(
          value: value,
          side: WidgetStateBorderSide.resolveWith(
            (states) => BorderSide(width: 1.0, color: AppTheme.lightSecondButtonColor),
          ),
          onChanged: onChanged,
          checkColor: AppTheme.lightSecondButtonColor,
          activeColor: Colors.transparent,
        ),
        Expanded(child: text),
      ],
    );
  }

  /// Xây dựng phần nút đăng ký và đăng nhập
  Widget _buildButtons(S? localization, AuthState state) {
    return Column(
      spacing: 18.h,
      children: [
        Row(
          children: [
            Checkbox(
              value: isChecked,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50), // ✅ làm tròn
              ),
              // shape: Sa,
              side: MaterialStateBorderSide.resolveWith((states) => BorderSide(width: 1.0, color: Colors.orange)),
              onChanged: (value) {
                setState(() {
                  isChecked = value!;
                });
              },

              checkColor: Colors.orange,
              activeColor: Colors.transparent,
            ),
            Expanded(
              child: RichText(
                text: TextSpan(
                  text: '${localization!.privacy_agreement} ',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 15.sp),
                  children: <TextSpan>[
                    TextSpan(
                      text: localization.four_Sgen_privacy,
                      style: TextStyle(color: AppTheme.getPrimaryColor(context)),
                      recognizer:
                          TapGestureRecognizer()
                            ..onTap = () {
                              Navigator.pushNamed(context, AppRoutes.privacyPolicy);
                            },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
