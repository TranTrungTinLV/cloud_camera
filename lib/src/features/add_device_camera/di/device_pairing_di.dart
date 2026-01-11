import 'package:camera_app/src/features/add_device_camera/data/datasources/device_pairing_remote_datasource.dart';
import 'package:camera_app/src/features/add_device_camera/data/datasources/wifi_config_remote_data_source.dart';
import 'package:camera_app/src/features/add_device_camera/data/repositories/device_pairing_repository_impl.dart';
import 'package:camera_app/src/features/add_device_camera/data/repositories/wifi_config_repository_impl.dart';
import 'package:camera_app/src/features/add_device_camera/domain/repositories/device_pairing_repository.dart';
import 'package:camera_app/src/features/add_device_camera/domain/repositories/wifi_config_repository.dart';
import 'package:camera_app/src/features/add_device_camera/domain/usecases/configure_wifi_usecase.dart';
import 'package:camera_app/src/features/add_device_camera/domain/usecases/create_home_management_usecase.dart';
import 'package:camera_app/src/features/add_device_camera/domain/usecases/device_addition_flow_use_case.dart';
import 'package:camera_app/src/features/add_device_camera/domain/usecases/generate_qr_config_use_case.dart';
import 'package:camera_app/src/features/add_device_camera/domain/usecases/get_token_homeID_usecase.dart';
import 'package:camera_app/src/features/add_device_camera/domain/usecases/listen_pairing_result_usecase.dart';
import 'package:camera_app/src/features/add_device_camera/domain/usecases/process_qr_data_usecase.dart';
import 'package:camera_app/src/features/add_device_camera/domain/usecases/start_config_wifi_device_usecase.dart';
import 'package:camera_app/src/features/add_device_camera/domain/usecases/start_device_pairing_usecase.dart';
import 'package:camera_app/src/features/add_device_camera/domain/usecases/start_qr_code_paring.dart';
import 'package:camera_app/src/features/add_device_camera/domain/usecases/start_udp_monitoring_usecase.dart';
import 'package:camera_app/src/features/add_device_camera/domain/usecases/stop_device_pairing_usecase.dart';
import 'package:camera_app/src/features/add_device_camera/domain/usecases/stop_udp_monitoring_usecase.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/bloc/device_config/device_addition_flow_bloc.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/bloc/device_pairing/device_pairing_bloc.dart';
import 'package:camera_app/src/shared/device_management/services/device_service.dart';
import 'package:get_it/get_it.dart';

/// Dependency Injection cho Device Pairing Feature
class DevicePairingDI {
  static final GetIt _getIt = GetIt.instance;

