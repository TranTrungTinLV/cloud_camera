import 'package:camera_app/src/features/home/data/datasources/device_remote_data_source.dart';
import 'package:camera_app/src/features/home/data/repositories/device_responsive_impl.dart';
import 'package:camera_app/src/features/home/domain/repositories/device_repository.dart';
import 'package:camera_app/src/features/home/domain/usecases/get_device_by_id_usecase.dart';
import 'package:camera_app/src/features/home/domain/usecases/get_device_list_usecase.dart';
import 'package:camera_app/src/features/home/presentation/bloc/home_bloc.dart';
import 'package:get_it/get_it.dart';

/// Dependency Injection cho Home Feature
class HomeDI {
  static final GetIt _getIt = GetIt.instance;

  /// Khởi tạo tất cả dependencies cho Home feature
  static void init() {
    // Data Sources
    _getIt.registerLazySingleton<DeviceRemoteDataSource>(() => DeviceRemoteDataSourceImpl());

    // Repositories
    _getIt.registerLazySingleton<DeviceRepository>(() => DeviceRepositoryImpl(remoteDataSource: _getIt()));

    // Use Cases
    _getIt.registerLazySingleton(() => GetDeviceListUseCase(_getIt()));
    _getIt.registerLazySingleton(() => GetDeviceByIdUseCase(_getIt()));
  }

  /// Lấy HomeBloc
  static HomeBloc get homeBloc => _getIt<HomeBloc>();

  /// Lấy DeviceRepository
  static DeviceRepository get deviceRepository => _getIt<DeviceRepository>();

  /// Lấy GetDeviceListUseCase
  static GetDeviceListUseCase get getDeviceListUseCase => _getIt<GetDeviceListUseCase>();

  /// Lấy GetDeviceByIdUseCase
  static GetDeviceByIdUseCase get getDeviceByIdUseCase => _getIt<GetDeviceByIdUseCase>();

  /// Xóa tất cả dependencies
  static void dispose() {
    _getIt.unregister<DeviceRemoteDataSource>();
    _getIt.unregister<DeviceRepository>();
    _getIt.unregister<GetDeviceListUseCase>();
    _getIt.unregister<GetDeviceByIdUseCase>();
    _getIt.unregister<HomeBloc>();
  }
}
