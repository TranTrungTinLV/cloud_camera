/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/user_profile/presentation/views/info_user_screen.dart
///
/// ✅ Mục đích:
/// Màn hình hiển thị thông tin tài khoản người dùng.
///
/// ✅ Chức năng:
/// - Hiển thị avatar, tên, email người dùng.
/// - Cho phép người dùng chỉnh sửa thông tin cá nhân.
/// - Truy cập nhanh các tính năng như Album, Trợ giúp.
/// - Danh sách các mục cài đặt cá nhân hoặc đăng xuất.
///
/// ✅ Nguồn dữ liệu:
/// - Lấy dữ liệu `User` từ `AuthBloc`
/// - Lấy dữ liệu từ `UserProfileBloc` (Tuya SDK)
/// - Fallback (nếu chưa đăng nhập) từ `SharedPreferences`
/// -------------------------------------------------------------------------

library;

import 'dart:io';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/app_localization_ext.dart';
import 'package:camera_app/src/core/utils/error_handler.dart';
import 'package:camera_app/src/core/utils/loading_indicator.dart';
import 'package:camera_app/src/features/auth/domain/entities/user.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_bloc.dart' show AuthBloc;
import 'package:camera_app/src/features/auth/presentation/bloc/auth_state.dart';
import 'package:camera_app/src/features/user_profile/user_profile.dart';
import 'package:camera_app/src/routes/app_routes.dart';
import 'package:camera_app/src/widgets/customIcon/custom_icons_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/ri.dart';

class InfoUserScreen extends StatefulWidget {
  const InfoUserScreen({super.key});

  @override
  State<InfoUserScreen> createState() => _InfoUserScreenState();
}

