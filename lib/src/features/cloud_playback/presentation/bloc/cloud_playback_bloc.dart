import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/cloud_playback_entity.dart';
import '../../domain/usecases/cloud_playback_usecases.dart';

part 'cloud_playback_event.dart';
part 'cloud_playback_state.dart';

class CloudPlaybackBloc extends Bloc<CloudPlaybackEvent, CloudPlaybackState> {
  final CheckCloudSupportUseCase checkCloudSupport;
  final LoadCloudDataUseCase loadCloudData;
  final ReloadCloudDaysUseCase reloadCloudDays;
  final GetCloudTimelineUseCase getCloudTimeline;
  final GetCloudTimeEventsUseCase getCloudTimeEvents;
  final PlayCloudVideoUseCase playCloudVideo;
  final PauseCloudVideoUseCase pauseCloudVideo;
  final ResumeCloudVideoUseCase resumeCloudVideo;
  final StopCloudVideoUseCase stopCloudVideo;
  final SetCloudMuteUseCase setCloudMute;
  final SetCloudPlaybackSpeedUseCase setCloudPlaybackSpeed;
  final DownloadCloudVideoUseCase downloadCloudVideo;
  final CancelCloudDownloadUseCase cancelCloudDownload;
  final DeleteCloudVideoUseCase deleteCloudVideo;
  final StartCloudRecordUseCase startCloudRecord;
  final StopCloudRecordUseCase stopCloudRecord;
  final TakeCloudSnapshotUseCase takeCloudSnapshot;
  final DestroyCloudPlaybackUseCase destroyCloudPlayback;

  StreamSubscription? _eventSubscription;
  static const _eventChannel = EventChannel('tuya_cloud_playback_event');

  CloudPlaybackBloc({
    required this.checkCloudSupport,
    required this.loadCloudData,
    required this.reloadCloudDays,
    required this.getCloudTimeline,
    required this.getCloudTimeEvents,
    required this.playCloudVideo,
    required this.pauseCloudVideo,
    required this.resumeCloudVideo,
    required this.stopCloudVideo,
    required this.setCloudMute,
    required this.setCloudPlaybackSpeed,
    required this.downloadCloudVideo,
    required this.cancelCloudDownload,
    required this.deleteCloudVideo,
    required this.startCloudRecord,
    required this.stopCloudRecord,
    required this.takeCloudSnapshot,
    required this.destroyCloudPlayback,
  }) : super(const CloudPlaybackState()) {
    _setupEventChannel();

    on<CheckCloudSupportEvent>(_onCheckCloudSupport);
    on<LoadCloudDataEvent>(_onLoadCloudData);
    on<ReloadCloudDaysEvent>(_onReloadCloudDays);
    on<LoadCloudTimelineEvent>(_onLoadCloudTimeline);
    on<LoadCloudTimeEventsEvent>(_onLoadCloudTimeEvents);
    on<PlayCloudVideoEvent>(_onPlayCloudVideo);
    on<PauseCloudVideoEvent>(_onPauseCloudVideo);
    on<ResumeCloudVideoEvent>(_onResumeCloudVideo);
    on<StopCloudVideoEvent>(_onStopCloudVideo);
    on<SeekCloudVideoEvent>(_onSeekCloudVideo);
    on<SetCloudMuteEvent>(_onSetCloudMute);
    on<SetCloudPlaybackSpeedEvent>(_onSetCloudPlaybackSpeed);
    on<DownloadCloudVideoEvent>(_onDownloadCloudVideo);
    on<CancelCloudDownloadEvent>(_onCancelCloudDownload);
    on<DeleteCloudVideoEvent>(_onDeleteCloudVideo);
    on<StartCloudRecordEvent>(_onStartCloudRecord);
    on<StopCloudRecordEvent>(_onStopCloudRecord);
    on<TakeCloudSnapshotEvent>(_onTakeCloudSnapshot);
    on<UpdateCloudPlaybackTimeEvent>(_onUpdatePlaybackTime);
    on<DestroyCloudPlaybackEvent>(_onDestroyCloudPlayback);
    on<_NativePlaybackStateEvent>(_onNativePlaybackState);
    on<_NativeDownloadProgressEvent>(_onNativeDownloadProgress);
    on<_NativeMuteChangedEvent>(_onNativeMuteChanged);
    on<_NativeSpeedChangedEvent>(_onNativeSpeedChanged);
    on<_NativeRecordStateEvent>(_onNativeRecordState);
    on<_NativeSnapshotTakenEvent>(_onNativeSnapshotTaken);
  }

