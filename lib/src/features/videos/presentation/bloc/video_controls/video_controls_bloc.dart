// lib/src/features/videos/presentation/bloc/unified_video_controls/unified_video_controls_bloc.dart

import 'dart:async';

import 'package:camera_app/src/features/multi_tracking/domain/usecases/multi_camera/disconnect_all_cameras_usecase.dart';
import 'package:camera_app/src/features/videos/data/datasources/mock_video_datasource.dart';
import 'package:camera_app/src/features/videos/domain/entities/multi_view_entities.dart';
import 'package:camera_app/src/features/videos/domain/entities/video_control.dart';
import 'package:camera_app/src/features/videos/domain/usecases/video_controls/close_stream_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/video_controls/get_current_state_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/video_controls/get_quality_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/video_controls/open_stream_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/video_controls/set_quality_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/video_controls/take_screenshot_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/video_controls/toggle_recording_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/video_controls/toggle_talk_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/video_controls/toggle_voice_usecase.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'video_controls_event.dart';
import 'video_controls_state.dart';

class VideoControlsUseCases {
  final OpenStreamUseCase openStream;
  final CloseStreamUseCase closeStream;
  final SetQualityUseCase setVideoQuality;
  final GetQualityUseCase getVideoQuality;

  final ToggleVoiceUseCase toggleVoice;
  final ToggleRecordingUseCase toggleRecording;
  final ToggleTalkUseCase toggleTalk;
  final TakeScreenshotUseCase takeScreenshot;
  final GetCurrentStateUseCase getCurrentState;
  final VideoDataSource videoDataSource; // For multi-view support
  final DisconnectAllCamerasUseCase disconnectAll;

  VideoControlsUseCases({
    required this.openStream,
    required this.closeStream,
    required this.setVideoQuality,
    required this.toggleVoice,
    required this.toggleRecording,
    required this.toggleTalk,
    required this.takeScreenshot,
    required this.getCurrentState,
    required this.getVideoQuality,
    required this.videoDataSource,
    required this.disconnectAll,
  });
}

class VideoControlsBloc extends Bloc<VideoControlsEvent, VideoControlsState> {
  final VideoControlsUseCases _useCases;

  /// Expose useCases để có thể gọi trực tiếp từ bên ngoài
  VideoControlsUseCases get useCases => _useCases;

  VideoControlsBloc(this._useCases) : super(VideoControlsState.initial()) {
    on<ResetUnifiedControlsEvent>(_onReset);
    on<ResetSuccessStateEvent>(_onResetSuccessState);
    on<OpenVideoStreamEvent>(_onOpenVideoStream);
    on<CloseVideoStreamEvent>(_onCloseVideoStream);
    on<SetVideoQualityEvent>(_onSetVideoQuality);
    on<FetchVideoQualityEvent>(_onFetchVideoQuality);
    on<ToggleVoiceEvent>(_onToggleVoice);
    on<ToggleRecordingEvent>(_onToggleRecording);
    on<ToggleTalkEvent>(_onToggleTalk);
    on<TakeScreenshotEvent>(_onTakeScreenshot);
    on<InitializeUnifiedControlsEvent>(_onInitializeUnifiedControls);
    on<ClearScreenshotPreviewEvent>(_onClearScreenshotPreview);
    on<VideoStreamErrorEvent>((event, emit) {
      emit(
        state.copyWith(
          streamError: event.message,
          isStreamLoading: false,
          videoStream: null,
          isFirstFrameRendered: false,
        ),
      );
    });
    on<FirstFrameRenderedEvent>((event, emit) {
      emit(state.copyWith(isFirstFrameRendered: true, isReconnecting: false));
    });

    // 🔥 AUTO-RECONNECT handlers
    on<LiveReconnectingEvent>((event, emit) {
      emit(state.copyWith(
        isReconnecting: true,
        reconnectMessage: '${event.reason} (${event.attempt}/${event.maxAttempts})',
        reconnectAttempt: event.attempt,
        isFirstFrameRendered: false,
      ));
    });

    on<LiveReconnectedEvent>((event, emit) {
      emit(state.copyWith(
        isReconnecting: false,
        reconnectMessage: null,
        reconnectAttempt: 0,
      ));
    });

    on<LiveConnectionFailedEvent>((event, emit) {
      emit(state.copyWith(
        isReconnecting: false,
        reconnectMessage: null,
        reconnectAttempt: 0,
        streamError: event.message,
      ));
    });

    // Multi-view events
    on<CheckMultiViewSupportEvent>(_onCheckMultiViewSupport);
    on<EnableMultiViewEvent>(_onEnableMultiView);
    on<SwapVideoStreamsEvent>(_onSwapVideoStreams);
    on<UpdatePipPositionEvent>(_onUpdatePipPosition);
    on<DisconnectAllEvent>(_onDisconnectAll);
  }