class _InfoUserScreenState extends State<InfoUserScreen> {
  String storedName = '';
  final _nicknameController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Gọi lấy thông tin người dùng từ Tuya SDK
    context.read<UserProfileBloc>().add(GetUserInfoRequested());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localization = S.of(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<UserProfileBloc, UserProfileState>(
          listener: (context, state) {
            if (state is GetUserInfoSuccess) {
              final userInfo = state.userInfo;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                // Cập nhật nickname từ Tuya SDK
                if (userInfo.nickname.isNotEmpty && _nicknameController.text != userInfo.nickname) {
                  _nicknameController.text = userInfo.nickname;
                }

                // Cập nhật phone từ Tuya SDK nếu có
                if (userInfo.phoneNumber.isNotEmpty) {
                  _phoneController.text = userInfo.phoneNumber;
                }
              });
            }
          },
        ),
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is CancelAccountLoading) {
              LoaddingIndicator.show(context);
            }
            if (state is CancelAccountSuccess || state is LogoutSuccess) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                LoaddingIndicator.hide(context);
                if (mounted) {
                  Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
                }
              });
            } else if (state is CancelAccountFailure) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                LoaddingIndicator.hide(context);
                handleError(context, state.message!);
              });
            }
          },
        ),
      ],
      child: BlocBuilder<UserProfileBloc, UserProfileState>(
        builder: (context, authState) {
          late final User user;
          if (authState is Authenticated || authState is AutoLoginSuccess) {
            user = (authState as dynamic).user;
          } else {
            user = User(
              name: localization?.please_login ?? 'Please login',
              email: '',
              profilePicture: '',
              phone: '',
              id: '',
              sessionId: '',
            );
          }
          return Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              actions: [Iconify(Ri.qr_scan_2_line, size: 25.sp)],
              actionsPadding: EdgeInsets.only(right: 20.sp),
            ),
            body: Container(
              margin: EdgeInsets.symmetric(horizontal: 20.sp),
              child: SingleChildScrollView(
                child: Column(
                  spacing: 10.sp,
                  children: [
                    _buildUserCard(context, user),

                    // ! Thêm các mục cấu hình khác
                    Container(
                      padding: EdgeInsets.all(10.sp),
                      margin: EdgeInsets.only(top: 16.h),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Column(
                        children: List.generate(
                          overViewSettingItem.length,
                          (index) => GestureDetector(
                            onTap: () {
                              final route = overViewSettingItem[index].routes;
                              final titleKey = overViewSettingItem[index].titleKey;
                              final title = S.of(context)?.getTranslation(titleKey) ?? titleKey;
                              if (route != null && route.trim().isNotEmpty) {
                                debugPrint("Navigating to: ");
                                Navigator.pushNamed(context, route, arguments: {'title': title, 'user': user});
                              }
                            },
                            child: Container(
                              child: Row(
                                spacing: 12.sp,
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12.r),
                                      color: Color(0xffD9D9D9),
                                    ),
                                    child: SvgPicture.asset(overViewSettingItem[index].img!),
                                  ),
                                  Expanded(
                                    child: Container(
                                      padding: EdgeInsets.only(bottom: 20.h, top: 20.h),

                                      decoration: BoxDecoration(
                                        color: Colors.transparent,
                                        border:
                                            index != overViewSettingItem.length - 1
                                                ? Border(bottom: BorderSide(width: 1.w, color: Color(0xffD9D9D9)))
                                                : null,
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            S.of(context)?.getTranslation(overViewSettingItem[index].titleKey) ??
                                                overViewSettingItem[index].titleKey,
                                            style: GoogleFonts.inter(fontSize: 16.sp, fontWeight: FontWeight.w600),
                                          ),
                                          Icon(Icons.arrow_forward_ios, color: AppTheme.lightPrimaryColor, size: 24.sp),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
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

  Widget _buildUserCard(BuildContext context, User user) {
    final ImageProvider<Object> imageProvider =
        (user.profilePicture != null && user.profilePicture!.startsWith('/'))
            ? FileImage(File(user.profilePicture!))
            : const AssetImage('assets/images/icons/user2.png') as ImageProvider<Object>;

    return Row(
      spacing: 12.sp,
      children: [
        CircleAvatar(radius: 50.r, backgroundImage: imageProvider),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              BlocBuilder<UserProfileBloc, UserProfileState>(
                builder: (context, state) {
                  final nickname =
                      state is GetUserInfoSuccess
                          ? state.userInfo.nickname.isNotEmpty
                              ? state.userInfo.nickname
                              : "Unknown"
                          : "Unknown";

                  return Text(
                    nickname,
                    style: GoogleFonts.inter(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).textTheme.displaySmall?.color ?? Colors.black,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickOptions(Color textColor, S localization) {
    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(10.sp)),
      padding: EdgeInsets.all(20.sp),
      child: Row(
        spacing: 13.sp,
        children: [
          columnIcons(title: 'Album', image: 'assets/images/icons/gallery.png', spacing: 5.sp, color: textColor),
          columnIcons(title: localization.help, image: 'assets/images/icons/help.png', spacing: 5.sp, color: textColor),
        ],
      ),
    );
  }

  List<Widget> _buildSettingsList(BuildContext context) {
    return List.generate(overViewSettingItem.length, (index) {
      final item = overViewSettingItem[index];
      final title = S.of(context)?.getTranslation(item.titleKey);
      final route = item.routes;

      return GestureDetector(
        onTap: () {
          if (route != null && route.trim().isNotEmpty) {
            Navigator.pushNamed(context, route, arguments: {'title': title});
          } else {
            Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
          }
        },
        child: Container(
          margin: EdgeInsets.only(bottom: 8.h),
          padding: EdgeInsets.all(16.sp),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(5.r), color: Theme.of(context).cardColor),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title ?? "", style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 16.sp)),
              Icon(
                route != null ? Icons.arrow_forward_ios : Icons.logout,
                color: route != null ? AppTheme.lightSecondButtonColor : AppTheme.lightErrorColor,
                size: 24.sp,
              ),
            ],
          ),
        ),
      );
    });
  }
}