  /// Khởi tạo tất cả dependencies cho Device Pairing feature
  static void init() {
    // Data Sources
    _getIt.registerLazySingleton<DevicePairingRemoteDataSource>(() => DevicePairingRemoteDataSourceImpl());
    _getIt.registerLazySingleton<WiFiConfigRemoteDataSource>(() => WiFiConfigRemoteDataSourceImpl());

    // Repositories
    _getIt.registerLazySingleton<DevicePairingRepository>(
      () => DevicePairingRepositoryImpl(remoteDataSource: _getIt()),
    );
    _getIt.registerLazySingleton<WiFiConfigRepository>(() => WiFiConfigRepositoryImpl(remoteDataSource: _getIt()));

    // Services
    _getIt.registerLazySingleton<DeviceService>(() => DeviceService());

    // Use Cases
    _getIt.registerLazySingleton(() => ProcessQrDataUseCase(_getIt()));
    _getIt.registerLazySingleton(() => StartDevicePairingUseCase(_getIt()));
    _getIt.registerLazySingleton(() => ListenPairingResultUseCase(_getIt()));
    _getIt.registerLazySingleton(() => StopDevicePairingUseCase(_getIt()));
    _getIt.registerLazySingleton(() => ConfigureWiFiUseCase(_getIt()));
    _getIt.registerLazySingleton(() => StartUdpMonitoringUseCase(_getIt()));
    _getIt.registerLazySingleton(() => StopUdpMonitoringUseCase(_getIt()));
    _getIt.registerLazySingleton(() => StartConfigWifiDeviceUsecase(_getIt()));
    _getIt.registerLazySingleton(() => GetTokenHomeIdUseCase(_getIt()));
    _getIt.registerLazySingleton(() => CreateHomeManagementUsecase(_getIt()));
    _getIt.registerLazySingleton(() => StartQrCodePairingUseCase(_getIt()));
    _getIt.registerLazySingleton<GenerateQrConfigUseCase>(() => GenerateQrConfigUseCase());
    _getIt.registerLazySingleton<DeviceAdditionFlowUseCase>(
      () => DeviceAdditionFlowUseCase(deviceService: _getIt(), generateQrConfigUseCase: _getIt()),
    );

    // Blocs
    _getIt.registerFactory(
      () => DevicePairingBloc(
        processQrDataUseCase: _getIt(),
        startDevicePairingUseCase: _getIt(),
        listenPairingResultUseCase: _getIt(),
        stopDevicePairingUseCase: _getIt(),
      ),
    );
    // _getIt.registerFactory(
    //   () => WiFiConfigBloc(
    //     configureWiFiUseCase: _getIt(),
    //     startUdpMonitoringUseCase: _getIt(),
    //     stopUdpMonitoringUseCase: _getIt(),
    //   ),
    // );
    _getIt.registerFactory(
      () => DeviceAdditionFlowBloc(deviceAdditionFlowUseCase: _getIt(), _getIt(), _getIt(), _getIt(), _getIt()),
    );
  }

  /// Lấy DevicePairingBloc
  static DevicePairingBloc get devicePairingBloc => _getIt<DevicePairingBloc>();

  /// Lấy WiFiConfigBloc
  // static WiFiConfigBloc get wifiConfigBloc => _getIt<WiFiConfigBloc>();

  /// Lấy DeviceAdditionFlowBloc
  static DeviceAdditionFlowBloc get deviceAdditionFlowBloc => _getIt<DeviceAdditionFlowBloc>();

  /// Lấy DeviceService
  static DeviceService get deviceService => _getIt<DeviceService>();

  /// Lấy DevicePairingRepository
  static DevicePairingRepository get devicePairingRepository => _getIt<DevicePairingRepository>();

  /// Lấy WiFiConfigRepository
  static WiFiConfigRepository get wifiConfigRepository => _getIt<WiFiConfigRepository>();

  /// Xóa tất cả dependencies
  static void dispose() {
    // Unregister data sources
    _getIt.unregister<DevicePairingRemoteDataSource>();
    _getIt.unregister<WiFiConfigRemoteDataSource>();

    // Unregister repositories
    _getIt.unregister<DevicePairingRepository>();
    _getIt.unregister<WiFiConfigRepository>();

    // Unregister services
    _getIt.unregister<DeviceService>();

    // Unregister use cases
    _getIt.unregister<ProcessQrDataUseCase>();
    _getIt.unregister<StartDevicePairingUseCase>();
    _getIt.unregister<ListenPairingResultUseCase>();
    _getIt.unregister<StopDevicePairingUseCase>();
    _getIt.unregister<ConfigureWiFiUseCase>();
    _getIt.unregister<StartUdpMonitoringUseCase>();
    _getIt.unregister<StopUdpMonitoringUseCase>();
    _getIt.unregister<StartConfigWifiDeviceUsecase>();
    _getIt.unregister<GetTokenHomeIdUseCase>();
    _getIt.unregister<CreateHomeManagementUsecase>();
    _getIt.unregister<StartQrCodePairingUseCase>();
    _getIt.unregister<GenerateQrConfigUseCase>();
    _getIt.unregister<DeviceAdditionFlowUseCase>();

    // Unregister blocs
    _getIt.unregister<DevicePairingBloc>();
    // _getIt.unregister<WiFiConfigBloc>();
    _getIt.unregister<DeviceAdditionFlowBloc>();
  }
}
