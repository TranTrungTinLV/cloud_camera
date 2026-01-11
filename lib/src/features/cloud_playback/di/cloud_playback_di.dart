import 'package:get_it/get_it.dart';

import '../data/datasources/cloud_playback_remote_data_source.dart';
import '../data/repositories/cloud_playback_repository_impl.dart';
import '../domain/repositories/cloud_playback_repository.dart';
import '../domain/usecases/cloud_playback_usecases.dart';
import '../presentation/bloc/cloud_playback_bloc.dart';

final _sl = GetIt.instance;

class CloudPlaybackDI {
  static void init() {
    // Data sources
    _sl.registerLazySingleton<CloudPlaybackRemoteDataSource>(() => CloudPlaybackRemoteDataSourceImpl());

    // Repository
    _sl.registerLazySingleton<CloudPlaybackRepository>(
      () => CloudPlaybackRepositoryImpl(remoteDataSource: _sl<CloudPlaybackRemoteDataSource>()),
    );

    // Use cases
    _sl.registerLazySingleton(() => CheckCloudSupportUseCase(_sl()));
    _sl.registerLazySingleton(() => LoadCloudDataUseCase(_sl()));
    _sl.registerLazySingleton(() => ReloadCloudDaysUseCase(_sl()));
    _sl.registerLazySingleton(() => GetCloudTimelineUseCase(_sl()));
    _sl.registerLazySingleton(() => GetCloudTimeEventsUseCase(_sl()));
    _sl.registerLazySingleton(() => PlayCloudVideoUseCase(_sl()));
    _sl.registerLazySingleton(() => PauseCloudVideoUseCase(_sl()));
    _sl.registerLazySingleton(() => ResumeCloudVideoUseCase(_sl()));
    _sl.registerLazySingleton(() => StopCloudVideoUseCase(_sl()));
    _sl.registerLazySingleton(() => SetCloudMuteUseCase(_sl()));
    _sl.registerLazySingleton(() => SetCloudPlaybackSpeedUseCase(_sl()));
    _sl.registerLazySingleton(() => DownloadCloudVideoUseCase(_sl()));
    _sl.registerLazySingleton(() => CancelCloudDownloadUseCase(_sl()));
    _sl.registerLazySingleton(() => DeleteCloudVideoUseCase(_sl()));
    _sl.registerLazySingleton(() => StartCloudRecordUseCase(_sl()));
    _sl.registerLazySingleton(() => StopCloudRecordUseCase(_sl()));
    _sl.registerLazySingleton(() => TakeCloudSnapshotUseCase(_sl()));
    _sl.registerLazySingleton(() => DestroyCloudPlaybackUseCase(_sl()));

    // Bloc - Singleton để tránh tạo nhiều instances và conflict EventChannel
    _sl.registerLazySingleton(
      () => CloudPlaybackBloc(
        checkCloudSupport: _sl(),
        loadCloudData: _sl(),
        reloadCloudDays: _sl(),
        getCloudTimeline: _sl(),
        getCloudTimeEvents: _sl(),
        playCloudVideo: _sl(),
        pauseCloudVideo: _sl(),
        resumeCloudVideo: _sl(),
        stopCloudVideo: _sl(),
        setCloudMute: _sl(),
        setCloudPlaybackSpeed: _sl(),
        downloadCloudVideo: _sl(),
        cancelCloudDownload: _sl(),
        deleteCloudVideo: _sl(),
        startCloudRecord: _sl(),
        stopCloudRecord: _sl(),
        takeCloudSnapshot: _sl(),
        destroyCloudPlayback: _sl(),
      ),
    );
  }

  static void dispose() {
    // Clean up if needed
  }
}
