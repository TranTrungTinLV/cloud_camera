/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/user_profile/presentation/views/edit_user_screen.dart
///
/// ✅ Mục đích:
/// Màn hình chỉnh sửa thông tin tài khoản người dùng - Đã tối ưu
///
/// ✅ Cải tiến:
/// 1. Tối ưu code structure
/// 2. Thêm popup xác nhận xóa tài khoản
/// 3. Cải thiện UX với countdown timer
/// 4. Tách riêng logic và UI
/// -------------------------------------------------------------------------
library;

import 'dart:async';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/enums/customButtonType.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/error_handler.dart';
import 'package:camera_app/src/core/utils/loading_indicator.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_event.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_state.dart';
import 'package:camera_app/src/features/user_profile/user_profile.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:camera_app/src/widgets/textFeild/textFormFeild.dart';
import 'package:camera_app/src/widgets/toast/toast_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../widgets/delete_account_dialog.dart';

class EditUserScreen extends StatefulWidget {
  const EditUserScreen({super.key});

  @override
  State<EditUserScreen> createState() => _EditUserScreenState();
}

class _EditUserScreenState extends State<EditUserScreen> {
  late final TextEditingController _nicknameController = TextEditingController();
  TuyaUserInfo? user;
  String? username;
  String? email;

  @override
  void initState() {
    super.initState();
    context.read<UserProfileBloc>().add(GetUserInfoRequested());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadUserData();
  }

  void _loadUserData() {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    user = args?['user'];
    username = user?.nickname;
    email = user?.email;

    if (username?.trim().isNotEmpty == true && username != email) {
      _nicknameController.text = username!;
    } else {
      _nicknameController.text = '';
    }
  }

  String _translateMessage(S l10n, String key) {
    final messages = {
      'update_user_success': l10n.update_user_success,
      'update_user_error': l10n.update_user_error,
      'delete_user_success': l10n.delete_user_success,
      'delete_user_error': l10n.delete_user_error,
      'update_nickname_success': l10n.update_nickname_success,
      'update_nickname_error': l10n.update_nickname_error,
      'get_user_info_error': l10n.get_user_info_error,
      'update_location_success': l10n.update_location_success,
      'update_location_error': l10n.update_location_error,
    };
    return messages[key] ?? l10n.unknown_error;
  }

  void _handleUpdateNickname(BuildContext context) {
    final nickname = _nicknameController.text.trim();
    if (nickname.isEmpty) {
      ToastMessage.showErrorToast(S.of(context)!.enter_displayName);
      return;
    }
    context.read<UserProfileBloc>().add(UpdateUserNicknameRequested(nickname));
  }

