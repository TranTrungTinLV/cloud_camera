import 'package:camera_app/src/features/playback/data/datasources/playback_remote_data_source.dart';
import 'package:camera_app/src/features/playback/data/repositories/playback_repository_impl.dart';
import 'package:camera_app/src/features/playback/domain/repositories/playback_repository.dart';
import 'package:camera_app/src/features/playback/domain/usecases/audio_record_playback_usecase.dart';
import 'package:camera_app/src/features/playback/domain/usecases/available_day_usecase.dart';
import 'package:camera_app/src/features/playback/domain/usecases/close_playback_usecase.dart';
// Alert message usecases moved to alert_message feature
import 'package:camera_app/src/features/playback/domain/usecases/get_support_speed_change.dart';
// Alert message usecases moved to alert_message feature
import 'package:camera_app/src/features/playback/domain/usecases/pause_playback_usecase.dart';
import 'package:camera_app/src/features/playback/domain/usecases/resume_playback_usecase.dart';
import 'package:camera_app/src/features/playback/domain/usecases/seek_playback_usecase.dart';
import 'package:camera_app/src/features/playback/domain/usecases/set_playback_speed.dart';
// AlertBloc moved to alert_message feature
import 'package:camera_app/src/features/playback/presentation/bloc/calendar_bloc/calendar_bloc.dart';
import 'package:camera_app/src/features/playback/presentation/bloc/playback_bloc.dart';
import 'package:get_it/get_it.dart';

/// Dependency Injection cho Playback Feature
class PlaybackDI {
  static final GetIt _getIt = GetIt.instance;

  /// Khởi tạo tất cả dependencies cho Playback feature
  static void init() {
    // Data Sources
    _getIt.registerLazySingleton<PlaybackRemoteDataSource>(() => PlaybackRemoteDataSourceImpl());

    // Repositories
    _getIt.registerLazySingleton<PlaybackRepository>(() => PlaybackRepositoryListImpl(remoteDataSource: _getIt()));

    // Use Cases

    _getIt.registerLazySingleton(() => SetPlaybackSpeed(_getIt()));
    _getIt.registerLazySingleton(() => ClosePlaybackUseCase(_getIt()));
    _getIt.registerLazySingleton(() => SeekPlayback(_getIt()));

    _getIt.registerLazySingleton(() => ToggleAudioPlaybackUseCase(_getIt()));

    _getIt.registerLazySingleton(() => ResumePlaybackUseCase(_getIt()));
    _getIt.registerLazySingleton(() => PausePlaybackUseCase(_getIt()));
    _getIt.registerLazySingleton(() => GetAvailableDaysUseCase(_getIt()));

    // Alert message usecases are registered in AlertMessageDI
    _getIt.registerLazySingleton(() => GetSupportedSpeedsUseCase(_getIt()));
    // Blocs
    _getIt.registerFactory(
      () => PlaybackBloc(
        getSupportedSpeeds: _getIt(),
        seek: _getIt(),
        speed: _getIt(),
        closePlayback: _getIt(),

        getAudioRecordPlayback: _getIt(),

        pausePlayback: _getIt(),
        resumePlayback: _getIt(),
        getAvailableDays: _getIt(),
      ),
    );

    // calendar_bloc
    _getIt.registerFactory(() => CalendarBloc(getAvailableDays: _getIt()));

    // AlertBloc is registered in AlertMessageDI
  }

  /// Lấy PlaybackBloc
  static PlaybackBloc get playbackBloc => _getIt<PlaybackBloc>();
  // Lấy CalendarBloc
  static CalendarBloc get calendarBloc => _getIt<CalendarBloc>();

  // AlertBloc is managed in AlertMessageDI

  /// Lấy ClosePlaybackUseCase
  static ClosePlaybackUseCase get closePlaybackUseCase => _getIt<ClosePlaybackUseCase>();

  /// Xóa tất cả dependencies
  static void dispose() {
    // Unregister data sources
    _getIt.unregister<PlaybackRemoteDataSource>();

    // Unregister repositories
    _getIt.unregister<PlaybackRepository>();

    // Unregister use cases

    _getIt.unregister<SetPlaybackSpeed>();
    _getIt.unregister<ClosePlaybackUseCase>();
    _getIt.unregister<SeekPlayback>();

    _getIt.unregister<ToggleAudioPlaybackUseCase>();

    _getIt.unregister<ResumePlaybackUseCase>();
    _getIt.unregister<PausePlaybackUseCase>();
    _getIt.unregister<GetAvailableDaysUseCase>();
    // Alert message usecases are unregistered in AlertMessageDI.dispose
    _getIt.unregister<GetSupportedSpeedsUseCase>();
    // Unregister blocs
    _getIt.unregister<PlaybackBloc>();
    _getIt.unregister<CalendarBloc>();
    // AlertBloc unregistered in AlertMessageDI.dispose
  }
}
