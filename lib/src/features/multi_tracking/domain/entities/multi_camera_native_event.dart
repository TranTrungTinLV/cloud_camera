import 'package:camera_app/src/features/videos/domain/entities/camera_stream_state.dart';
import 'package:equatable/equatable.dart';

enum MultiCameraNativeEventType {
  connected,
  disconnected,
  previewStarted,
  previewStopped,
  loadingProgress,
  error,
  resolutionChanged,
  limitReached,
  // ✅ Control events - không ảnh hưởng đến CameraStreamState
  talkStarted,
  talkStopped,
  recordingStarted,
  recordingStopped,
  thumbnailSaved,
  ignored, // Các event không cần xử lý
}

class MultiCameraNativeEvent extends Equatable {
  const MultiCameraNativeEvent({
    required this.type,
    required this.deviceId,
    this.progress,
    this.errorCode,
    this.stepCode,
    this.width,
    this.height,
    this.stateOverride,
  });

  final MultiCameraNativeEventType type;
  final String deviceId;
  final int? progress;
  final int? errorCode;
  final int? stepCode;
  final int? width;
  final int? height;
  final CameraStreamState? stateOverride;

  factory MultiCameraNativeEvent.fromMap(Map<String, dynamic> map) {
    final event = map['event'] as String? ?? '';
    final deviceId = map['deviceId'] as String? ?? '';

    switch (event) {
      case 'connected':
        // ✅ FIX: connected nghĩa là đã kết nối xong, không set stateOverride
        // Đợi previewStarted để chuyển sang streaming
        return MultiCameraNativeEvent(
          type: MultiCameraNativeEventType.connected,
          deviceId: deviceId,
        );
      case 'disconnected':
        return MultiCameraNativeEvent(
          type: MultiCameraNativeEventType.disconnected,
          deviceId: deviceId,
          stateOverride: CameraStreamState.idle,
        );
      case 'previewStarted':
        return MultiCameraNativeEvent(
          type: MultiCameraNativeEventType.previewStarted,
          deviceId: deviceId,
          stateOverride: CameraStreamState.streaming,
        );
      case 'previewStopped':
        return MultiCameraNativeEvent(
          type: MultiCameraNativeEventType.previewStopped,
          deviceId: deviceId,
          stateOverride: CameraStreamState.idle,
        );
      case 'loadingProgress':
        return MultiCameraNativeEvent(
          type: MultiCameraNativeEventType.loadingProgress,
          deviceId: deviceId,
          progress: map['progress'] as int?,
          stateOverride: CameraStreamState.loading,
        );
      case 'error':
        return MultiCameraNativeEvent(
          type: MultiCameraNativeEventType.error,
          deviceId: deviceId,
          errorCode: (map['errorCode'] ?? map['code']) as int?,
          stepCode: (map['stepCode'] ?? map['step']) as int?,
          stateOverride: CameraStreamState.error,
        );
      case 'resolutionChanged':
        return MultiCameraNativeEvent(
          type: MultiCameraNativeEventType.resolutionChanged,
          deviceId: deviceId,
          width: map['width'] as int?,
          height: map['height'] as int?,
        );
      case 'previewLimit':
        return MultiCameraNativeEvent(type: MultiCameraNativeEventType.limitReached, deviceId: deviceId);
      
      // ✅ Control events - không ảnh hưởng đến CameraStreamState
      case 'talkStarted':
        return MultiCameraNativeEvent(type: MultiCameraNativeEventType.talkStarted, deviceId: deviceId);
      case 'talkStopped':
        return MultiCameraNativeEvent(type: MultiCameraNativeEventType.talkStopped, deviceId: deviceId);
      case 'recordingStarted':
        return MultiCameraNativeEvent(type: MultiCameraNativeEventType.recordingStarted, deviceId: deviceId);
      case 'recordingStopped':
        return MultiCameraNativeEvent(
          type: MultiCameraNativeEventType.recordingStopped,
          deviceId: deviceId,
        );
      case 'thumbnail_saved':
        return MultiCameraNativeEvent(type: MultiCameraNativeEventType.thumbnailSaved, deviceId: deviceId);
      
      default:
        // ✅ FIX: Không parse unknown events thành error
        // Chỉ log và ignore để không ảnh hưởng đến CameraStreamState
        // ignore: avoid_print
        print('⚠️ [MultiCameraNativeEvent] Unknown event: $event for $deviceId');
        return MultiCameraNativeEvent(type: MultiCameraNativeEventType.ignored, deviceId: deviceId);
    }
  }

  @override
  List<Object?> get props => [type, deviceId, progress, errorCode, stepCode, width, height, stateOverride];
}