  Future<void> _onReset(ResetUnifiedControlsEvent event, Emitter<VideoControlsState> emit) async {
    emit(VideoControlsState.initial());
  }

  Future<void> _onResetSuccessState(ResetSuccessStateEvent event, Emitter<VideoControlsState> emit) async {
    emit(
      state.copyWith(
        recordSuccess: false,
        toggleVoiceSuccess: false,
        toggleTalkSuccess: false,
        screenshotSuccess: false,
        screenshotPath: null,
      ),
    );
  }

  // Video stream event handlers
  Future<void> _onOpenVideoStream(OpenVideoStreamEvent event, Emitter<VideoControlsState> emit) async {
    emit(state.copyWith(isStreamLoading: true, streamError: null, isFirstFrameRendered: false));
    try {
      final videoStream = await _useCases.openStream(event.devId);
      emit(state.copyWith(videoStream: videoStream, isStreamLoading: false));
      // Note: isFirstFrameRendered will be set to true when we receive FirstFrameRenderedEvent from native
    } catch (e) {
      debugPrint('Error opening stream: ${e.toString()}');
      emit(
        state.copyWith(
          isStreamLoading: false,
          streamError: 'video_stream_open_error',
          isFirstFrameRendered: false,
        ),
      );
    }
  }

  Future<void> _onCloseVideoStream(CloseVideoStreamEvent event, Emitter<VideoControlsState> emit) async {
    emit(state.copyWith(isStreamLoading: true, streamError: null));
    try {
      await _useCases.closeStream();
      emit(state.copyWith(videoStream: null, isStreamLoading: false, isFirstFrameRendered: false));
    } catch (e) {
      debugPrint('Error closing stream: ${e.toString()}');
      emit(
        state.copyWith(
          isStreamLoading: false,
          streamError: 'video_stream_close_error',
          isFirstFrameRendered: false,
        ),
      );
    }
  }

  // Video control event handlers
  Future<void> _onToggleVoice(ToggleVoiceEvent event, Emitter<VideoControlsState> emit) async {
    emit(state.copyWith(isControlLoading: true, controlError: null));
    try {
      final videoControl = await _useCases.toggleVoice(event.deviceId, event.enable);
      // Giữ nguyên các trạng thái khác và chỉ cập nhật voice
      final updatedVideoControl = state.videoControl?.copyWith(isVoiceOn: videoControl.isVoiceOn) ?? videoControl;
      emit(state.copyWith(videoControl: updatedVideoControl, isControlLoading: false, toggleVoiceSuccess: true));
      await Future.delayed(const Duration(milliseconds: 500));
      if (!emit.isDone && !isClosed) {
        emit(state.copyWith(toggleVoiceSuccess: false));
      }
    } catch (e) {
      debugPrint('Error toggling voice: ${e.toString()}');
      emit(state.copyWith(isControlLoading: false, controlError: 'video_toggle_voice_error'));
    }
  }

  Future<void> _onToggleRecording(ToggleRecordingEvent e, Emitter<VideoControlsState> emit) async {
    emit(state.copyWith(isControlLoading: true, controlError: null));
    try {
      final vc = await _useCases.toggleRecording(e.deviceId, e.enable);
      final updated =
          state.videoControl?.copyWith(
            isRecording: vc.isRecording,
            recordingPath: vc.recordingPath,
            recordingStartTime: vc.recordingStartTime,
          ) ??
          vc;

      emit(state.copyWith(videoControl: updated, isControlLoading: false, recordSuccess: true));
      await Future.delayed(const Duration(milliseconds: 500));
      if (!emit.isDone && !isClosed) {
        emit(state.copyWith(recordSuccess: false));
      }
    } catch (err) {
      debugPrint('Không ghi hình: ${err.toString()}');
      final msg = err.toString();
      // ✅ Nếu đang STOP mà native trả -30011/-30012 → coi như đã dừng
      if (e.enable == false && (msg.contains('-30011') || msg.contains('-30012'))) {
        final updated = (state.videoControl ?? const VideoControl()).copyWith(
          isRecording: false,
          recordingPath: null,
          recordingStartTime: null,
        );
        emit(state.copyWith(videoControl: updated, isControlLoading: false, recordSuccess: true));
        await Future.delayed(const Duration(milliseconds: 500));
        if (!emit.isDone && !isClosed) {
          emit(state.copyWith(recordSuccess: false));
        }
        return;
      }
      emit(state.copyWith(isControlLoading: false, controlError: 'video_recording_error'));
    }
  }

