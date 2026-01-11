import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/main.dart';
import 'package:camera_app/src/config/injection_container.dart';
import 'package:camera_app/src/core/blocs/app_initialization_bloc.dart';
import 'package:camera_app/src/core/blocs/languages/language_bloc.dart';
import 'package:camera_app/src/core/blocs/theme_bloc.dart';
import 'package:camera_app/src/core/constants/key.storage.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/shared_preferences.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/bloc/device_config/device_addition_flow_bloc.dart';
import 'package:camera_app/src/features/alert_message/presentation/bloc/alert_bloc.dart';
import 'package:camera_app/src/features/audio_visual_alarm/presentation/bloc/audio_visual_alarm_bloc.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:camera_app/src/features/cam_private_mode/presentation/bloc/privacy_zone/privacy_zone_bloc.dart';
import 'package:camera_app/src/features/cam_private_mode/presentation/bloc/sleep_schedule_bloc.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/camera_bloc.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/detection_time/detection_time_bloc.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/device_binding_process/device_binding_process_bloc.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/device_password/device_password_bloc.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/frame_rate/frame_rate_bloc.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/human_detection/human_detection_bloc.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/motion_tracking/motion_tracking_bloc.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/sharing_device/invite_member_bloc.dart';
import 'package:camera_app/src/features/customize/presentation/cubit/customize_cubit.dart';
import 'package:camera_app/src/features/home/presentation/bloc/home_bloc.dart';
import 'package:camera_app/src/features/home_management/presentation/bloc/room_bloc.dart';
import 'package:camera_app/src/features/notifications/notifications.dart';
import 'package:camera_app/src/features/playback/presentation/bloc/calendar_bloc/calendar_bloc.dart';
import 'package:camera_app/src/features/playback/presentation/bloc/playback_bloc.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/features/user_profile/presentation/bloc/user_profile_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/ptz_controls/ptz_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_bloc.dart';
import 'package:camera_app/src/routes/app_routes.dart';
import 'package:camera_app/src/widgets/outsides/touch_out_side.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_in_app_pip/flutter_in_app_pip.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'features/doorbell_calls/doorbell_calls.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) {
            final themeBloc = ThemeBloc();
            getItem(KeyStorage.darkmode).then((value) {
              ThemeMode mode;
              switch (value) {
                case 'dark':
                  mode = ThemeMode.dark;
                  break;
                case 'light':
                  mode = ThemeMode.light;
                  break;
                case 'system':
                default:
                  mode = ThemeMode.system;
                  break;
              }
              themeBloc.add(SetThemeModeEvent(mode));
            });
            return themeBloc;
          },
        ),
        BlocProvider(create: (_) => LanguageBloc()),
        BlocProvider(create: (_) => CustomizeHomeLayOutCubit()),
        BlocProvider(create: (_) => sl<AuthBloc>()),
        BlocProvider(create: (_) => sl<AppInitializationBloc>()),
        BlocProvider(create: (_) => sl<HomeBloc>()),
        BlocProvider(create: (_) => sl<DeviceInfoBloc>()),
        BlocProvider(create: (_) => sl<PlaybackBloc>()),
        BlocProvider(create: (_) => sl<CalendarBloc>()),
        BlocProvider(create: (_) => sl<HumanDetectionBloc>()),
        BlocProvider(create: (_) => sl<VideoControlsBloc>()),
        BlocProvider(create: (_) => sl<PtzControlsBloc>()),
        BlocProvider(create: (_) => sl<DetectionTimeBloc>()),
        BlocProvider(create: (_) => sl<AudioVisualAlarmBloc>()),
        BlocProvider(create: (_) => sl<DevicePasswordBloc>()),
        BlocProvider(create: (_) => sl<SleepBloc>()),
        BlocProvider(create: (_) => sl<FrameRateBloc>()),
        BlocProvider(create: (_) => sl<MotionTrackingBloc>()),
        BlocProvider(create: (_) => sl<DeviceBindingBloc>()),
        BlocProvider(create: (_) => sl<PrivacyZoneBloc>()),
        BlocProvider(create: (_) => sl<UserProfileBloc>()),
        BlocProvider(create: (_) => sl<DeviceAdditionFlowBloc>()),
        BlocProvider(create: (_) => sl<TuyaCameraBloc>()),
        BlocProvider(create: (_) => sl<AlertBloc>()),
        BlocProvider(create: (_) => sl<RoomBloc>()),
        BlocProvider(create: (_) => sl<InviteMemberBloc>()),
        BlocProvider(create: (_) => sl<NotificationsBloc>()),

        // BlocProvider(create: (_) => sl<PTZPresetBloc>()),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          return BlocBuilder<LanguageBloc, LanguageState>(
            builder: (context, langState) {
              final locale = (langState is LanguageChanged) ? langState.locale : const Locale('vi');
              return ScreenUtilInit(
                designSize: const Size(430, 940),
                minTextAdapt: true,
                splitScreenMode: true,
                child: Builder(
                  builder: (context) {
                    final mediaQueryData = MediaQuery.of(context);
                    final userScale = mediaQueryData.textScaleFactor;
                    final effectiveScale = userScale > 1.0 ? 1.3 : 1.0;
                    return MediaQuery(
                      data: mediaQueryData.copyWith(
                        textScaleFactor: effectiveScale,
                        boldText: false,
                        // textScaler: const TextScaler.linear(1.0),
                      ),
                      child: TouchOutSide(
                        child: DoorbellProvider(
                        child: PiPMaterialApp(
                          pipParams: PiPParams(
                            pipWindowHeight: 160.h,
                            pipWindowWidth: 285.w,
                            bottomSpace: 12.h,
                            leftSpace: 12.w,
                            rightSpace: 12.w,
                            topSpace: 12.h,
                            maxSize: Size(320.w, 180.h),
                            minSize: Size(160.w, 90.h),
                            movable: true,
                            resizable: false,
                            initialCorner: PIPViewCorner.bottomRight,
                          ),
                          navigatorKey: navigatorKey,
                          navigatorObservers: [routeObserver],
                          theme: AppTheme.lightTheme,
                          darkTheme: AppTheme.darkTheme,
                          themeMode: themeState.mode,
                          initialRoute: AppRoutes.splash,
                          routes: AppRoutes.getRoutes(),
                          supportedLocales: const [
                            Locale('en', ''), // English
                            Locale('vi', ''), // Vietnamese
                            Locale('zh', ''), // fallback zh
                            Locale('zh', 'CN'), // Chinese (China)
                          ],
                          localizationsDelegates: const [
                            S.delegate,
                            GlobalMaterialLocalizations.delegate,
                            GlobalWidgetsLocalizations.delegate,
                            GlobalCupertinoLocalizations.delegate,
                          ],
                          locale: locale,
                        ),
                      ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
