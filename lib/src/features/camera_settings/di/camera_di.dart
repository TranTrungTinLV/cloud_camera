import 'package:camera_app/src/features/camera_settings/data/datasources/audio_visual_alarm_data_source.dart';
import 'package:camera_app/src/features/camera_settings/data/datasources/detection_time_data_source.dart';
import 'package:camera_app/src/features/camera_settings/data/datasources/device_password_remote_data_source.dart';
import 'package:camera_app/src/features/camera_settings/data/datasources/frame_rate_data_source.dart';
import 'package:camera_app/src/features/camera_settings/data/datasources/human_detection_data_source.dart';
import 'package:camera_app/src/features/camera_settings/data/datasources/night_view_data_source.dart';
import 'package:camera_app/src/features/camera_settings/data/datasources/tracking_data_source.dart';
import 'package:camera_app/src/features/camera_settings/data/repositories/audio_visual_alarm_repository_impl.dart';
import 'package:camera_app/src/features/camera_settings/data/repositories/detection_time_repository_impl.dart';
import 'package:camera_app/src/features/camera_settings/data/repositories/device_binding_impl.dart';
import 'package:camera_app/src/features/camera_settings/data/repositories/device_password_repository_impl.dart';
import 'package:camera_app/src/features/camera_settings/data/repositories/frame_rate_repository_ipml.dart';
import 'package:camera_app/src/features/camera_settings/data/repositories/human_detection_repository_impl.dart';
import 'package:camera_app/src/features/camera_settings/data/repositories/motion_tracking_repository_ipml.dart';
import 'package:camera_app/src/features/camera_settings/data/repositories/night_view_repository_impl.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/audio_visual_alarm_repository.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/detection_time_repository.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/device_binding_repositories.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/device_password_repository.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/frame_rate_repository.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/human_detection_repository.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/motion_tracking_repository.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/night_view_repository.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/anti_flicker/get_anti_flicker_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/anti_flicker/set_anti_flicker_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/change_device_password/change_device_password.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/checkhumantrackingsupport/check_human_tracking_support.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/detection_time/get_detection_time_settings_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/detection_time/update_detection_time_settings_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_binding_process/add_device_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_binding_process/bind_device_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_binding_process/get_S_code_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_binding_process/share_device_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_binding_process/unbinding_device_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_binding_process/update_user_permission_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_binding_process/upload_S_code_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_binding_process/verify_v2_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/frame_config/set_frame_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/get_night_view_config/get_night_view_config.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/human_detection/get_human_detection_settings_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/human_detection/update_human_detection_settings_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/update_night_view_config/update_night_view_config.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/detection_time/detection_time_bloc.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/device_binding_process/device_binding_process_bloc.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/device_password/device_password_bloc.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/frame_rate/frame_rate_bloc.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/human_detection/human_detection_bloc.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/motion_tracking/motion_tracking_bloc.dart';
import 'package:get_it/get_it.dart';

/// Dependency Injection cho Camera Feature
class CameraDI {
  static final GetIt _getIt = GetIt.instance;