  void _handleResetPassword(BuildContext context) {
    if (email == null) return;
    context.read<AuthBloc>().add(SendVerifyCodeRequested(email!, "84", 3));
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (dialogContext) => DeleteAccountDialog(
            onConfirm: () {
              Navigator.of(dialogContext).pop();
              context.read<AuthBloc>().add(CancelAccountRequested());
            },
          ),
    );
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      resizeToAvoidBottomInset: false, // Không resize toàn bộ scaffold
      body: MultiBlocListener(
        listeners: [
          BlocListener<UserProfileBloc, UserProfileState>(listener: _handleUserProfileState),
          BlocListener<AuthBloc, AuthState>(listener: _handleAuthState),
        ],
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    children: [
                      SizedBox(height: 20.h),
                      _buildUserInfo(context),
                      SizedBox(height: 30.h),
                      _buildNicknameField(localizations),
                      SizedBox(height: 16.h),
                      _buildResetPasswordButton(context, localizations),
                      SizedBox(height: 150.h), // Tạo khoảng trống cho buttons ở dưới
                    ],
                  ),
                ),
              ),
              // Container chứa 2 buttons
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Button "Cập nhật" - sẽ được đẩy lên bởi keyboard
                  AnimatedContainer(
                    duration: Duration(milliseconds: 200),
                    padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: keyboardHeight),
                    child: CustomBottom(
                      onPressed: () => _handleUpdateNickname(context),
                      title: localizations?.update_display_name ?? 'Cập Nhật Tên Hiển Thị',
                      vertical: 0,
                      horizontal: 0,
                    ),
                  ),
                  // Button "Xóa tài khoản" - cố định, không bị đẩy
                  // if (keyboardHeight == 0) // Chỉ hiện khi không có keyboard
                  Container(
                    padding: EdgeInsets.only(
                      left: 16.w,
                      right: 16.w,
                      bottom: 20.h,
                      top: keyboardHeight == 0 ? 10.h : 0.h,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: Offset(0, -2)),
                      ],
                    ),
                    child: CustomBottom(
                      type: CustomButtonType.outline,
                      colour: Colors.red,
                      onPressed: () => _showDeleteAccountDialog(context),
                      title: localizations?.cancel_account ?? 'Xóa Tài Khoản',
                      vertical: 0,
                      horizontal: 0,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 5.w),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back),
            color: AppTheme.lightPrimaryColor,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildUserInfo(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 120.w,
          height: 120.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.grey[300],
            image: DecorationImage(image: AssetImage('assets/images/icons/user2.png'), fit: BoxFit.cover),
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          username ?? "",
          style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 18.sp, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 4.h),
        Text(
          email ?? 'Unknown Email',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 14.sp, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildNicknameField(S? localizations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: 8.h),
          child: Text(
            localizations?.nick_name ?? 'Biệt danh',
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w500),
          ),
        ),
        CustomTextFormField(
          label: localizations?.display_name ?? 'Nhập tên hiển thị của bạn',
          controller: _nicknameController,
          color: const Color.fromARGB(255, 129, 121, 121),
        ),
      ],
    );
  }

  Widget _buildResetPasswordButton(BuildContext context, S? localizations) {
    return InkWell(
      onTap: () => _handleResetPassword(context),
      borderRadius: BorderRadius.circular(5.r),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(5.r),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: Offset(0, 2))],
        ),
        padding: EdgeInsets.all(16.sp),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(localizations?.reset_password ?? "Đặt lại mật khẩu", style: TextStyle(fontSize: 15.sp)),
            Icon(Icons.arrow_forward, color: AppTheme.lightPrimaryColor, size: 24.sp),
          ],
        ),
      ),
    );
  }

  void _handleUserProfileState(BuildContext context, UserProfileState state) {
    final localizations = S.of(context);

    if (state is UpdateLocationLoading || state is UpdateUserLoading) {
      LoaddingIndicator.show(context);
    }

    if (state is UpdateUserLoaded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        LoaddingIndicator.hide(context);
        Navigator.pop(context);
        ToastMessage.showSuccessToast(_translateMessage(localizations!, state.messageKey));
      });
    }

    if (state is UpdateLocationLoaded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        LoaddingIndicator.hide(context);
        ToastMessage.showSuccessToast(_translateMessage(localizations!, state.messageKey));
      });
    }

    if (state is UpdateUserNicknameLoading) {
      LoaddingIndicator.show(context);
    }

    if (state is UpdateUserNicknameSuccess) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        LoaddingIndicator.hide(context);
        setState(() {
          username = state.nickname;
          _nicknameController.text = state.nickname;
        });
        context.read<UserProfileBloc>().add(GetUserInfoRequested());
        ToastMessage.showSuccessToast(_translateMessage(localizations!, state.messageKey));
        await Future.delayed(Duration(milliseconds: 300));
        Navigator.pop(context, true);
      });
    }

    if (state is GetUserInfoSuccess) {
      final userInfo = state.userInfo;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (userInfo.nickname.isNotEmpty && _nicknameController.text.trim() != userInfo.nickname.trim()) {
          _nicknameController.text = userInfo.nickname;
          username = userInfo.nickname;
        }
      });
    }

    if (state is UserProfileFailure) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        LoaddingIndicator.hide(context);
        ToastMessage.showErrorToast(_translateMessage(localizations!, state.errorKey));
      });
    }
  }

  void _handleAuthState(BuildContext context, AuthState state) {
    if (state is VerifyCodeLoading) {
      LoaddingIndicator.show(context);
    }

    if (state is AuthFailure) {
      LoaddingIndicator.hide(context);
      handleError(context, state.error);
    }

    if (state is VerifyCodeSuccess) {
      LoaddingIndicator.hide(context);
      Navigator.pushNamed(
        context,
        '/verify-otp',
        arguments: {'email': email, 'type': 'reset-password', 'countryCode': '84'},
      );
    }

    if (state is CancelAccountSuccess) {
      LoaddingIndicator.hide(context);
      ToastMessage.showSuccessToast(
        S.of(context)?.auth_cancel_account_success ?? "Account deletion requested successfully.",
      );
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    }
  }
}
