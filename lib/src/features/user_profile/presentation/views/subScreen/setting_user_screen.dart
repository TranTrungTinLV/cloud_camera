import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/app_localization_ext.dart';
import 'package:camera_app/src/core/utils/error_handler.dart';
import 'package:camera_app/src/core/utils/loading_indicator.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_event.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_state.dart';
import 'package:camera_app/src/features/notifications/notifications.dart';
import 'package:camera_app/src/features/user_profile/user_profile.dart';
import 'package:camera_app/src/routes/app_routes.dart';
import 'package:camera_app/src/widgets/customSwitch/switch_custom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class SettingUserScreen extends StatefulWidget {
  const SettingUserScreen({super.key});

  @override
  State<SettingUserScreen> createState() => _SettingUserScreenState();
}

class _SettingUserScreenState extends State<SettingUserScreen> {
  String? title;
  late TuyaUserInfo user;
  bool isPushEnabled = false;
  bool isUpdatingPushStatus = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    title = args?['title'];

    final state = context.read<UserProfileBloc>().state;
    if (state is GetUserInfoSuccess) {
      user = state.userInfo;
    }
  }

  // Tạo danh sách các item không bao gồm push notification
  List<SettingUserEntity> get _filteredSettingItems {
    return settingUserItem.where((item) => item.titleKey != 'enable_message_alert').toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final localizations = S.of(context)!;
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is CancelAccountLoading) {
              LoaddingIndicator.show(context);
            } else if (state is CancelAccountSuccess || state is LogoutSuccess) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                LoaddingIndicator.hide(context);
                Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
              });
            } else if (state is CancelAccountFailure) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                LoaddingIndicator.hide(context);
                handleError(context, state.message!);
              });
            }
          },
        ),
        BlocListener<UserProfileBloc, UserProfileState>(
          listener: (context, state) {
            if (state is CancelAccountLoading) {
              LoaddingIndicator.show(context);
            } else if (state is CancelAccountSuccess) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                LoaddingIndicator.hide(context);
                Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
              });
            } else if (state is CancelAccountFailure) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                LoaddingIndicator.hide(context);
                // handleError(context, state.message!);
              });
            }
          },
        ),
        BlocListener<NotificationsBloc, NotificationsState>(
          listener: (context, state) {
            if (state is NotificationsLoading) {
              setState(() {
                isUpdatingPushStatus = true;
              });
            } else if (state is GetPushStatusSuccess) {
              setState(() {
                isPushEnabled = state.isPushEnabled;
                isUpdatingPushStatus = false;
              });
            } else if (state is SetPushStatusSuccess) {
              setState(() {
                isPushEnabled = state.isPushEnabled;
                isUpdatingPushStatus = false;
              });
            } else if (state is NotificationsFailure) {
              setState(() {
                isUpdatingPushStatus = false;
              });
              handleError(context, state.message);
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          iconTheme: IconThemeData(color: AppTheme.lightPrimaryColor),
          title: Text(title ?? '', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp)),
        ),
        body: SafeArea(
          child: Container(
            margin: EdgeInsets.only(top: 20.sp),
            child: SingleChildScrollView(
              child: Column(
                spacing: 20.h,
                children: [
                  // First item (Edit Profile)
                  _buildFirstSettingItem(isDarkMode),

                  // Items 1-3 (after first item)
                  _buildSettingItemGroup(_filteredSettingItems.sublist(1, 4), isDarkMode),
                  // Logout button
                  _buildLogoutButton(localizations),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFirstSettingItem(bool isDarkMode) {
    return GestureDetector(
      onTap: () async {
        final route = _filteredSettingItems[0].routes;
        final titleKey = _filteredSettingItems[0].titleKey;
        final title = S.of(context)?.getTranslation(titleKey) ?? titleKey;

        if (route != null && route.trim().isNotEmpty) {
          debugPrint("Navigating to: $route");

          final result = await Navigator.pushNamed(context, route, arguments: {'title': title, 'user': user});

          // Nếu màn hình EditUserScreen pop về có kết quả
          if (result == true) {
            debugPrint("🔄 Đang refetch info từ Tuya sau khi sửa");
            context.read<UserProfileBloc>().add(GetUserInfoRequested());

            // Optional: delay nhỏ rồi gọi setState để rebuild lại user
            Future.delayed(const Duration(milliseconds: 100), () {
              final state = context.read<UserProfileBloc>().state;
              if (state is GetUserInfoSuccess) {
                setState(() {
                  user = state.userInfo;
                });
              }
            });
          }
        }
      },
      child: _buildSettingItemContainer(isDarkMode: isDarkMode, item: _filteredSettingItems[0], customSwitch: null),
    );
  }

  Widget _buildPushNotificationItem(bool isDarkMode) {
    return GestureDetector(
      onTap: () {
        // Không làm gì khi tap vào item push notification
      },
      child: Container(
        padding: EdgeInsets.all(20.sp),
        color: Theme.of(context).cardColor,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              spacing: 18.sp,
              children: [
                Image.asset(
                  isDarkMode
                      ? 'assets/images/icons/setting/mynaui_chart-column-decreasing-night.png'
                      : 'assets/images/icons/setting/mynaui_chart-column-decreasing.png',
                  width: 24.w,
                  height: 24.h,
                ),
                Text(
                  S.of(context)?.getTranslation('enable_message_alert') ?? 'enable_message_alert',
                  style: GoogleFonts.inter(fontSize: 16.sp, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            Stack(
              children: [
                CustomSwitch(
                  value: isPushEnabled,
                  onChanged: (value) {
                    if (!isUpdatingPushStatus) {
                      context.read<NotificationsBloc>().add(SetPushStatusRequested(value));
                    }
                  },
                ),
                if (isUpdatingPushStatus)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Center(
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingItemGroup(List<SettingUserEntity> items, bool isDarkMode) {
    return Column(
      children: List.generate(items.length, (index) {
        final item = items[index];
        return GestureDetector(
          onTap: () {
            final route = item.routes;
            final titleKey = item.titleKey;
            final title = S.of(context)?.getTranslation(titleKey) ?? titleKey;

            if (route != null && route.trim().isNotEmpty) {
              debugPrint("Navigating to: $route");
              Navigator.pushNamed(context, route, arguments: {'title': title, 'user': user});
            }
          },
          child: _buildSettingItemContainer(
            isDarkMode: isDarkMode,
            item: item,
            customSwitch:
                (item.isSwitch ?? false)
                    ? CustomSwitch(
                      value: item.isSwitch!,
                      onChanged: (value) {
                        setState(() {
                          item.isSwitch = value;
                        });
                      },
                    )
                    : null,
          ),
        );
      }),
    );
  }

  Widget _buildSettingItemContainer({required bool isDarkMode, required SettingUserEntity item, Widget? customSwitch}) {
    return Container(
      padding: EdgeInsets.all(20.sp),
      color: Theme.of(context).cardColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              spacing: 18.sp,
              children: [
                Image.asset(
                  isDarkMode ? (item.imgNight ?? item.img!) : (item.img ?? item.imgNight!),
                  width: 24.w,
                  height: 24.h,
                ),
                Expanded(
                  child: Text(
                    S.of(context)?.getTranslation(item.titleKey) ?? item.titleKey,
                    style: GoogleFonts.inter(fontSize: 16.sp, fontWeight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          customSwitch ?? Icon(Icons.arrow_forward_ios_outlined, color: AppTheme.lightPrimaryColor),
        ],
      ),
    );
  }

  Widget _buildLogoutButton(S localizations) {
    return GestureDetector(
      onTap: () {
        try {
          final authBloc = context.read<AuthBloc>();
          debugPrint("🔴 AuthBloc found: ${authBloc.runtimeType}");
          debugPrint("🔴 Current AuthBloc state: ${authBloc.state}");

          // Gọi event logout
          authBloc.add(LogoutAccountRequested());
          debugPrint("🔴 LogoutAccountRequested event added");
        } catch (e) {
          debugPrint("🔴 Error accessing AuthBloc: $e");
        }
      },
      child: Container(
        padding: EdgeInsets.all(20.sp),
        width: double.infinity,
        alignment: Alignment.center,
        color: Theme.of(context).cardColor,
        child: Text(
          localizations.logout ?? 'Đăng xuất',
          style: GoogleFonts.inter(fontSize: 16.sp, fontWeight: FontWeight.w600, color: AppTheme.lightErrorColor),
        ),
      ),
    );
  }
}
