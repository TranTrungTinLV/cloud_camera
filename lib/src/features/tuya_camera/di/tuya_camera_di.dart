import 'package:camera_app/src/features/tuya_camera/domain/usecases/add_or_update_group_usecase.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/create_group_usecase.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/create_or_update_group_biz_usecase.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/dismiss_group_biz_usecase.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/fetch_device_list_biz_usecase.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/get_dp_json_value.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/get_motion_sensivity_use_case.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/get_wifi_signal_strength_usecase.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/set_dp_value_json_usecase.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/set_dp_value_usecase.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/set_motion_sensivity_use_case.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/update_group_biz_usecase.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/update_group_usecase.dart';
import 'package:camera_app/src/features/tuya_camera/presentation/bloc/update_name/update_name_bloc.dart';
import 'package:get_it/get_it.dart';

import '../data/datasources/tuya_camera_remote_datasource.dart';
import '../data/datasources/tuya_home_datasource.dart';
import '../data/repositories/tuya_camera_repository_impl.dart';
import '../domain/repositories/tuya_camera_repository.dart';
import '../domain/services/tuya_camera_service.dart';
import '../domain/usecases/get_all_devices_usecase.dart';
import '../domain/usecases/get_current_home_id_usecase.dart';
import '../domain/usecases/get_device_by_id_usecase.dart';
import '../domain/usecases/get_thumbnail_usecase.dart';
import '../domain/usecases/update_camera_name_usecase.dart';
import '../presentation/bloc/tuya_camera_bloc.dart';

/// Dependency Injection cho Tuya Camera Feature
class TuyaCameraDI {
  static final GetIt _getIt = GetIt.instance;

