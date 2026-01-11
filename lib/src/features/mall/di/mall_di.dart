import 'package:camera_app/src/config/injection_container.dart';
import 'package:camera_app/src/features/mall/data/datasources/mall_platform_data_source.dart';
import 'package:camera_app/src/features/mall/data/repositories/mall_repository_impl.dart';
import 'package:camera_app/src/features/mall/domain/repositories/mall_repository.dart';
import 'package:camera_app/src/features/mall/presentation/bloc/mall_bloc.dart';

/// Dependency Injection cho Mall feature
class MallDI {
  static void init() {
    // Data Source
    sl.registerLazySingleton<MallPlatformDataSource>(() => MallPlatformDataSource());

    // Repository
    sl.registerLazySingleton<MallRepository>(() => MallRepositoryImpl(sl()));

    // Bloc
    sl.registerFactory(() => MallBloc(repository: sl()));
  }

  static void dispose() {
    // Dispose không cần thiết vì GetIt tự quản lý
    // Chỉ unregister nếu thực sự cần
  }
}