  Future<void> _onToggleTalk(ToggleTalkEvent event, Emitter<VideoControlsState> emit) async {
    debugPrint('Gọi micros');
    emit(state.copyWith(isControlLoading: true, controlError: null));
    try {
      final videoControl = await _useCases.toggleTalk(event.deviceId, event.enable);
      // Giữ nguyên các trạng thái khác và chỉ cập nhật talk
      final updatedVideoControl = state.videoControl?.copyWith(isTalkOn: videoControl.isTalkOn) ?? videoControl;
      emit(state.copyWith(videoControl: updatedVideoControl, isControlLoading: false, toggleTalkSuccess: true));

      // ✅ FIX: Await Future.delayed và check emit.isDone
      await Future.delayed(const Duration(milliseconds: 500));
      if (!emit.isDone && !isClosed) {
        emit(state.copyWith(toggleTalkSuccess: false));
      }
    } catch (e) {
      debugPrint('Error toggling talk: ${e.toString()}');
      emit(state.copyWith(isControlLoading: false, controlError: 'video_toggle_talk_error'));
    }
  }

  Future<void> _onTakeScreenshot(TakeScreenshotEvent event, Emitter<VideoControlsState> emit) async {
    emit(state.copyWith(isControlLoading: true, controlError: null));
    try {
      final videoControl = await _useCases.takeScreenshot(event.deviceId, event.channel, event.isFavorite);

      emit(
        state.copyWith(
          videoControl: videoControl,
          isControlLoading: false,
          screenshotSuccess: true,
          screenshotPath: videoControl.screenshotPath,
        ),
      );
    } catch (e) {
      debugPrint('Error taking screenshot: ${e.toString()}');
      emit(state.copyWith(isControlLoading: false, controlError: 'video_screenshot_error'));
    }
  }

  Future<void> _onFetchVideoQuality(FetchVideoQualityEvent event, Emitter<VideoControlsState> emit) async {
    try {
      final q = await _useCases.getVideoQuality(event.deviceId);

      // 🎞️ Also fetch supported qualities from native API
      List<int> supportedQualities = [2, 4]; // Default SD + HD
      try {
        const channel = MethodChannel('tuya_audio_talk_control');
        final result = await channel.invokeMethod('getSupportedQualities', {'devId': event.deviceId});
        supportedQualities = (result['supportedQualities'] as List?)?.cast<int>() ?? [2, 4];
        debugPrint('🎞️ Supported qualities fetched: $supportedQualities');
      } catch (e) {
        debugPrint('⚠️ Error fetching supported qualities: $e, using defaults');
      }

      // update vào state.videoControl và field videoQuality
      final updatedControl =
          state.videoControl?.copyWith(quality: q) ??
          VideoControl(
            isStreamActive: false,
            streamType: 0,
            quality: q,
            isVoiceOn: false,
            isTalkOn: false,
            volumeLevel: 50,
            isRecording: false,
            isPlaybackMode: false,
          );

      emit(state.copyWith(
        videoControl: updatedControl,
        videoQuality: q,
        supportedQualities: supportedQualities,
      ));
    } catch (e) {
      debugPrint('Error fetching video quality: ${e.toString()}');
      emit(state.copyWith(controlError: 'video_fetch_quality_error'));
    }
  }

  Future<void> _onClearScreenshotPreview(ClearScreenshotPreviewEvent event, Emitter<VideoControlsState> emit) async {
    emit(state.copyWith(screenshotSuccess: false, screenshotPath: null));
  }