  /// Khởi tạo tất cả dependencies cho Tuya Camera feature
  static void init() {
    // Data Sources
    _getIt.registerLazySingleton<TuyaHomeDataSource>(() => TuyaHomeDataSourceImpl());

    _getIt.registerLazySingleton<TuyaCameraRemoteDataSource>(
      () => TuyaCameraRemoteDataSourceImpl(homeDataSource: _getIt<TuyaHomeDataSource>()),
    );

    // Repositories
    _getIt.registerLazySingleton<TuyaCameraRepository>(
      () => TuyaCameraRepositoryImpl(_getIt<TuyaCameraRemoteDataSource>()),
    );

    // Use Cases
    _getIt.registerLazySingleton<GetDeviceByIdUseCase>(() => GetDeviceByIdUseCase(_getIt<TuyaCameraRepository>()));

    _getIt.registerLazySingleton<GetAllDevicesUseCase>(() => GetAllDevicesUseCase(_getIt<TuyaCameraRepository>()));

    _getIt.registerLazySingleton<SetDpValueUseCase>(() => SetDpValueUseCase(_getIt<TuyaCameraRepository>()));
    _getIt.registerLazySingleton<SetDpJsonValueUseCase>(() => SetDpJsonValueUseCase(_getIt<TuyaCameraRepository>()));
    _getIt.registerLazySingleton<GetDpJsonValueUseCase>(() => GetDpJsonValueUseCase(_getIt<TuyaCameraRepository>()));
    _getIt.registerLazySingleton<GetWifiSignalStrengthUseCase>(
      () => GetWifiSignalStrengthUseCase(_getIt<TuyaCameraRepository>()),
    );
    // ! sensivity
    _getIt.registerLazySingleton<GetMotionSensitivityUseCase>(
      () => GetMotionSensitivityUseCase(_getIt<TuyaCameraRepository>()),
    );
    _getIt.registerLazySingleton<SetMotionSensitivityUseCase>(
      () => SetMotionSensitivityUseCase(_getIt<TuyaCameraRepository>()),
    );
    // 🆕 Thêm GetThumbnailUseCase
    _getIt.registerLazySingleton<GetThumbnailUseCase>(() => GetThumbnailUseCase(_getIt<TuyaCameraRepository>()));

    _getIt.registerLazySingleton<UpdateCameraNameUseCase>(
      () => UpdateCameraNameUseCase(_getIt<TuyaCameraRepository>()),
    );

    // 🆕 Thêm GetCurrentHomeIdUseCase
    _getIt.registerLazySingleton<GetCurrentHomeIdUseCase>(() => GetCurrentHomeIdUseCase(_getIt<TuyaHomeDataSource>()));

    //! 🆕 Thêm CreateGroupUseCase
    _getIt.registerLazySingleton<CreateGroupUseCase>(() => CreateGroupUseCase(_getIt<TuyaCameraRepository>()));
    _getIt.registerLazySingleton<UpdateGroupUseCase>(() => UpdateGroupUseCase(_getIt<TuyaCameraRepository>()));
    _getIt.registerLazySingleton<AddOrUpdateGroupUseCase>(
      () => AddOrUpdateGroupUseCase(_getIt<TuyaCameraRepository>()),
    );
    // 🆕 Group Management BizBundle
    _getIt.registerLazySingleton<FetchDeviceListBizUseCase>(
      () => FetchDeviceListBizUseCase(_getIt<TuyaCameraRepository>()),
    );
    _getIt.registerLazySingleton<DismissGroupBizUseCase>(() => DismissGroupBizUseCase(_getIt<TuyaCameraRepository>()));
    _getIt.registerLazySingleton<CreateOrUpdateGroupBizUseCase>(
      () => CreateOrUpdateGroupBizUseCase(_getIt<TuyaCameraRepository>()),
    );
    _getIt.registerLazySingleton<UpdateGroupBizUseCase>(() => UpdateGroupBizUseCase(_getIt<TuyaCameraRepository>()));
    // // Services
    // _getIt.registerLazySingleton<TuyaCameraService>(
    //   () => TuyaCameraService(
    //     getDeviceByIdUseCase: _getIt<GetDeviceByIdUseCase>(),
    //     getAllDevicesUseCase: _getIt<GetAllDevicesUseCase>(),
    //   ),
    // );

    // Bloc - Đăng ký lazySingleton để đảm bảo chỉ có 1 instance duy nhất
    _getIt.registerLazySingleton<TuyaCameraBloc>(
      () => TuyaCameraBloc(
        getSensivityUsecase: _getIt<GetMotionSensitivityUseCase>(),
        setSensivityUsecase: _getIt<SetMotionSensitivityUseCase>(),
        getDeviceByIdUseCase: _getIt<GetDeviceByIdUseCase>(),
        getAllDevicesUseCase: _getIt<GetAllDevicesUseCase>(),
        setDpsValueUsecase: _getIt<SetDpValueUseCase>(),
        setDpJsonValueUseCase: _getIt<SetDpJsonValueUseCase>(),
        getCurrentHomeIdUseCase: _getIt<GetCurrentHomeIdUseCase>(),
        repository: _getIt<TuyaCameraRepository>(),
        getDpJsonValueUseCase: _getIt<GetDpJsonValueUseCase>(),
        getWifiSignalStrengthUseCase: _getIt<GetWifiSignalStrengthUseCase>(),
        createGroupUseCase: _getIt<CreateGroupUseCase>(),
        updateGroupUseCase: _getIt<UpdateGroupUseCase>(), // Tạm thời dùng lại CreateGroupUseCase (sẽ tạo riêng nếu cần
        addOrUpdateGroupUseCase: _getIt<AddOrUpdateGroupUseCase>(),

        // 🆕 BizBundle
        fetchDeviceListBizUseCase: _getIt<FetchDeviceListBizUseCase>(),
        dismissGroupBizUseCase: _getIt<DismissGroupBizUseCase>(),
        createOrUpdateGroupBizUseCase: _getIt<CreateOrUpdateGroupBizUseCase>(),
        updateGroupBizUseCase: _getIt<UpdateGroupBizUseCase>(),
      ),
    );

    // Đăng ký UpdateNameBloc như factory để tạo instance mới mỗi lần sử dụng
    _getIt.registerFactory<UpdateNameBloc>(() => UpdateNameBloc(_getIt<UpdateCameraNameUseCase>()));
  }

  /// Lấy TuyaCameraService để các feature khác có thể sử dụng
  static TuyaCameraService get service => _getIt<TuyaCameraService>();

