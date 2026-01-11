import 'package:camera_app/src/features/multi_tracking/domain/usecases/multi_camera/disconnect_all_cameras_usecase.dart';
import 'package:camera_app/src/features/videos/data/datasources/mock_video_control_datasource.dart';
import 'package:camera_app/src/features/videos/data/datasources/mock_video_datasource.dart';
import 'package:camera_app/src/features/videos/data/datasources/ptz_control_remote_datasource.dart';
import 'package:camera_app/src/features/videos/data/datasources/ptz_preset_remote_datasource.dart';
import 'package:camera_app/src/features/videos/data/repositories/ptz_control_repository_impl.dart';
import 'package:camera_app/src/features/videos/data/repositories/ptz_preset_repository_impl.dart';
import 'package:camera_app/src/features/videos/data/repositories/video_control_repository_impl.dart';
import 'package:camera_app/src/features/videos/data/repositories/video_repository_impl.dart';
import 'package:camera_app/src/features/videos/data/services/ptz_service_impl.dart';
import 'package:camera_app/src/features/videos/domain/repositories/ptz_control_repository.dart';
import 'package:camera_app/src/features/videos/domain/repositories/ptz_preset_repository.dart';
import 'package:camera_app/src/features/videos/domain/repositories/video_control_repository.dart';
import 'package:camera_app/src/features/videos/domain/repositories/video_repository.dart';
import 'package:camera_app/src/features/videos/domain/usecases/ptz_controls/get_device_capabilities_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/ptz_controls/send_ptz_command_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/ptz_preset/check_support_collection_point_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/ptz_preset/delete_preset_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/ptz_preset/get_preset_list_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/ptz_preset/goto_preset_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/ptz_preset/rename_preset_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/ptz_preset/set_cruise_mode_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/video_controls/close_stream_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/video_controls/get_current_state_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/video_controls/get_quality_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/video_controls/get_video_bitrate_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/video_controls/open_stream_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/video_controls/set_preset_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/video_controls/set_quality_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/video_controls/take_screenshot_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/video_controls/toggle_recording_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/video_controls/toggle_talk_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/video_controls/toggle_voice_usecase.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/ptz_controls/ptz_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/ptz_preset/ptz_preset_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_bloc.dart';
import 'package:get_it/get_it.dart';

/// Dependency Injection cho Videos Feature
class VideoDI {
  static final GetIt _getIt = GetIt.instance;

  /// Khởi tạo tất cả dependencies cho Videos feature
  static void init() {
    // Data Sources
    _getIt.registerLazySingleton<PTZPresetRemoteDataSource>(() => PTZPresetRemoteDataSourceImpl());
    _getIt.registerLazySingleton<PtzControlRemoteDataSource>(() => PtzControlRemoteDataSourceImpl());
    _getIt.registerLazySingleton<MockVideoControlDataSource>(() => MockVideoControlDataSource());
    _getIt.registerLazySingleton<MockVideoDataSource>(() => MockVideoDataSource());
    _getIt.registerLazySingleton<VideoDataSource>(() => MockVideoDataSource());

    // Services
    _getIt.registerLazySingleton<EchoP2PClient>(() => EchoP2PClient());
    _getIt.registerLazySingleton<PtzService>(() => PtzServiceImpl());

    // Repositories
    _getIt.registerLazySingleton<PTZPresetRepository>(() => PTZPresetRepositoryImpl(_getIt()));
    _getIt.registerLazySingleton<PtzControlRepository>(() => PtzControlRepositoryImpl(dataSource: _getIt()));
    _getIt.registerLazySingleton<VideoControlRepository>(() => VideoControlRepositoryImpl(dataSource: _getIt()));
    _getIt.registerLazySingleton<VideoRepository>(() => VideoRepositoryImpl(_getIt<VideoDataSource>()));

    // Use Cases
    _getIt.registerLazySingleton(() => GetPresetListUseCase(_getIt()));
    _getIt.registerLazySingleton(() => SetPresetUseCase(_getIt()));
    _getIt.registerLazySingleton(() => SetCruiseModeUseCase(_getIt()));
    _getIt.registerLazySingleton(() => DeletePresetUseCase(_getIt()));
    _getIt.registerLazySingleton(() => RenamePresetUseCase(_getIt()));
    _getIt.registerLazySingleton(() => CheckSupportCollectionPointUseCase(_getIt()));

    _getIt.registerLazySingleton(() => GotoPresetUseCase(_getIt()));
    _getIt.registerLazySingleton(() => GetDeviceCapabilitiesUseCase(_getIt()));
    _getIt.registerLazySingleton(() => SendPtzCommandUseCase(_getIt()));
    _getIt.registerLazySingleton(() => OpenStreamUseCase(_getIt()));
    _getIt.registerLazySingleton(() => CloseStreamUseCase(_getIt()));
    _getIt.registerLazySingleton(() => SetQualityUseCase(_getIt()));
    _getIt.registerLazySingleton(() => GetQualityUseCase(_getIt()));
    _getIt.registerLazySingleton(() => GetVideoBitrateUseCase(repository: _getIt()));

    _getIt.registerLazySingleton(() => ToggleVoiceUseCase(_getIt()));
    _getIt.registerLazySingleton(() => ToggleRecordingUseCase(_getIt()));
    _getIt.registerLazySingleton(() => ToggleTalkUseCase(_getIt()));
    _getIt.registerLazySingleton(() => TakeScreenshotUseCase(_getIt()));
    _getIt.registerLazySingleton(() => GetCurrentStateUseCase(_getIt()));

    // Video Controls Use Cases Bundle
    _getIt.registerLazySingleton(
      () => VideoControlsUseCases(
        getVideoQuality: _getIt(),
        openStream: _getIt(),
        closeStream: _getIt(),
        setVideoQuality: _getIt(),
        toggleVoice: _getIt(),
        toggleRecording: _getIt(),
        toggleTalk: _getIt(),
        takeScreenshot: _getIt(),
        getCurrentState: _getIt(),
        videoDataSource: _getIt<VideoDataSource>(),
        disconnectAll: _getIt(),
      ),
    );

    // Blocs
    _getIt.registerFactory(() => PtzControlsBloc(getDeviceCapabilities: _getIt(), sendPtzCommand: _getIt()));
    _getIt.registerFactoryParam<PTZPresetBloc, String, int>(
      (did, channel) => PTZPresetBloc(
        did: did,
        channel: channel,
        setPreset: _getIt(),
        deletePreset: _getIt(),
        gotoPreset: _getIt(),
        getPresetList: _getIt(),
        setCruiseModeUseCase: _getIt(),
        checkSupport: _getIt(),
        renamePreset: _getIt(),
      ),
    );
    // _getIt.registerLazySingleton(() => VideoControlsBloc(_getIt()));
    _getIt.registerSingleton<VideoControlsBloc>(VideoControlsBloc(_getIt()));
  }

