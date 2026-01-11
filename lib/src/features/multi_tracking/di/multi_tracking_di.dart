library;

import 'package:camera_app/src/features/multi_tracking/data/datasources/multi_camera_native_data_source.dart';
import 'package:camera_app/src/features/multi_tracking/data/repositories/multi_camera_repository_impl.dart';
import 'package:camera_app/src/features/multi_tracking/domain/repositories/multi_camera_repository.dart';
import 'package:camera_app/src/features/multi_tracking/domain/usecases/multi_camera/connect_multi_camera_usecase.dart';
import 'package:camera_app/src/features/multi_tracking/domain/usecases/multi_camera/disconnect_all_cameras_usecase.dart';
import 'package:camera_app/src/features/multi_tracking/domain/usecases/multi_camera/disconnect_multi_camera_usecase.dart';
import 'package:camera_app/src/features/multi_tracking/domain/usecases/multi_camera/initialize_multi_camera_usecase.dart';
import 'package:camera_app/src/features/multi_tracking/domain/usecases/multi_camera/listen_multi_camera_events_usecase.dart';
import 'package:camera_app/src/features/multi_tracking/domain/usecases/multi_camera/multi_camera_usecases.dart';
import 'package:camera_app/src/features/multi_tracking/domain/usecases/multi_camera/start_multi_preview_usecase.dart';
import 'package:camera_app/src/features/multi_tracking/domain/usecases/multi_camera/stop_multi_preview_usecase.dart';
import 'package:camera_app/src/features/multi_tracking/domain/usecases/multi_camera/get_camera_video_segmentation_usecase.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/bloc/multi_camera/multi_camera_bloc.dart';
import 'package:get_it/get_it.dart';

/// Dependency Injection cho Multi Tracking Feature
class MultiTrackingDI {
  static final GetIt _getIt = GetIt.instance;

  /// Khởi tạo tất cả dependencies cho Multi Tracking feature
  static void init() {
    // Data Sources
    _getIt.registerLazySingleton<MultiCameraNativeDataSource>(() => MultiCameraNativeDataSourceImpl());

    // Repositories
    _getIt.registerLazySingleton<MultiCameraRepository>(
      () => MultiCameraRepositoryImpl(_getIt<MultiCameraNativeDataSource>()),
    );

    // Use Cases
    _getIt.registerLazySingleton(() => InitializeMultiCameraUseCase(_getIt()));
    _getIt.registerLazySingleton(() => ConnectMultiCameraUseCase(_getIt()));
    _getIt.registerLazySingleton(() => StartMultiPreviewUseCase(_getIt()));
    _getIt.registerLazySingleton(() => StopMultiPreviewUseCase(_getIt()));
    _getIt.registerLazySingleton(() => DisconnectMultiCameraUseCase(_getIt()));
    _getIt.registerLazySingleton(() => DisconnectAllCamerasUseCase(_getIt()));
    _getIt.registerLazySingleton(() => ListenMultiCameraEventsUseCase(_getIt()));
    _getIt.registerLazySingleton(() => GetCameraVideoSegmentationUseCase(_getIt()));

    _getIt.registerLazySingleton(
      () => MultiCameraUseCases(
        initialize: _getIt(),
        connect: _getIt(),
        startPreview: _getIt(),
        stopPreview: _getIt(),
        disconnect: _getIt(),
        disconnectAll: _getIt(),
        listenNativeEvents: _getIt(),
        getCameraVideoSegmentation: _getIt(),
      ),
    );

    // Blocs
    _getIt.registerFactory(() => MultiCameraBloc(useCases: _getIt()));
  }

  /// Lấy MultiCameraBloc
  static MultiCameraBloc get multiCameraBloc => _getIt<MultiCameraBloc>();

  /// Lấy MultiCameraRepository
  static MultiCameraRepository get multiCameraRepository => _getIt<MultiCameraRepository>();

  /// Xóa tất cả dependencies
  static void dispose() {
    // Unregister data sources
    _getIt.unregister<MultiCameraNativeDataSource>();

    // Unregister repositories
    _getIt.unregister<MultiCameraRepository>();

    // Unregister use cases
    _getIt.unregister<InitializeMultiCameraUseCase>();
    _getIt.unregister<ConnectMultiCameraUseCase>();
    _getIt.unregister<StartMultiPreviewUseCase>();
    _getIt.unregister<StopMultiPreviewUseCase>();
    _getIt.unregister<DisconnectMultiCameraUseCase>();
    _getIt.unregister<DisconnectAllCamerasUseCase>();
    _getIt.unregister<ListenMultiCameraEventsUseCase>();
    _getIt.unregister<GetCameraVideoSegmentationUseCase>();
    _getIt.unregister<MultiCameraUseCases>();

    // Unregister blocs
    _getIt.unregister<MultiCameraBloc>();
  }
}