  /// Lấy TuyaCameraBloc
  static TuyaCameraBloc get bloc => _getIt<TuyaCameraBloc>();

  /// Lấy GetDeviceByIdUseCase
  static GetDeviceByIdUseCase get getDeviceByIdUseCase => _getIt<GetDeviceByIdUseCase>();

  /// Lấy GetAllDevicesUseCase
  static GetAllDevicesUseCase get getAllDevicesUseCase => _getIt<GetAllDevicesUseCase>();

  /// set DPSValueUseCase
  static GetAllDevicesUseCase get setDpsValueUsecase => _getIt<GetAllDevicesUseCase>();

  /// Lấy TuyaCameraRepository
  static TuyaCameraRepository get repository => _getIt<TuyaCameraRepository>();

  /// Lấy GetThumbnailUseCase
  static GetThumbnailUseCase get getThumbnailUseCase => _getIt<GetThumbnailUseCase>();

  /// Lấy UpdateNameBloc - Tạo instance mới mỗi lần gọi
  static UpdateNameBloc get updateNameBloc => _getIt.call<UpdateNameBloc>();

  /// Lấy UpdateCameraNameUseCase
  static UpdateCameraNameUseCase get updateCameraNameUseCase => _getIt<UpdateCameraNameUseCase>();

  /// 🆕 Lấy GetCurrentHomeIdUseCase
  static GetCurrentHomeIdUseCase get getCurrentHomeIdUseCase => _getIt<GetCurrentHomeIdUseCase>();

  /// Lấy GetWifiSignalStrengthUseCase
  static GetWifiSignalStrengthUseCase get getWifiSignalStrengthUseCase => _getIt<GetWifiSignalStrengthUseCase>();

  // 🆕 Lấy CreateGroupUseCase
  static CreateGroupUseCase get createGroupUseCase => _getIt<CreateGroupUseCase>();
  static UpdateGroupUseCase get updateUseCase => _getIt<UpdateGroupUseCase>();
  static AddOrUpdateGroupUseCase get addOrUpdateUseCase => _getIt<AddOrUpdateGroupUseCase>();

  static FetchDeviceListBizUseCase get fetchDeviceListBizUseCase => _getIt<FetchDeviceListBizUseCase>();
  static DismissGroupBizUseCase get dismissGroupBizUseCase => _getIt<DismissGroupBizUseCase>();
  static CreateOrUpdateGroupBizUseCase get createOrUpdateGroupBizUseCase => _getIt<CreateOrUpdateGroupBizUseCase>();
  static UpdateGroupBizUseCase get updateGroupBizUseCase => _getIt<UpdateGroupBizUseCase>();

  /// Xóa tất cả dependencies
  static void dispose() {
    _getIt.unregister<TuyaHomeDataSource>();
    _getIt.unregister<TuyaCameraRemoteDataSource>();
    _getIt.unregister<TuyaCameraRepository>();
    _getIt.unregister<GetDeviceByIdUseCase>();
    _getIt.unregister<GetAllDevicesUseCase>();
    _getIt.unregister<TuyaCameraService>();
    _getIt.unregister<TuyaCameraBloc>();
    _getIt.unregister<GetThumbnailUseCase>();
    _getIt.unregister<UpdateCameraNameUseCase>();
    _getIt.unregister<UpdateNameBloc>();
    _getIt.unregister<GetCurrentHomeIdUseCase>();
    _getIt.unregister<GetMotionSensitivityUseCase>();
    _getIt.unregister<SetMotionSensitivityUseCase>();
    _getIt.unregister<GetWifiSignalStrengthUseCase>();
    _getIt.unregister<CreateGroupUseCase>();
    _getIt.unregister<UpdateGroupUseCase>();
    _getIt.unregister<AddOrUpdateGroupUseCase>();
    // ! BizBundle
    _getIt.unregister<FetchDeviceListBizUseCase>();
    _getIt.unregister<DismissGroupBizUseCase>();
    _getIt.unregister<CreateOrUpdateGroupBizUseCase>();
    _getIt.unregister<UpdateGroupBizUseCase>();
  }
}
