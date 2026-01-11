import 'package:camera_app/src/features/audio_visual_alarm/data/datasources/audio_visual_alarm_data_source.dart'
    as shared_alarm;
import 'package:camera_app/src/features/audio_visual_alarm/data/repositories/audio_visual_alarm_repository_impl.dart'
    as shared_alarm;
import 'package:camera_app/src/features/audio_visual_alarm/domain/repositories/audio_visual_alarm_repository.dart'
    as shared_alarm;
import 'package:camera_app/src/features/audio_visual_alarm/domain/usecases/get_audio_visual_alarm_settings_usecase.dart'
    as shared_alarm;
import 'package:camera_app/src/features/audio_visual_alarm/domain/usecases/update_audio_visual_alarm_settings_usecase.dart'
    as shared_alarm;
import 'package:camera_app/src/features/audio_visual_alarm/presentation/bloc/audio_visual_alarm_bloc.dart'
    as shared_alarm;
import 'package:camera_app/src/features/cam_private_mode/data/datasource/sleep_schedule_data_source.dart';
import 'package:camera_app/src/features/cam_private_mode/data/repositories/sleep_schedule_repository_impl.dart';
import 'package:camera_app/src/features/cam_private_mode/domain/repositories/sleep_schedule_repository.dart';
import 'package:camera_app/src/features/cam_private_mode/domain/usecases/sleep_now.dart';
import 'package:camera_app/src/features/cam_private_mode/domain/usecases/spleep_schedule.dart';
import 'package:camera_app/src/features/cam_private_mode/presentation/bloc/privacy_zone/privacy_zone_bloc.dart';
import 'package:camera_app/src/features/cam_private_mode/presentation/bloc/sleep_schedule_bloc.dart';
import 'package:camera_app/src/shared/device_management/domain/repositories/device_repository.dart' as shared;
import 'package:camera_app/src/shared/device_management/domain/use_cases/use_cases.dart' as shared_usecases;
import 'package:camera_app/src/shared/device_management/presentation/bloc/device_management_bloc.dart';
import 'package:get_it/get_it.dart';

/// Dependency Injection cho Shared Components
class SharedDI {
  static final GetIt _getIt = GetIt.instance;

  /// Khởi tạo tất cả dependencies cho Shared components
  static void init() {
    // Data Sources
    _getIt.registerLazySingleton<shared_alarm.AudioVisualAlarmDataSource>(
      () => shared_alarm.AudioVisualAlarmDataSourceImpl(),
    );
    _getIt.registerLazySingleton<SleepRemoteDataSource>(() => SleepRemoteDataSourceImpl());

    // Repositories
    _getIt.registerLazySingleton<shared_alarm.AudioVisualAlarmRepository>(
      () => shared_alarm.AudioVisualAlarmRepositoryImpl(_getIt()),
    );
    _getIt.registerLazySingleton<SleepRepository>(() => SleepRepositoryImpl(_getIt()));

    // Use Cases
    _getIt.registerLazySingleton(() => shared_alarm.GetAudioVisualAlarmSettingsUseCase(_getIt()));
    _getIt.registerLazySingleton(() => shared_alarm.UpdateAudioVisualAlarmSettingsUseCase(_getIt()));
    _getIt.registerLazySingleton(() => ApplySleepScheduleUseCase(_getIt()));

    // Shared Device Management Use Cases
    _getIt.registerLazySingleton(() => shared_usecases.AuthenticateDeviceV1UseCase(_getIt<shared.DeviceRepository>()));
    _getIt.registerLazySingleton(() => shared_usecases.AuthenticateDeviceV2UseCase(_getIt<shared.DeviceRepository>()));
    _getIt.registerLazySingleton(() => shared_usecases.AuthenticateDeviceUseCase(_getIt<shared.DeviceRepository>()));
    _getIt.registerLazySingleton(
      () => shared_usecases.EstablishP2PConnectionUseCase(_getIt<shared.DeviceRepository>()),
    );
    _getIt.registerLazySingleton(() => shared_usecases.SendDeviceInfoUseCase(_getIt<shared.DeviceRepository>()));
    _getIt.registerLazySingleton(() => shared_usecases.GetContactsStateUseCase(_getIt<shared.DeviceRepository>()));
    _getIt.registerLazySingleton(() => shared_usecases.CheckDeviceOwnershipUseCase(_getIt<shared.DeviceRepository>()));
    _getIt.registerLazySingleton(() => shared_usecases.AddDeviceToAccountUseCase(_getIt<shared.DeviceRepository>()));

    // Privacy Zone Use Cases
    _getIt.registerLazySingleton(() => CheckPrivacySupport());
    _getIt.registerLazySingleton(() => TogglePrivacyZone(_getIt(), _getIt()));

    // Blocs
    _getIt.registerLazySingleton(
      () => shared_alarm.AudioVisualAlarmBloc(
        getAudioVisualAlarmSettingsUseCase: _getIt<shared_alarm.GetAudioVisualAlarmSettingsUseCase>(),
        updateAudioVisualAlarmSettingsUseCase: _getIt<shared_alarm.UpdateAudioVisualAlarmSettingsUseCase>(),
      ),
    );
    _getIt.registerFactory(() => SleepBloc(_getIt(), _getIt()));
    _getIt.registerFactory(() => PrivacyZoneBloc(checkPrivacySupport: _getIt(), togglePrivacyZone: _getIt()));
    _getIt.registerFactory(
      () => DeviceManagementBloc(
        authenticateDeviceUseCase: _getIt<shared_usecases.AuthenticateDeviceUseCase>(),
        establishP2PConnectionUseCase: _getIt<shared_usecases.EstablishP2PConnectionUseCase>(),
        addDeviceToAccountUseCase: _getIt<shared_usecases.AddDeviceToAccountUseCase>(),
        checkDeviceOwnershipUseCase: _getIt<shared_usecases.CheckDeviceOwnershipUseCase>(),
        sendDeviceInfoUseCase: _getIt<shared_usecases.SendDeviceInfoUseCase>(),
        getContactsStateUseCase: _getIt<shared_usecases.GetContactsStateUseCase>(),
      ),
    );
  }

