// Dependency Injection Container - Refactored
import 'package:camera_app/src/features/add_device_camera/di/device_pairing_di.dart';
import 'package:camera_app/src/features/alert_message/di/alert_message_di.dart';
import 'package:camera_app/src/features/auth/di/auth_di.dart';
import 'package:camera_app/src/features/camera_settings/di/camera_di.dart';
import 'package:camera_app/src/features/cloud_playback/di/cloud_playback_di.dart';
import 'package:camera_app/src/features/home/di/home_di.dart';
import 'package:camera_app/src/features/home_management/di/di.dart';
import 'package:camera_app/src/features/mall/di/mall_di.dart';
import 'package:camera_app/src/features/multi_tracking/di/multi_tracking_di.dart';
import 'package:camera_app/src/features/notifications/di/notifications_di.dart';
import 'package:camera_app/src/features/playback/di/playback_di.dart';
import 'package:camera_app/src/features/tuya_camera/di/tuya_camera_di.dart';
import 'package:camera_app/src/features/user_profile/di/user_profile_di.dart';
import 'package:camera_app/src/features/videos/di/video_di.dart';
import 'package:camera_app/src/shared/di/shared_di.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

final sl = GetIt.instance;

/// Khởi tạo tất cả dependencies cho toàn bộ ứng dụng
/// Sử dụng kiến trúc modular với các DI module riêng biệt
Future<void> initDependencies() async {
  try {
    debugPrint("Initializing dependencies...");

    // Initialize feature modules
    AuthDI.init();
    HomeDI.init();
    CameraDI.init();
    MultiTrackingDI.init();
    VideoDI.init();
    PlaybackDI.init();
    CloudPlaybackDI.init();
    AlertMessageDI.init();
    UserProfileDI.init();
    NotificationsDI.init();
    DevicePairingDI.init();
    SharedDI.init();
    TuyaCameraDI.init();
    HomeManagementDI.init();
    MallDI.init();

    debugPrint("Dependencies initialization completed successfully");
  } catch (e) {
    debugPrint("Error initializing dependencies: $e");
    debugPrint("Stack trace: ${StackTrace.current}");
    rethrow;
  }
}

/// Giải phóng tất cả dependencies
void disposeDependencies() {
  AuthDI.dispose();
  HomeDI.dispose();
  CameraDI.dispose();
  VideoDI.dispose();
  MultiTrackingDI.dispose();
  PlaybackDI.dispose();
  CloudPlaybackDI.dispose();
  AlertMessageDI.dispose();
  UserProfileDI.dispose();
  NotificationsDI.dispose();
  DevicePairingDI.dispose();
  SharedDI.dispose();
  TuyaCameraDI.dispose();
  HomeManagementDI.dispose();
  MallDI.dispose();
}