  void _setupEventChannel() {
    _eventSubscription = _eventChannel.receiveBroadcastStream().listen(
      (event) {
        if (event is Map) {
          _handleNativeEvent(Map<String, dynamic>.from(event));
        }
      },
      onError: (error) {
        debugPrint('Cloud playback event error: $error');
      },
    );
  }

  void _handleNativeEvent(Map<String, dynamic> event) {
    final eventName = event['event'] as String?;

    switch (eventName) {
      case 'cloud_playback_tick':
        final timestamp = event['timestamp'] as int? ?? 0;
        final zeroClock = event['zeroClock'] as int? ?? 0;
        // ✅ First tick means video is ready (like first_frame_rendered)
        add(UpdateCloudPlaybackTimeEvent(timestamp, zeroClock, isFirstTick: !state.isVideoReady));
        break;

      case 'cloud_playback_paused':
        add(_NativePlaybackStateEvent(isPlaying: false, isPaused: true, status: CloudPlaybackStatus.paused));
        break;

      case 'cloud_playback_resumed':
        add(_NativePlaybackStateEvent(isPlaying: true, isPaused: false, status: CloudPlaybackStatus.playing));
        break;

      case 'cloud_playback_stopped':
      case 'cloud_playback_finished':
        add(_NativePlaybackStateEvent(isPlaying: false, isPaused: false, status: CloudPlaybackStatus.stopped));
        break;

      case 'cloud_download_progress':
        final progress = event['progress'] as int? ?? 0;
        add(_NativeDownloadProgressEvent(progress: progress, isDownloading: true));
        break;

      case 'cloud_download_completed':
        add(_NativeDownloadProgressEvent(progress: 100, isDownloading: false));
        break;

      case 'cloud_download_failed':
        add(_NativeDownloadProgressEvent(progress: 0, isDownloading: false, errorMessage: event['error'] as String?));
        break;

      case 'cloud_mute_changed':
        final isMuted = event['isMuted'] as bool? ?? true;
        add(_NativeMuteChangedEvent(isMuted));
        break;

      case 'cloud_speed_changed':
        final speed = event['speed'] as int? ?? 1;
        add(_NativeSpeedChangedEvent(speed));
        break;

      case 'cloud_record_started':
        add(_NativeRecordStateEvent(true));
        break;

      case 'cloud_record_stopped':
        add(_NativeRecordStateEvent(false));
        break;

      case 'cloud_snapshot_taken':
        final filePath = event['filePath'] as String? ?? '';
        add(_NativeSnapshotTakenEvent(filePath));
        break;
    }
  }

  void _onNativePlaybackState(_NativePlaybackStateEvent event, Emitter<CloudPlaybackState> emit) {
    emit(state.copyWith(isPlaying: event.isPlaying, isPaused: event.isPaused, status: event.status));
  }

  void _onNativeDownloadProgress(_NativeDownloadProgressEvent event, Emitter<CloudPlaybackState> emit) {
    // 🔥 FIX: Reset progress to 0 when download finishes (success or fail)
    // This prevents stale progress value from causing UI issues on state rebuild
    final progress = event.isDownloading ? event.progress : 0;
    emit(
      state.copyWith(
        downloadProgress: progress,
        isDownloading: event.isDownloading,
        errorMessage: event.errorMessage,
      ),
    );
  }

  void _onNativeMuteChanged(_NativeMuteChangedEvent event, Emitter<CloudPlaybackState> emit) {
    emit(state.copyWith(isMuted: event.isMuted));
  }

  void _onNativeSpeedChanged(_NativeSpeedChangedEvent event, Emitter<CloudPlaybackState> emit) {
    emit(state.copyWith(currentSpeed: event.speed));
  }

  void _onNativeRecordState(_NativeRecordStateEvent event, Emitter<CloudPlaybackState> emit) {
    emit(state.copyWith(isRecording: event.isRecording));
  }

  void _onNativeSnapshotTaken(_NativeSnapshotTakenEvent event, Emitter<CloudPlaybackState> emit) {
    emit(state.copyWith(lastSnapshotPath: event.filePath));
  }