  /// Lấy AudioVisualAlarmBloc
  static shared_alarm.AudioVisualAlarmBloc get audioVisualAlarmBloc => _getIt<shared_alarm.AudioVisualAlarmBloc>();

  /// Lấy SleepBloc
  static SleepBloc get sleepBloc => _getIt<SleepBloc>();

  /// Lấy PrivacyZoneBloc
  static PrivacyZoneBloc get privacyZoneBloc => _getIt<PrivacyZoneBloc>();

  /// Lấy DeviceManagementBloc
  static DeviceManagementBloc get deviceManagementBloc => _getIt<DeviceManagementBloc>();

  /// Lấy SleepRepository
  static SleepRepository get sleepRepository => _getIt<SleepRepository>();

  /// Xóa tất cả dependencies
  static void dispose() {
    // Unregister data sources
    _getIt.unregister<shared_alarm.AudioVisualAlarmDataSource>();
    _getIt.unregister<SleepRemoteDataSource>();

    // Unregister repositories
    _getIt.unregister<shared_alarm.AudioVisualAlarmRepository>();
    _getIt.unregister<SleepRepository>();

    // Unregister use cases
    _getIt.unregister<shared_alarm.GetAudioVisualAlarmSettingsUseCase>();
    _getIt.unregister<shared_alarm.UpdateAudioVisualAlarmSettingsUseCase>();
    _getIt.unregister<ApplySleepScheduleUseCase>();
    _getIt.unregister<shared_usecases.AuthenticateDeviceV1UseCase>();
    _getIt.unregister<shared_usecases.AuthenticateDeviceV2UseCase>();
    _getIt.unregister<shared_usecases.AuthenticateDeviceUseCase>();
    _getIt.unregister<shared_usecases.EstablishP2PConnectionUseCase>();
    _getIt.unregister<shared_usecases.SendDeviceInfoUseCase>();
    _getIt.unregister<shared_usecases.GetContactsStateUseCase>();
    _getIt.unregister<shared_usecases.CheckDeviceOwnershipUseCase>();
    _getIt.unregister<shared_usecases.AddDeviceToAccountUseCase>();
    _getIt.unregister<CheckPrivacySupport>();
    _getIt.unregister<TogglePrivacyZone>();

    // Unregister blocs
    _getIt.unregister<shared_alarm.AudioVisualAlarmBloc>();
    _getIt.unregister<SleepBloc>();
    _getIt.unregister<PrivacyZoneBloc>();
    _getIt.unregister<DeviceManagementBloc>();
  }
}