  /// Khởi tạo tất cả dependencies cho Camera feature
  static void init() {
    // Data Sources
    _getIt.registerLazySingleton<HumanDetectionDataSource>(() => HumanDetectionDataSourceImpl());
    _getIt.registerLazySingleton<AudioVisualAlarmDataSource>(() => AudioVisualAlarmDataSourceImpl());
    _getIt.registerLazySingleton<DetectionTimeDataSource>(() => DetectionTimeDataSourceImpl());
    _getIt.registerLazySingleton<NightViewDataSource>(() => NightViewDataSourceImpl());
    _getIt.registerLazySingleton<DevicePasswordRemoteDataSource>(() => DevicePasswordRemoteDataSourceImpl());
    _getIt.registerLazySingleton<MotionTrackingDataSource>(() => MotionTrackingDataSourceImpl());
    _getIt.registerLazySingleton(() => FrameRateRemoteDataSource());

    // Repositories
    _getIt.registerLazySingleton<HumanDetectionRepository>(() => HumanDetectionRepositoryImpl(_getIt()));
    _getIt.registerLazySingleton<AudioVisualAlarmRepository>(() => AudioVisualAlarmRepositoryImpl(_getIt()));
    _getIt.registerLazySingleton<DetectionTimeRepository>(() => DetectionTimeRepositoryImpl(_getIt()));
    _getIt.registerLazySingleton<NightViewRepository>(() => NightViewRepositoryImpl(_getIt()));
    _getIt.registerLazySingleton<DevicePasswordRepository>(() => DevicePasswordRepositoryImpl(_getIt()));
    _getIt.registerLazySingleton<MotionTrackingRepository>(() => MotionTrackingRepositoryImpl(_getIt()));
    _getIt.registerLazySingleton<DeviceBindingRepository>(() => DeviceBindingRepositoryImpl());
    _getIt.registerLazySingleton<FrameRateRepository>(() => FrameRateRepositoryImpl(_getIt()));

    // Use Cases
    _getIt.registerLazySingleton(() => GetHumanDetectionSettingsUseCase(_getIt()));
    _getIt.registerLazySingleton(() => UpdateHumanDetectionSettingsUseCase(_getIt()));
    _getIt.registerLazySingleton(() => GetDetectionTimeSettingsUseCase(_getIt()));
    _getIt.registerLazySingleton(() => UpdateDetectionTimeSettingsUseCase(_getIt()));
    _getIt.registerLazySingleton(() => GetNightViewConfig(_getIt()));
    _getIt.registerLazySingleton(() => UpdateNightViewConfig(_getIt()));
    _getIt.registerLazySingleton(() => ChangeDevicePassword(_getIt()));
    _getIt.registerLazySingleton(() => GetAntiFlickerUseCase(_getIt()));
    _getIt.registerLazySingleton(() => SetAntiFlickerUseCase(_getIt()));
    _getIt.registerLazySingleton(() => CheckHumanTrackingSupport(_getIt()));
    _getIt.registerLazySingleton(() => SetFrameRateUseCase(_getIt()));

    // Device Binding Use Cases
    _getIt.registerLazySingleton<AddDeviceUseCase>(() => AddDeviceUseCase(_getIt()));
    _getIt.registerLazySingleton<BindDeviceUseCase>(() => BindDeviceUseCase(_getIt()));
    _getIt.registerLazySingleton<UnbindDeviceUseCase>(() => UnbindDeviceUseCase(_getIt()));
    _getIt.registerLazySingleton<GetSCodeUseCase>(() => GetSCodeUseCase(_getIt()));
    _getIt.registerLazySingleton<UploadSCodeUseCase>(() => UploadSCodeUseCase(_getIt()));
    _getIt.registerLazySingleton<VerifyV2UseCase>(() => VerifyV2UseCase(_getIt()));
    _getIt.registerLazySingleton(() => ShareDeviceUseCase(_getIt()));
    _getIt.registerLazySingleton(() => UpdateSharedUserPermissionsUseCase(_getIt()));

    // Motion Tracking Use Cases
    _getIt.registerLazySingleton(() => StartTracking(_getIt()));
    _getIt.registerLazySingleton(() => StopTracking(_getIt()));
    _getIt.registerLazySingleton(() => SetPresetPosition(_getIt()));
    _getIt.registerLazySingleton(() => GoToPreset(_getIt()));
    _getIt.registerLazySingleton(() => PtzMove(_getIt()));

    // Blocs
    _getIt.registerFactory(
      () =>
          HumanDetectionBloc(getHumanDetectionSettingsUseCase: _getIt(), updateHumanDetectionSettingsUseCase: _getIt()),
    );
    _getIt.registerFactory(() => DetectionTimeBloc(getSettingsUseCase: _getIt(), updateSettingsUseCase: _getIt()));
    _getIt.registerFactory(() => DevicePasswordBloc(_getIt()));
    _getIt.registerFactory(() => FrameRateBloc(_getIt(), _getIt()));
    _getIt.registerFactory(
      () => DeviceBindingBloc(
        addDevice: _getIt(),
        getSCode: _getIt(),
        unbind: _getIt(),
        bind: _getIt(),
        uploadSCode: _getIt(),
        verifyV2: _getIt(),
        shareDevice: _getIt(),
        updateUserPermissions: _getIt(),
      ),
    );
    _getIt.registerFactory(
      () => MotionTrackingBloc(
        checkSupport: _getIt(),
        ptzMove: _getIt(),
        startTracking: _getIt(),
        stopTracking: _getIt(),
        setPreset: _getIt(),
        goToPreset: _getIt(),
      ),
    );
  }

