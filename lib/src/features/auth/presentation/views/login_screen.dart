import 'dart:io';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/constants/contry_code.dart';
import 'package:camera_app/src/core/constants/key.storage.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/error_handler.dart';
import 'package:camera_app/src/core/utils/loading_indicator.dart';
import 'package:camera_app/src/core/utils/shared_preferences.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_event.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_state.dart';
import 'package:camera_app/src/features/auth/presentation/views/widgets/contry_picker_widget.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/routes/app_routes.dart';
import 'package:camera_app/src/widgets/CountryCodePicker.dart';
import 'package:camera_app/src/widgets/textFeild/textFormFeild.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // Google Sign-In instance
  final GoogleSignIn signIn = GoogleSignIn.instance;

  bool isChecked = false;
  String selectedCountryCode = "84";
  String selectedCountryName = "Việt Nam";

  @override
  void initState() {
    super.initState();

    _loadRememberedAccount();
    _loadSavedCountryCode();
    usernameController.text = '';
    passwordController.text = '';

    // Configure Google Sign-In
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await signIn.initialize(
        serverClientId: "<serverClientId>",
      );
    });
  }

  void _loadRememberedAccount() async {
    final remembered = await getItem(KeyStorage.isRemember) == 'true';
    final savedUsername = await getItem(KeyStorage.username) ?? '';
    final savedPassword = await getItem(KeyStorage.password) ?? '';

    if (remembered) {
      setState(() {
        isChecked = true;
        usernameController.text = savedUsername;
        passwordController.text = savedPassword;
      });
    }
  }

  void _loadSavedCountryCode() async {
    final savedCode = await getItem(KeyStorage.selectedCountryCode);
    final savedName = await getItem(KeyStorage.selectedCountryName);
    if (savedCode != null && savedCode.isNotEmpty && savedName != null && savedName.isNotEmpty) {
      setState(() {
        selectedCountryCode = savedCode;
        selectedCountryName = savedName;
      });
    } else {
      // Nếu chưa có saved data, set default Vietnam và lưu luôn
      await setItem(KeyStorage.selectedCountryCode, "84");
      await setItem(KeyStorage.selectedCountryName, "Việt Nam");
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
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

  void _handleLogin(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    debugPrint('google');
    final localizations = S.of(context)!;
    if (!isChecked) {
      handleError(context, localizations.please_accept_terms);
      return;
    }

    await setItem(KeyStorage.isRemember, 'true');
    await setItem(KeyStorage.username, usernameController.text);
    await setItem(KeyStorage.password, passwordController.text);

    context.read<AuthBloc>().add(LoginRequested(usernameController.text, passwordController.text, selectedCountryCode));
  }

  // void _handleFacebookLogin(BuildContext context) async {
  //   final localizations = S.of(context)!;
  //   if (!isChecked) {
  //     handleError(context, localizations.please_accept_terms);
  //     return;
  //   }
  //   try {
  //     await signIn.signOut();
  //     final LoginResult result = await FacebookAuth.instance.login(
  //       permissions: ['email', 'public_profile'],
  //       loginTracking: LoginTracking.enabled,
  //       loginBehavior: LoginBehavior.nativeWithFallback,
  //     );

  //     if (result.status == LoginStatus.success) {
  //       final token = result.accessToken;

  //       if (token == null) {
  //         handleError(context, localizations.facebook_token_error);
  //         return;
  //       }

  //       final tokenString = token.tokenString;
  //       final userData = await FacebookAuth.instance.getUserData();

  //       context.read<AuthBloc>().add(FacebookLoginRequested(selectedCountryCode, tokenString));
  //     } else if (result.status == LoginStatus.cancelled) {
  //       if (mounted) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           SnackBar(
  //             backgroundColor: Theme.of(context).cardColor,
  //             content: Text(
  //               localizations.login_cancelled,
  //               style: Theme.of(context).textTheme.labelMedium?.copyWith(color: AppTheme.getBackgroundColor(context)),
  //             ),
  //           ),
  //         );
  //       }
  //     } else {
  //       handleError(context, localizations.facebook_login_failed);
  //     }
  //   } catch (e) {
  //     handleError(context, localizations.facebook_login_error(e.toString()));
  //     debugPrint("facebook error::::$e");
  //   }
  // }

  void _handleGoogleLogin(BuildContext context) async {
    final localizations = S.of(context)!;

    // Kiểm tra checkbox trước khi đăng nhập
    if (!isChecked) {
      handleError(context, localizations.please_accept_terms);
      return;
    }

    try {
      // Đăng xuất trước để đảm bảo có thể chọn tài khoản mới
      // await signIn.signOut();

      // Đăng nhập với Google sử dụng authenticate()
      final GoogleSignInAccount account = await signIn.authenticate();

      // Lấy authentication tokens
      final GoogleSignInAuthentication auth = account.authentication;
      if (auth.idToken != null) {
        // Gọi Google login event với ID token
        context.read<AuthBloc>().add(GoogleLoginRequested(selectedCountryCode, auth.idToken!));
      } else {
        if (!mounted) return;
        handleError(context, localizations.google_login_failed);
      }
    } catch (e) {
      if (!mounted) return;
      handleError(context, localizations.google_login_failed);
    }
  }

  void _handleAppleLogin(BuildContext context) async {
    try {
      // Khởi tạo Apple Sign In
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
      );

      debugPrint("Apple userIdentifier: ${credential.userIdentifier}");
      debugPrint("Apple email: ${credential.email}");
      debugPrint("Apple givenName: ${credential.givenName}");
      debugPrint("Apple familyName: ${credential.familyName}");

      // Chuyển identityToken từ bytes sang string
      final idToken = credential.identityToken;
      if (idToken != null) {
        // Tạo extraInfo theo format của Tuya SDK
        final nickname = credential.givenName ?? "";
        final extraInfo = {
          "userIdentifier": credential.userIdentifier ?? "",
          "email": credential.email ?? "",
          "nickname": nickname,
          "snsNickname": nickname,
        };

        debugPrint("Apple extraInfo: $extraInfo");

        // Gọi Apple login event với ID token và extraInfo
        context.read<AuthBloc>().add(AppleLoginRequested(selectedCountryCode, idToken, extraInfo));
      } else {
        handleError(context, 'Không lấy được Identity Token từ Apple');
      }
    } catch (e) {
      debugPrint('Apple login error: $e');
      handleError(context, 'Lỗi đăng nhập Apple: $e');
    }
  }

  Widget _buildLoginForm(BuildContext context) {
    final localizations = S.of(context);

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          children: [
            // Country picker - user có thể chọn country code
            CountryPickerField(
              selectedCountryName: selectedCountryName,
              selectedCountryCode: selectedCountryCode,
              onTap: _showCountryCodePicker,
            ),

            SizedBox(height: 10.h),
            CustomTextFormField(
              controller: usernameController,
              label: localizations?.user_name ?? "",
              color: AppTheme.lightTextSecondaryColor,
              onChanged: (_) => setState(() {}),
              onValidate: (value) {
                if (value == null || value.isEmpty) {
                  return localizations?.required_field ?? 'Trường này là bắt buộc';
                }
                return null;
              },
            ),

            SizedBox(height: 20.h),
            CustomTextFormField(
              controller: passwordController,
              label: localizations?.password ?? "",
              color: AppTheme.lightTextSecondaryColor,
              onChanged: (_) => setState(() {}),
              isPassword: true,
              onValidate: (value) {
                if (value == null || value.isEmpty) {
                  return localizations?.required_field ?? 'Trường này là bắt buộc';
                }
                return null;
              },
            ),

            _buildOptionsRow(localizations),
          ],
        ),
        _buildButtons(context, localizations),
      ],
    );
  }

  Widget _buildOptionsRow(S? localizations) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/forgot-password'),
            child: Padding(
              padding: EdgeInsets.only(right: 6.w),
              child: Text(
                localizations?.forgot_password ?? "Forgot Password",
                style: GoogleFonts.inter(color: AppTheme.lightTextSecondaryColor, fontSize: 12.sp),
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              _handleLogin(context);
            },
            child: Padding(
              padding: EdgeInsets.only(right: 0.w),
              child: Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color:
                      (passwordController.text.isNotEmpty && usernameController.text.isNotEmpty && isChecked)
                          ? AppTheme.lightPrimaryColor
                          : AppTheme.lightTextSecondaryColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.arrow_forward, size: 40, weight: 600, color: AppTheme.lightBackgroundColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButtons(BuildContext context, S? localizations) {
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
                  text: '${localizations!.privacy_agreement} ',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 15.sp),
                  children: <TextSpan>[
                    TextSpan(
                      text: localizations.four_Sgen_privacy,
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
              // child: Text(
              //   " ",
              //   style: GoogleFonts.inter(fontSize: 12.sp),
              // ),
            ),
          ],
        ),

        SizedBox(
          width: 300,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(child: Divider(height: 20, thickness: 1, color: AppTheme.lightTextSecondaryColor)),
              Container(
                margin: EdgeInsets.symmetric(horizontal: 8),
                child: Center(
                  child: Text(
                    localizations.option_login ?? 'Hoặc đăng nhập với',
                    style: TextStyle(color: AppTheme.lightTextSecondaryColor, fontSize: 13),
                  ),
                ),
              ),
              Expanded(child: Divider(height: 20, thickness: 1, color: AppTheme.lightTextSecondaryColor)),
            ],
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 30.w,
          children: [
            // Google Login Button
            GestureDetector(
              onTap: () => _handleGoogleLogin(context),
              child: Container(
                width: 47.w,
                height: 47.h,
                decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.getDarkBackgroundColor(context)),
                child: Center(child: Image.asset('assets/images/icons/google.png', width: 30.w, height: 30.h)),
              ),
            ),
            // Apple Login Button (chỉ hiển thị trên iOS)
            if (Platform.isIOS)
              GestureDetector(
                onTap: () => _handleAppleLogin(context),
                child: Container(
                  width: 47.w,
                  height: 47.h,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.getDarkBackgroundColor(context)),
                  child: Center(child: Icon(Icons.apple, size: 30, color: Colors.white)),
                ),
              ),
          ],
        ),

        // Facebook Login Button
        // GestureDetector(
        //   onTap: () => _handleFacebookLogin(context),
        //   child: Container(
        //     width: 47.w,
        //     height: 47.h,
        //     decoration: BoxDecoration(shape: BoxShape.circle, color: Color(0xffF1874C)),
        //     child: Center(child: Image.asset('assets/images/icons/facebook.png', width: 30.w, height: 30.h)),
        //   ),
        // ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Scaffold(
      resizeToAvoidBottomInset: false,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AppTheme.lightTextColor),
        actionsPadding: EdgeInsets.only(right: 23.w),
        actions: [
          TextButton(
            onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/register', (route) => false),
            child: Text(
              localizations!.register,
              style: GoogleFonts.inter(fontSize: 16.sp, color: AppTheme.lightPrimaryColor, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),

      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (_, state) {
          if (state is AuthLoading) {
            LoaddingIndicator.show(context);
          }
          if (state is AuthFailure) {
            LoaddingIndicator.hide(context);
            handleError(context, state.error);
          } else if (state is Authenticated) {
            context.read<TuyaCameraBloc>().add(GetCurrentHomeIdEvent());
            LoaddingIndicator.hide(context);
            Navigator.pushNamedAndRemoveUntil(context, '/bottomNavigation', (route) => false, arguments: state.user);
          }
        },
        builder: (context, state) {
          return Form(
            key: _formKey,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 60.h),
              child: Column(
                spacing: 18.h,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizations.welcome,
                    style: GoogleFonts.inter(
                      color: AppTheme.lightTextSecondaryColor,
                      fontSize: 36.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Expanded(child: _buildLoginForm(context)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