  /// Lấy PtzControlsBloc
  static PtzControlsBloc get ptzControlsBloc => _getIt<PtzControlsBloc>();

  /// Lấy PTZPresetBloc với parameters
  static PTZPresetBloc getPtzPresetBloc(String did, int channel) => _getIt<PTZPresetBloc>(param1: did, param2: 0);

  /// Lấy VideoControlsBloc
  static VideoControlsBloc get videoControlsBloc => _getIt<VideoControlsBloc>();

  /// Lấy VideoRepository
  static VideoRepository get videoRepository => _getIt<VideoRepository>();

  /// Lấy PtzService
  static PtzService get ptzService => _getIt<PtzService>();

  /// Lấy EchoP2PClient
  static EchoP2PClient get echoP2PClient => _getIt<EchoP2PClient>();

  /// Xóa tất cả dependencies
  static void dispose() {
    // Unregister data sources
    _getIt.unregister<PTZPresetRemoteDataSource>();
    _getIt.unregister<PtzControlRemoteDataSource>();
    _getIt.unregister<MockVideoControlDataSource>();
    _getIt.unregister<MockVideoDataSource>();
    _getIt.unregister<VideoDataSource>();

    // Unregister services
    _getIt.unregister<EchoP2PClient>();
    _getIt.unregister<PtzService>();

    // Unregister repositories
    _getIt.unregister<PTZPresetRepository>();
    _getIt.unregister<PtzControlRepository>();
    _getIt.unregister<VideoControlRepository>();
    _getIt.unregister<VideoRepository>();

    // Unregister use cases
    _getIt.unregister<GetPresetListUseCase>();
    _getIt.unregister<SetPresetUseCase>();
    _getIt.unregister<SetCruiseModeUseCase>();

    _getIt.unregister<GotoPresetUseCase>();
    _getIt.unregister<GetDeviceCapabilitiesUseCase>();
    _getIt.unregister<SendPtzCommandUseCase>();
    _getIt.unregister<OpenStreamUseCase>();
    _getIt.unregister<CloseStreamUseCase>();
    _getIt.unregister<SetQualityUseCase>();
    _getIt.unregister<GetQualityUseCase>();
    _getIt.unregister<GetVideoBitrateUseCase>();

    _getIt.unregister<ToggleVoiceUseCase>();
    _getIt.unregister<ToggleRecordingUseCase>();
    _getIt.unregister<ToggleTalkUseCase>();
    _getIt.unregister<TakeScreenshotUseCase>();
    _getIt.unregister<GetCurrentStateUseCase>();

    _getIt.unregister<DisconnectAllCamerasUseCase>();

    _getIt.unregister<VideoControlsUseCases>();

    // Unregister blocs
    _getIt.unregister<PtzControlsBloc>();
    _getIt.unregister<PTZPresetBloc>();
    _getIt.unregister<VideoControlsBloc>();
  }
}