  /// Lấy HumanDetectionBloc
  static HumanDetectionBloc get humanDetectionBloc => _getIt<HumanDetectionBloc>();

  /// Lấy DetectionTimeBloc
  static DetectionTimeBloc get detectionTimeBloc => _getIt<DetectionTimeBloc>();

  /// Lấy NightViewBloc

  /// Lấy DevicePasswordBloc
  static DevicePasswordBloc get devicePasswordBloc => _getIt<DevicePasswordBloc>();

  /// Lấy FrameRateBloc
  static FrameRateBloc get frameRateBloc => _getIt<FrameRateBloc>();

  /// Lấy DeviceBindingBloc
  static DeviceBindingBloc get deviceBindingBloc => _getIt<DeviceBindingBloc>();

  /// Lấy MotionTrackingBloc
  static MotionTrackingBloc get motionTrackingBloc => _getIt<MotionTrackingBloc>();

  /// Xóa tất cả dependencies
  static void dispose() {
    // Unregister data sources
    _getIt.unregister<HumanDetectionDataSource>();
    _getIt.unregister<AudioVisualAlarmDataSource>();
    _getIt.unregister<DetectionTimeDataSource>();
    _getIt.unregister<NightViewDataSource>();
    _getIt.unregister<DevicePasswordRemoteDataSource>();
    _getIt.unregister<MotionTrackingDataSource>();
    _getIt.unregister<FrameRateRemoteDataSource>();

    // Unregister repositories
    _getIt.unregister<HumanDetectionRepository>();
    _getIt.unregister<AudioVisualAlarmRepository>();
    _getIt.unregister<DetectionTimeRepository>();
    _getIt.unregister<NightViewRepository>();
    _getIt.unregister<DevicePasswordRepository>();
    _getIt.unregister<MotionTrackingRepository>();
    _getIt.unregister<DeviceBindingRepository>();
    _getIt.unregister<FrameRateRepository>();

    // Unregister use cases
    _getIt.unregister<GetHumanDetectionSettingsUseCase>();
    _getIt.unregister<UpdateHumanDetectionSettingsUseCase>();
    _getIt.unregister<GetDetectionTimeSettingsUseCase>();
    _getIt.unregister<UpdateDetectionTimeSettingsUseCase>();
    _getIt.unregister<GetNightViewConfig>();
    _getIt.unregister<UpdateNightViewConfig>();
    _getIt.unregister<ChangeDevicePassword>();
    _getIt.unregister<GetAntiFlickerUseCase>();
    _getIt.unregister<SetAntiFlickerUseCase>();
    _getIt.unregister<CheckHumanTrackingSupport>();
    _getIt.unregister<SetFrameRateUseCase>();

    // Unregister device binding use cases
    _getIt.unregister<AddDeviceUseCase>();
    _getIt.unregister<BindDeviceUseCase>();
    _getIt.unregister<UnbindDeviceUseCase>();
    _getIt.unregister<GetSCodeUseCase>();
    _getIt.unregister<UploadSCodeUseCase>();
    _getIt.unregister<VerifyV2UseCase>();
    _getIt.unregister<ShareDeviceUseCase>();
    _getIt.unregister<UpdateSharedUserPermissionsUseCase>();

    // Unregister motion tracking use cases
    _getIt.unregister<StartTracking>();
    _getIt.unregister<StopTracking>();
    _getIt.unregister<SetPresetPosition>();
    _getIt.unregister<GoToPreset>();
    _getIt.unregister<PtzMove>();

    // Unregister blocs
    _getIt.unregister<HumanDetectionBloc>();
    _getIt.unregister<DetectionTimeBloc>();
    _getIt.unregister<DevicePasswordBloc>();
    _getIt.unregister<FrameRateBloc>();
    _getIt.unregister<DeviceBindingBloc>();
    _getIt.unregister<MotionTrackingBloc>();
  }
}