  Future<void> _onSetVideoQuality(SetVideoQualityEvent event, Emitter<VideoControlsState> emit) async {
    emit(state.copyWith(isControlLoading: true, controlError: null));
    try {
      // Gọi usecase đổi chất lượng video
      final videoControl = await _useCases.setVideoQuality(event.deviceId, event.quality);
      // Giữ nguyên các trạng thái khác và chỉ cập nhật quality
      final updatedVideoControl = state.videoControl?.copyWith(quality: videoControl.quality) ?? videoControl;
      emit(
        state.copyWith(videoControl: updatedVideoControl, isControlLoading: false, videoQuality: videoControl.quality),
      );
    } catch (e) {
      debugPrint('Error setting video quality: ${e.toString()}');
      emit(state.copyWith(isControlLoading: false, controlError: 'video_set_quality_error'));
    }
  }

  Future<void> _onInitializeUnifiedControls(
    InitializeUnifiedControlsEvent event,
    Emitter<VideoControlsState> emit,
  ) async {
    try {
      // Lấy trạng thái hiện tại từ device
      final currentVideoControl = await _useCases.getCurrentState(event.deviceId);
      emit(
        state.copyWith(
          deviceId: event.deviceId,
          videoControl: currentVideoControl,
          videoQuality: currentVideoControl.quality,
        ),
      );
    } catch (e) {
      // Nếu không lấy được trạng thái hiện tại, khởi tạo mặc định
      final initialVideoControl = VideoControl(
        isStreamActive: false,
        streamType: 0,
        quality: 1,
        isVoiceOn: false,
        isTalkOn: false,
        volumeLevel: 50,
        isRecording: false,
        isPlaybackMode: false,
      );
      emit(state.copyWith(deviceId: event.deviceId, videoControl: initialVideoControl, videoQuality: 1));
    }
  }

  // Multi-view event handlers
  Future<void> _onCheckMultiViewSupport(
    CheckMultiViewSupportEvent event,
    Emitter<VideoControlsState> emit,
  ) async {
    try {
      final isSupported = await _useCases.videoDataSource.checkMultiViewSupport(event.deviceId);

      emit(
        state.copyWith(
          multiViewState: state.multiViewState.copyWith(isSupported: isSupported),
        ),
      );

      debugPrint('🎥 Multi-view support checked: $isSupported');
    } catch (e) {
      debugPrint('❌ Failed to check multi-view support: $e');
      emit(
        state.copyWith(
          multiViewState: state.multiViewState.copyWith(isSupported: false),
        ),
      );
    }
  }

  Future<void> _onEnableMultiView(
    EnableMultiViewEvent event,
    Emitter<VideoControlsState> emit,
  ) async {
    emit(
      state.copyWith(
        multiViewState: state.multiViewState.copyWith(isEnabled: event.enable),
      ),
    );

    debugPrint('🎥 Multi-view ${event.enable ? "enabled" : "disabled"}');
  }

  Future<void> _onSwapVideoStreams(
    SwapVideoStreamsEvent event,
    Emitter<VideoControlsState> emit,
  ) async {
    try {
      final success = await _useCases.videoDataSource.swapVideoStreams();

      if (success) {
        // Swap indices in state
        final currentPrimary = state.multiViewState.primaryCameraIndex;
        final currentSecondary = state.multiViewState.secondaryCameraIndex;

        emit(
          state.copyWith(
            multiViewState: state.multiViewState.copyWith(
              primaryCameraIndex: currentSecondary,
              secondaryCameraIndex: currentPrimary,
            ),
          ),
        );

        debugPrint('✅ Video streams swapped: primary=$currentSecondary, secondary=$currentPrimary');
      } else {
        debugPrint('❌ Failed to swap video streams');
      }
    } catch (e) {
      debugPrint('❌ Error swapping video streams: $e');
    }
  }

  Future<void> _onUpdatePipPosition(
    UpdatePipPositionEvent event,
    Emitter<VideoControlsState> emit,
  ) async {
    // Find closest snap position
    final offset = Offset(event.dx, event.dy);
    final snapPosition = PipPositionExtension.fromOffset(offset);

    emit(
      state.copyWith(
        multiViewState: state.multiViewState.copyWith(pipPosition: snapPosition),
      ),
    );

    debugPrint('📍 PIP position updated: $snapPosition');
  }

  Future<void> _onDisconnectAll(
    DisconnectAllEvent event,
    Emitter<VideoControlsState> emit,
  ) async {
    try {
      debugPrint('🛑 [VideoControls] Disconnecting all cameras...');
      await _useCases.disconnectAll();
      emit(state.copyWith(videoStream: null, isStreamLoading: false, isFirstFrameRendered: false));
    } catch (e) {
      debugPrint('❌ Error disconnecting all cameras: $e');
    }
  }
}
