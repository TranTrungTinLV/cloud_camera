part of 'multi_camera_bloc.dart';

/// Base event
sealed class MultiCameraEvent extends Equatable {
  const MultiCameraEvent();

  @override
  List<Object?> get props => [];
}

/// Initialize with devices
final class InitializeMultiCameraEvent extends MultiCameraEvent {
  final List<TuyaCameraModel> devices;
  final int maxSelection;

  const InitializeMultiCameraEvent({
    required this.devices,
    this.maxSelection = 9,
  });

  @override
  List<Object?> get props => [devices, maxSelection];
}

/// Select cameras
final class SelectCamerasEvent extends MultiCameraEvent {
  final List<String> deviceIds;

  const SelectCamerasEvent(this.deviceIds);

  @override
  List<Object?> get props => [deviceIds];
}

/// Select single camera (for PTZ, etc)
final class SelectCameraEvent extends MultiCameraEvent {
  final int? index;

  const SelectCameraEvent(this.index);

  @override
  List<Object?> get props => [index];
}

/// Toggle fullscreen
final class ToggleFullscreenEvent extends MultiCameraEvent {
  final bool enable;
  final int? cameraIndex;

  const ToggleFullscreenEvent({required this.enable, this.cameraIndex});

  @override
  List<Object?> get props => [enable, cameraIndex];
}

/// Control actions
final class CameraControlActionEvent extends MultiCameraEvent {
  final MultiCameraAction action;

  const CameraControlActionEvent(this.action);

  @override
  List<Object?> get props => [action];
}

/// Change resolution
final class ChangeResolutionEvent extends MultiCameraEvent {
  final String resolution;

  const ChangeResolutionEvent(this.resolution);

  @override
  List<Object?> get props => [resolution];
}

/// Update camera state
final class UpdateCameraStateEvent extends MultiCameraEvent {
  final String deviceId;
  final CameraStreamState state;
  final int? progress;

  const UpdateCameraStateEvent({
    required this.deviceId,
    required this.state,
    this.progress,
  });

  @override
  List<Object?> get props => [deviceId, state, progress];
}

/// Handle native event
final class HandleNativeEventEvent extends MultiCameraEvent {
  final MultiCameraNativeEvent event;

  const HandleNativeEventEvent(this.event);

  @override
  List<Object?> get props => [event];
}

/// Camera viewport visibility
final class CameraVisibilityChangedEvent extends MultiCameraEvent {
  final String deviceId;
  final bool isVisible;

  const CameraVisibilityChangedEvent({
    required this.deviceId,
    required this.isVisible,
  });

  @override
  List<Object?> get props => [deviceId, isVisible];
}

/// Retry a failed camera
final class RetryCameraEvent extends MultiCameraEvent {
  final String deviceId;

  const RetryCameraEvent(this.deviceId);

  @override
  List<Object?> get props => [deviceId];
}

/// 🆕 Cache snapshot for scroll optimization
final class CacheSnapshotEvent extends MultiCameraEvent {
  final String deviceId;
  final Uint8List snapshot;

  const CacheSnapshotEvent({required this.deviceId, required this.snapshot});

  @override
  List<Object?> get props => [deviceId, snapshot];
}
