import 'dart:typed_data';

import 'package:camera_app/src/core/utils/map_speed_to_text.dart';
import 'package:camera_app/src/features/playback/domain/entities/playback_control.dart';
import 'package:camera_app/src/features/playback/domain/entities/playback_entity.dart';
import 'package:camera_app/src/features/playback/domain/usecases/audio_record_playback_usecase.dart';
import 'package:camera_app/src/features/playback/domain/usecases/available_day_usecase.dart';
import 'package:camera_app/src/features/playback/domain/usecases/close_playback_usecase.dart';
import 'package:camera_app/src/features/playback/domain/usecases/get_support_speed_change.dart';
import 'package:camera_app/src/features/playback/domain/usecases/pause_playback_usecase.dart';
import 'package:camera_app/src/features/playback/domain/usecases/resume_playback_usecase.dart';
import 'package:camera_app/src/features/playback/domain/usecases/seek_playback_usecase.dart';
import 'package:camera_app/src/features/playback/domain/usecases/set_playback_speed.dart';
import 'package:camera_app/src/features/playback/presentation/services/playback_audio_controller.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'playback_event.dart';
part 'playback_state.dart';

class PlaybackBloc extends Bloc<PlaybackEvent, PlaybackState> {
  final SeekPlayback seek;
  final SetPlaybackSpeed speed;
  final ClosePlaybackUseCase closePlayback;
  final ToggleAudioPlaybackUseCase getAudioRecordPlayback;

  final PausePlaybackUseCase pausePlayback;
  final ResumePlaybackUseCase resumePlayback;
  final GetAvailableDaysUseCase getAvailableDays;
  final GetSupportedSpeedsUseCase getSupportedSpeeds;

  // Audio controller for clean architecture
  final PlaybackAudioController _audioController = PlaybackAudioController();

  // 🔥 Track P2P connection status
  PlaybackP2PStatus _p2pStatus = PlaybackP2PStatus.disconnected;
  PlaybackP2PStatus get p2pStatus => _p2pStatus;

  PlaybackBloc({
    required this.seek,
    required this.speed,
    required this.closePlayback,
    required this.getAudioRecordPlayback,
    required this.getSupportedSpeeds,
    required this.pausePlayback,
    required this.resumePlayback,
    required this.getAvailableDays,
  }) : super(PlaybackInitial()) {
    on<SeekPlaybackEvent>(_onSeekPlaybackEvent);

    on<ClosePlaybackEvent>(_onClosePlaybackEvent);

    on<ToggleAudioPlaybackEvent>(_onToggleAudioPlaybackEvent);

    on<PausePlaybackEvent>(_onPauseResumeEvent);

    on<LoadSupportedSpeedsEvent>((event, emit) async {
      final speeds = await getSupportedSpeeds(event.devId);
      emit(SupportedSpeedsLoaded(speeds, mapSpeedToText(speeds.first)));
    });

    on<SetSpeedEvent>((event, emit) async {
      await speed(event.did, event.speed);
      emit(PlaybackSpeedChanged(mapSpeedToText(event.speed)));
    });

    // 🔥 Handle P2P status updates
    on<UpdateP2PStatusEvent>((event, emit) {
      _p2pStatus = event.status;
      emit(PlaybackP2PStatusChanged(event.status, deviceId: event.deviceId));
    });

    // 🔥 Handle seek completion notification
    on<NotifySeekCompletedEvent>((event, emit) {
      emit(PlaybackSeekCompleted(event.timestamp));
    });

    on<PlaybackFailureEvent>((event, emit) {
      emit(PlaybackError("playback_error", errorCode: event.errorCode));
    });

    on<ResetPlaybackStateEvent>((event, emit) {
      emit(PlaybackInitial());
    });

    // // Handle SetMute event for clean audio control
    // on<SetMuteEvent>((event, emit) async {
    //   try {
    //     await _audioController.setMute(event.deviceId, event.mute);
    //     emit(MuteStatusChanged(
    //       isMuted: event.mute,
    //       message: event.mute ? "Đã tắt tiếng" : "Đã bật âm thanh",
    //     ));
    //   } catch (e) {
    //     emit(PlaybackError("Lỗi thay đổi âm thanh: $e"));
    //   }
    // });
  }

  Future<void> _onSeekPlaybackEvent(SeekPlaybackEvent e, Emitter<PlaybackState> emit) async {
    await seek(e.did, e.seekTime);
    final currentState = state;
    if (currentState is PlaybackLoaded) {
      emit(PlaybackLoaded(currentState.items, isPlaying: currentState.isPlaying, isPaused: currentState.isPaused));
    }
  }

  Future<void> _onClosePlaybackEvent(ClosePlaybackEvent e, Emitter<PlaybackState> emit) async {
    await closePlayback(e.did, e.channel);
    final currentState = state;
    if (currentState is PlaybackLoaded) {
      emit(PlaybackLoaded(currentState.items, isPaused: true));
    }
  }

  Future<void> _onToggleAudioPlaybackEvent(ToggleAudioPlaybackEvent event, Emitter<PlaybackState> emit) async {
    await getAudioRecordPlayback(
      did: event.did,
      channel: event.channel,
      isPlayControl: event.isPlayControl,
      mute: event.mute,
    );
    final currentState = state;
    if (currentState is PlaybackLoaded) {
      emit(ToggleAudioPlayBackSuccess(msg: event.isPlayControl ? "playback_audio_enabled" : "playback_audio_disabled"));
      emit(PlaybackLoaded(currentState.items, isPlaying: currentState.isPlaying, isPaused: currentState.isPaused));
    }
  }

  Future<void> _onPauseResumeEvent(PausePlaybackEvent event, Emitter<PlaybackState> emit) async {
    if (event.pause) {
      await pausePlayback(event.did);
    } else {
      await resumePlayback(event.did);
    }
    final current = state;
    if (current is PlaybackLoaded) {
      emit(PlaybackLoaded(current.items, isPaused: event.pause, isPlaying: !event.pause));
    }
  }
}
