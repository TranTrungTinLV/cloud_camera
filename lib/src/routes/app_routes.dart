import 'package:camera_app/index.dart';
import 'package:camera_app/src/config/injection_container.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/views/add_device_4g/index.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/views/device_connection_view.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/views/device_setup_view.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/views/enterCode/enter_code_screen.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/views/qr_code_network_add_device.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/views/radar_device/ble_device_scr.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/views/scan_qr/scan_qr_scr.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/views/setup_complete_view.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/views/wifi_connection_view.dart';
import 'package:camera_app/src/features/alert_message/presentation/views/setting_message_notification.dart';
import 'package:camera_app/src/features/auth/presentation/views/forgot_password.dart';
import 'package:camera_app/src/features/auth/presentation/views/login_screen.dart';
import 'package:camera_app/src/features/auth/presentation/views/mainAuth/welcome_auth_scr.dart';
import 'package:camera_app/src/features/auth/presentation/views/register_final_screen.dart';
import 'package:camera_app/src/features/auth/presentation/views/register_screen.dart';
import 'package:camera_app/src/features/auth/presentation/views/verify_otp_screen.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/alarm_sound_selection_screen.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/audio_visua_alarm_view.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/camera_4g/powerManagement.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/common/call_adjust_scr.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/common/configure_warning_screen.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/common/device_sharing_screen.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/common/device_time_screen.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/common/human_detection_screen.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/common/info_device_screen.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/common/mode_view_night_screen.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/common/modify_device_password_screen.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/common/setting_ftp_scr.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/common/settings_device_screen.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/detections/cry_detection_scr.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/detections/device_set_detection_time_scr.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/detections/human_dection_scr.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/detections/sub_screen_detections/detection_sensivity.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/detections/sub_screen_detections/human_filter_tracking_screen.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/detections/sub_screen_detections/motion_detected_screen.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/device/camera_detection_zone_scr.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/device/camera_wifi_configure.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/device/storage_sd_screen.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/firmware/firmware_upgrade_scr.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/object_zoning/auto_patrol_screen.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/object_zoning/object_zoning_screen.dart';
import 'package:camera_app/src/features/camera_settings/presentation/widgets/more_sharing/copy_link_scr.dart';
import 'package:camera_app/src/features/camera_settings/presentation/widgets/more_sharing/qr_code_device.dart';
import 'package:camera_app/src/features/customize/presentation/views/customize.dart';
import 'package:camera_app/src/features/home/presentation/views/home_screen.dart';
import 'package:camera_app/src/features/home_management/presentation/view/home_management_screen.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/bloc/multi_camera/multi_camera_bloc.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/views/multiple_tracking_camera_scr.dart';
import 'package:camera_app/src/features/onboarding/presentation/views/onboarding_view_screen.dart';
import 'package:camera_app/src/features/playback/presentation/views/playback_screen.dart';
import 'package:camera_app/src/features/splash/presentation/views/splash_screen.dart';
import 'package:camera_app/src/features/tabbottom/presentation/views/bottomNavigator.dart';
import 'package:camera_app/src/features/tuya_camera/domain/entities/tuya_camera_entity.dart';
import 'package:camera_app/src/features/user_profile/presentation/views/edit_user_screen.dart';
import 'package:camera_app/src/features/user_profile/presentation/views/info_user_screen.dart';
import 'package:camera_app/src/features/user_profile/presentation/views/language_setting_screen.dart';
import 'package:camera_app/src/features/user_profile/presentation/views/subScreen/oder_screen.dart';
import 'package:camera_app/src/features/user_profile/presentation/views/subScreen/setting_user_screen.dart';
import 'package:camera_app/src/features/user_profile/presentation/views/web_view/introduction_screen.dart';
import 'package:camera_app/src/features/user_profile/presentation/views/web_view/privacy_policy_screen.dart';
import 'package:camera_app/src/features/user_profile/presentation/views/web_view/support_webview_screen.dart';
import 'package:camera_app/src/features/user_profile/presentation/views/web_view/user_guide_screen.dart';
import 'package:camera_app/src/features/users/presentation/views/configure/configureuser_scr.dart';
import 'package:camera_app/src/features/users/presentation/views/configure/darkmode/dark_mode_scr.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/ptz_preset/ptz_preset_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/views/live_view_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String objectZoning = '/object_zoning';
  static const String verifyOTP = '/verify-otp';
  static const String otpVerification = '/otp-verification';
  static const String bottomNavigation = '/bottomNavigation';
  static const String registerFinal = '/register-final';
  static const String homeScreen = '/home-screen';
  static const String myOder = '/my_order';
  static const String configurationUser = '/configuration';
  static const String editUser = '/edit-user';
  static const String forgotPassword = '/forgot-password';
  static const String dectionSensivity = '/detection_sensivity';
  static const String settingUser = '/setting-user';
  static const String videoView = '/view-video';
  static const String playbackView = '/playback-view';
  static const String powerManagement = '/power-management';
  static const String infoDevice = '/info-device';
  static const String settingDevice = '/settings-device';
  static const String settingAlarm = '/setting-alarm';
  static const String settingTimeZone = '/setting-time-zone';
  static const String settingPhone = '/setting-phone';
  static const String configureWarning = '/configure-warning';
  static const String infoUser = '/info-user';
  static const String settingDetectionTime = '/detection-time';
  static const String settingDetectionArea = '/detection-area';
  static const String acousticAlarm = '/acoustic-alarm';
  static const String motionDetection = '/motion-detection';
  static const String modeViewNight = '/mode-view-night';
  static const String modifiDevicePassword = '/modify-device-password';
  static const String storageSD = '/storage-SD';
  static const String darkMode = '/dark-mode';
  static const String configureNetWork = '/config-network';
  static const String languageSetting = '/language-settings';
  static const String sharingPermission = '/sharing-permission';
  static const String addPerson = '/add-person';
  static const String settingmessagenotification = '/setting-message-notification';
  static const String customizePhone = '/customize_home_screen';
  static const String warningDetails = '/warning-detail-screen';
  static const String qrCodeDevice = '/qr_code_device';
  static const String welcomecomeAuth = '/welcome-auth';
  static const String shareLink = '/share_link';
  static const String humanDetection = '/human-detection';
  static const String sleepDateTime = '/sleep-date-time';
  static const String settingFTP = '/setting-FTP';
  static const String firmwareUpgrade = '/firmware-upgrade';
  static const String encryptedImage = '/encryptedImage';
  static const String shareAccess = '/share-access';
  static const String scanQR = '/scan-qr';
  static const String enterCode = '/enter-code';
  static const String alarmSoundSelection = '/alarm-sound-selection';
  static const String cryDetection = '/cry-detection';
  static const String mutipleTracking = '/mutiple-tracking';
  static const String deviceSetupSuccess = '/device-setup-success';
  //camera settings
  static const String autoPatrol = '/auto-patrol';
  // ! Motion
  static const String motionDetected = '/motion_detected';
  static const String humanFilterTracking = '/human_filter_tracking';
  static const String vehicleDetection = '/vehicle_detection';
  //add Device
  static const String deviceConnection = '/device-connection';
  static const String deviceSetup = '/device-setup';
  static const String wifiSetup = "/wifi-setup";
  static const String setupComplete = "/setup-complete";
  static const String addDeviceToList = '/add-device-to-list';
  static const String deviceAdditionFlowDemo = '/device-addition-flow-demo';
  static const String qrCodeNetWorkAddDevice = '/qr-code-network-add-device';
  static const String resultScanQRCode = '/result-screen';
  static const String findBluetoothDevice = '/bluetooth-device';
  static const String receiveDeviceSharing = '/receive-device-sharing';
  //add device 4g
  static const String addDevice4g = '/add-device-4g';
  static const String qr4GScan = '/qr-4g-scan';

  //HomeManager
  static const String homeManagement = '/home-management';

  //Support
  static const String support = '/support';
  static const String userGuide = '/user-guide';
  static const String privacyPolicy = '/privacy-policy';
  static const String introduction = '/introduction';
  static Map<String, WidgetBuilder> getRoutes() {
    return {
      verifyOTP: (context) {
        final args = ModalRoute.of(context)!.settings.arguments as Map;
        final email = args['email'] as String;
        final password = args['password'];
        final countryCode = args['countryCode'];
        final type = args['type'] as String? ?? 'register'; // Default to 'register' if not provided
        return OTPScreen(email: email, password: password, countryCode: countryCode, type: type);
      },
      registerFinal: (context) => const RegisterFinalScreen(),
      // sleepDateTime: (context) => const SleepDateTimeScreen(),
      videoView: (context) {
        final args = ModalRoute.of(context)!.settings.arguments as Map;
        final device = args['device'] as TuyaCameraEntity;
        final did = device.devId;

        return BlocProvider<PTZPresetBloc>(
          create: (_) => sl<PTZPresetBloc>(param1: did, param2: 0)..add(LoadPresetListEvent()), // nếu có
          child: ViewVideoScreen(),
          // child: LiveViewScreen(),
        );
      },

      splash: (context) => const Splash(),
      login: (context) => const LoginScreen(),
      welcomecomeAuth: (context) => const WelcomeAuthScr(),
      settingDevice: (context) => const SettingDeviceScreen(),
      // resultScanQRCode: (context) => ResultScranQrScr(),
      infoDevice: (context) {
        final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
        final device = args['device'] as TuyaCameraEntity?;
        final deviceId = device?.devId ?? '';
        return InfoDeviceScreen(deviceId: deviceId);
      },
      playbackView: (context) => PlaybackScreen(),
      objectZoning: (context) => ObjectZoningScreen(),
      cryDetection: (context) => CryDetectionScreen(),
      mutipleTracking:
          (context) => BlocProvider(create: (_) => sl<MultiCameraBloc>(), child: const MultipleTrackingCameraScreen()),
      qrCodeDevice: (context) => QRCodeDeviceScreen(),
      shareLink: (context) => ShareLinkDeviceScreen(),
      settingAlarm: (context) => ConfigureWarningScreen(),
      settingPhone: (context) => SettingPhoneScreen(),
      configureWarning: (context) => ConfigureWarningScreen(),
      myOder: (context) => OrderScreen(),
      settingTimeZone: (context) => DeviceTimeScreen(),

      settingDetectionTime: (context) => SettingDetectionTimeScreen(),
      settingDetectionArea: (context) => SettingDetectionZoneScreen(),
      customizePhone: (context) => CustomizePhoneScreen(),
      acousticAlarm: (context) => AcousticAlarmScreen(),
      // warningDetails: (context) => WarningDetailsScreen(),
      configurationUser: (context) => ConfigureUserScreen(),
      motionDetection: (context) {
        final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
        final device = args['device'];
        final did = device.devId;
        return HumanTrackingScreen();
      },
      scanQR: (context) => QRCodeScannerScreen(),
      enterCode: (context) => EnterCodeScreen(),
      firmwareUpgrade: (contex) => FirmwareUpgradeScreen(),
      encryptedImage: (contex) => EncryptedImageScreen(),

      infoUser: (context) => InfoUserScreen(),
      editUser: (context) => EditUserScreen(),
      darkMode: (context) => DarkModeScreen(),
      modeViewNight: (context) => ModeViewNightScreen(),
      languageSetting: (context) => LanguageSetingScreen(),
      storageSD: (context) => StorageSDScreen(),
      autoPatrol: (context) => AutoPatrolScreen(),
      modifiDevicePassword: (context) => ModifyDevicePasswordScreen(),
      configureNetWork: (context) => WiFiSignalStrengthScreen(),
      sharingPermission: (context) => SharingPermissionScreen(),
      humanDetection: (context) => HumanDetectionScreen(),
      settingFTP: (context) => SettingFTPScreen(),
      qrCodeNetWorkAddDevice: (context) => QrCodeNetworkAddDevice(),
      settingUser: (context) => SettingUserScreen(),
      bottomNavigation: (context) => BottomTabNavigationScreen(),
      home: (context) => HomeScreen(), // Placeholder for home screen
      onboarding: (context) => OnBoardingScreen(), // Placeholder for onboarding screen
      forgotPassword: (context) => const ForgotPasswordScreen(), // Placeholder for forgot password
      register: (context) => const RegisterScreen(), // Placeholder for register screen
      alarmSoundSelection: (context) {
        final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
        final device = args['device'] as TuyaCameraEntity?;
        final deviceId = device?.devId ?? '';

        return AlarmSoundSelectionScreen(
          deviceId: deviceId,
          // isAudioEnabled: args['isAudioEnabled'],
          // isFlashingEnabled: args['isFlashingEnabled'],
          // currentSoundType: args['currentSoundType'],
        );
      },
      //add device
      deviceConnection: (context) => DeviceConnectionScreen(),
      deviceSetup: (context) => DeviceSetupScreen(),
      wifiSetup: (context) => WiFiConnectionScreen(),
      setupComplete: (context) {
        return SetupCompleteScreen();
      },
      // addDeviceToList: (context) => AddDeviceTolistScreen(),
      findBluetoothDevice: (context) => BlEDeviceScreen(),
      //add device 4g
      addDevice4g: (context) => SimCardInstallationView(),
      powerManagement: (context) => CameraPowerManagementScreen(),
      dectionSensivity: (context) => DetectionSensivity(),

      //Home Manager
      homeManagement: (context) => HomeListScreen(),

      // Motion Tracing
      motionDetected: (context) => MotionDetectedScreen(),
      humanFilterTracking: (context) => HumanFilterTrackingScreen(),

      // Message Notification Setting
      settingmessagenotification: (context) => const SettingMessageNotification(),

      // Support
      support: (context) {
        final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        final title = args?['title'] as String?;
        return SupportWebViewScreen(title: title);
      },
      userGuide: (context) {
        final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        final title = args?['title'] as String?;
        return UserGuideScreen(title: title);
      },
      privacyPolicy: (context) {
        final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        final title = args?['title'] as String?;
        return PrivacyPolicyScreen(title: title);
      },
      introduction: (context) {
        final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        final title = args?['title'] as String?;
        return IntroductionScreen(title: title);
      },
    };
  }
}