  Future<void> _onCheckCloudSupport(CheckCloudSupportEvent event, Emitter<CloudPlaybackState> emit) async {
    emit(state.copyWith(status: CloudPlaybackStatus.loading));
    try {
      final isSupported = await checkCloudSupport(event.deviceId);
      emit(state.copyWith(status: CloudPlaybackStatus.loaded, isSupported: isSupported));
    } catch (e) {
      emit(state.copyWith(status: CloudPlaybackStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> _onLoadCloudData(LoadCloudDataEvent event, Emitter<CloudPlaybackState> emit) async {
    emit(state.copyWith(status: CloudPlaybackStatus.loading));
    try {
      final cloudState = await loadCloudData(event.deviceId);
      emit(
        state.copyWith(
          status: CloudPlaybackStatus.loaded,
          cloudState: cloudState,
          cloudDays: cloudState.cloudDays,
          isSupported: cloudState.hasService,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: CloudPlaybackStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> _onReloadCloudDays(ReloadCloudDaysEvent event, Emitter<CloudPlaybackState> emit) async {
    try {
      final cloudDays = await reloadCloudDays(event.deviceId);
      emit(state.copyWith(cloudDays: cloudDays));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onLoadCloudTimeline(LoadCloudTimelineEvent event, Emitter<CloudPlaybackState> emit) async {
    // 🔥 FIX: Clear old data and reset state when loading new day
    emit(state.copyWith(
      isTimelineLoading: true,
      timePieces: [], // Clear old segments
      currentTimestamp: 0, // Reset position
    ));

    try {
      final timePieces = await getCloudTimeline(event.deviceId, event.dayTimestamp);
      emit(state.copyWith(isTimelineLoading: false, timePieces: timePieces));
    } catch (e) {
      emit(state.copyWith(isTimelineLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onLoadCloudTimeEvents(LoadCloudTimeEventsEvent event, Emitter<CloudPlaybackState> emit) async {
    // Time events might not need blocking UI, so we don't set global loading status
    try {
      final timeEvents = await getCloudTimeEvents(
        event.deviceId,
        event.dayTimestamp,
        offset: event.offset,
        limit: event.limit,
      );
      emit(state.copyWith(timeEvents: timeEvents));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onPlayCloudVideo(PlayCloudVideoEvent event, Emitter<CloudPlaybackState> emit) async {
    // ✅ Set isVideoReady=false until first tick arrives (like Local playback)
    emit(state.copyWith(status: CloudPlaybackStatus.loading, isVideoReady: false));
    try {
      await playCloudVideo(
        deviceId: event.deviceId,
        startTime: event.startTime,
        endTime: event.endTime,
        isEvent: event.isEvent,
      );
      // ✅ Don't set isVideoReady=true here - wait for first tick
      emit(state.copyWith(status: CloudPlaybackStatus.playing, isPlaying: true, isPaused: false));
    } catch (e) {
      emit(state.copyWith(status: CloudPlaybackStatus.error, isVideoReady: true, errorMessage: e.toString()));
    }
  }

  Future<void> _onPauseCloudVideo(PauseCloudVideoEvent event, Emitter<CloudPlaybackState> emit) async {
    try {
      await pauseCloudVideo(event.deviceId);
      emit(state.copyWith(status: CloudPlaybackStatus.paused, isPlaying: false, isPaused: true));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onResumeCloudVideo(ResumeCloudVideoEvent event, Emitter<CloudPlaybackState> emit) async {
    try {
      await resumeCloudVideo(event.deviceId);
      emit(state.copyWith(status: CloudPlaybackStatus.playing, isPlaying: true, isPaused: false));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onStopCloudVideo(StopCloudVideoEvent event, Emitter<CloudPlaybackState> emit) async {
    try {
      await stopCloudVideo(event.deviceId);
      emit(state.copyWith(status: CloudPlaybackStatus.stopped, isPlaying: false, isPaused: false));
    } catch (e) {
      // 🔥 FIX: Don't emit error when stop fails (common when no video is playing)
      // Just update state silently - this is expected behavior when changing days
      debugPrint('⚠️ [CloudPlayback] Stop video failed (ignored): $e');
      emit(state.copyWith(isPlaying: false, isPaused: false));
    }
  }

  /// Seek cloud video to a specific timestamp
  /// Cloud playback doesn't have native seek, so we stop and play from new position
  Future<void> _onSeekCloudVideo(SeekCloudVideoEvent event, Emitter<CloudPlaybackState> emit) async {
    // ✅ FIX: Set isVideoReady=false and show loading until video arrives
    final seekDate = DateTime.fromMillisecondsSinceEpoch(event.timestamp * 1000);
    final midnight = DateTime(seekDate.year, seekDate.month, seekDate.day);
    final newZeroClock = midnight.millisecondsSinceEpoch ~/ 1000;

    emit(state.copyWith(
      status: CloudPlaybackStatus.loading,
      isVideoReady: false, // ✅ Wait for first tick
      currentTimestamp: event.timestamp,
      zeroClock: newZeroClock,
    ));

    try {
      // Stop current playback first
      await stopCloudVideo(event.deviceId);

      // Play from new timestamp
      await playCloudVideo(
        deviceId: event.deviceId,
        startTime: event.timestamp,
        endTime: event.endTime,
        isEvent: false,
      );
      // ✅ Don't set isVideoReady=true here - wait for first tick
      emit(state.copyWith(status: CloudPlaybackStatus.playing, isPlaying: true, isPaused: false));
    } catch (e) {
      emit(state.copyWith(status: CloudPlaybackStatus.error, isVideoReady: true, errorMessage: e.toString()));
    }
  }

  Future<void> _onSetCloudMute(SetCloudMuteEvent event, Emitter<CloudPlaybackState> emit) async {
    try {
      await setCloudMute(event.deviceId, event.mute);
      emit(state.copyWith(isMuted: event.mute));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onSetCloudPlaybackSpeed(SetCloudPlaybackSpeedEvent event, Emitter<CloudPlaybackState> emit) async {
    try {
      await setCloudPlaybackSpeed(event.deviceId, event.speed);
      emit(state.copyWith(currentSpeed: event.speed));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onDownloadCloudVideo(DownloadCloudVideoEvent event, Emitter<CloudPlaybackState> emit) async {
    emit(state.copyWith(isDownloading: true, downloadProgress: 0));
    try {
      await downloadCloudVideo(
        deviceId: event.deviceId,
        startTime: event.startTime,
        duration: event.duration,
      );
    } catch (e) {
      emit(state.copyWith(isDownloading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onCancelCloudDownload(CancelCloudDownloadEvent event, Emitter<CloudPlaybackState> emit) async {
    try {
      await cancelCloudDownload(event.deviceId);
      emit(state.copyWith(isDownloading: false, downloadProgress: 0));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onDeleteCloudVideo(DeleteCloudVideoEvent event, Emitter<CloudPlaybackState> emit) async {
    try {
      await deleteCloudVideo(deviceId: event.deviceId, startTime: event.startTime, duration: event.duration);
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onStartCloudRecord(StartCloudRecordEvent event, Emitter<CloudPlaybackState> emit) async {
    try {
      await startCloudRecord(event.deviceId, filePath: event.filePath);
      emit(state.copyWith(isRecording: true));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onStopCloudRecord(StopCloudRecordEvent event, Emitter<CloudPlaybackState> emit) async {
    try {
      await stopCloudRecord(event.deviceId);
      emit(state.copyWith(isRecording: false));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onTakeCloudSnapshot(TakeCloudSnapshotEvent event, Emitter<CloudPlaybackState> emit) async {
    try {
      await takeCloudSnapshot(event.deviceId, filePath: event.filePath);
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  void _onUpdatePlaybackTime(UpdateCloudPlaybackTimeEvent event, Emitter<CloudPlaybackState> emit) {
    // ✅ Set isVideoReady=true on first tick (like Local's first_frame_rendered)
    emit(state.copyWith(
      currentTimestamp: event.timestamp,
      zeroClock: event.zeroClock,
      isVideoReady: event.isFirstTick ? true : state.isVideoReady,
    ));
  }

  Future<void> _onDestroyCloudPlayback(DestroyCloudPlaybackEvent event, Emitter<CloudPlaybackState> emit) async {
    try {
      await destroyCloudPlayback(event.deviceId);
      emit(const CloudPlaybackState());
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  @override
  Future<void> close() {
    _eventSubscription?.cancel();
    return super.close();
  }
}
