import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:equatable/equatable.dart';

abstract class TuyaCameraState extends Equatable {
  const TuyaCameraState();

  @override
  List<Object?> get props => [];
}

class TuyaCameraInitial extends TuyaCameraState {}

class TuyaCameraLoading extends TuyaCameraState {}

class TuyaCameraLoaded extends TuyaCameraState {
  final List<TuyaCameraModel> devices;
  final TuyaCameraModel? selectedDevice;

  const TuyaCameraLoaded({this.devices = const [], this.selectedDevice});

  @override
  List<Object?> get props => [devices, selectedDevice];

  TuyaCameraLoaded copyWith({List<TuyaCameraModel>? devices, TuyaCameraModel? selectedDevice}) {
    return TuyaCameraLoaded(devices: devices ?? this.devices, selectedDevice: selectedDevice ?? this.selectedDevice);
  }
}

class TuyaCameraError extends TuyaCameraState {
  final String message;

  const TuyaCameraError(this.message);

  @override
  List<Object?> get props => [message];
}

class DeviceByIdLoading extends TuyaCameraState {}

class DeviceByIdLoaded extends TuyaCameraState {
  final TuyaCameraModel device;

  const DeviceByIdLoaded(this.device);

  @override
  List<Object?> get props => [device];
}

class DeviceByIdNotFound extends TuyaCameraState {
  final String devId;

  const DeviceByIdNotFound(this.devId);

  @override
  List<Object?> get props => [devId];
}

class DeviceUpdated extends TuyaCameraState {
  final TuyaCameraModel device;

  const DeviceUpdated(this.device);

  @override
  List<Object?> get props => [device];
}

class DeviceDeleted extends TuyaCameraState {
  final String devId;

  const DeviceDeleted(this.devId);

  @override
  List<Object?> get props => [devId];
}

class TuyaCameraDpSetSuccess extends TuyaCameraState {}

class TuyaCameraJsonSetSuccess extends TuyaCameraState {}

// ==================== THUMBNAIL STATES ====================

class ThumbnailPathReceived extends TuyaCameraState {
  final String thumbnailPath;

  const ThumbnailPathReceived(this.thumbnailPath);

  @override
  List<Object?> get props => [thumbnailPath];
}

class TuyaCacheCleared extends TuyaCameraState {}

class CameraThumbnailUpdated extends TuyaCameraState {
  final List<TuyaCameraModel> cameras;
  final String updatedDeviceId;

  const CameraThumbnailUpdated(this.cameras, this.updatedDeviceId);

  @override
  List<Object> get props => [cameras, updatedDeviceId];
}

// ==================== HOME ID STATES ====================

/// 🆕 State khi đang lấy homeId
class GettingCurrentHomeId extends TuyaCameraState {}

/// 🆕 State khi lấy được homeId thành công
class CurrentHomeIdLoaded extends TuyaCameraState {
  final int homeId;

  const CurrentHomeIdLoaded(this.homeId);

  @override
  List<Object?> get props => [homeId];
}

/// 🆕 State khi không tìm thấy homeId
class NoHomeFound extends TuyaCameraState {}

/// 🆕 State khi lỗi lấy homeId
class GetCurrentHomeIdError extends TuyaCameraState {
  final String message;

  const GetCurrentHomeIdError(this.message);

  @override
  List<Object?> get props => [message];
}

// =========== Motion Sensivity

class MotionSensLoading extends TuyaCameraState {}

class MotionSensLoaded extends TuyaCameraState {
  final int level; // 0..2
  const MotionSensLoaded(this.level);
}

class MotionSensError extends TuyaCameraState {
  final String message;
  const MotionSensError(this.message);
}

class DpJsonLoading extends TuyaCameraState {}

class DpJsonValueLoaded extends TuyaCameraState {
  final String value;
  final String dpCode; // ✅ Thêm dpCode để phân biệt response

  const DpJsonValueLoaded(this.value, this.dpCode);

  @override
  List<Object?> get props => [value, dpCode];
}

class DpJsonValueNotFound extends TuyaCameraState {}

// ==================== WIFI SIGNAL STRENGTH STATES ====================

/// State khi đang lấy cường độ tín hiệu WiFi
class WifiSignalStrengthLoading extends TuyaCameraState {
  final String deviceId;

  const WifiSignalStrengthLoading(this.deviceId);

  @override
  List<Object?> get props => [deviceId];
}

/// State khi lấy được cường độ tín hiệu WiFi thành công
class WifiSignalStrengthLoaded extends TuyaCameraState {
  final String deviceId;
  final String signalStrength; // "-56"
  final String? ssid; // "MyWifi" | "Unknown" | null
  const WifiSignalStrengthLoaded({required this.deviceId, required this.signalStrength, this.ssid});
}

/// State khi lỗi lấy cường độ tín hiệu WiFi
class WifiSignalStrengthError extends TuyaCameraState {
  final String deviceId;
  final String message;

  const WifiSignalStrengthError({required this.deviceId, required this.message});

  @override
  List<Object?> get props => [deviceId, message];
}

//! ==== Group States ====
class GroupCreating extends TuyaCameraState {}

class GroupCreated extends TuyaCameraState {
  final Map<String, dynamic> groupInfo;
  const GroupCreated(this.groupInfo);
}

class GroupUpdating extends TuyaCameraState {}

class GroupUpdated extends TuyaCameraState {}

class GroupError extends TuyaCameraState {
  final String message;
  const GroupError(this.message);
}

class GroupOperationInProgress extends TuyaCameraState {}

class GroupOperationSuccess extends TuyaCameraState {
  final Map<String, dynamic> groupInfo;

  const GroupOperationSuccess(this.groupInfo);
}

class GroupOperationFailure extends TuyaCameraState {
  final String message;

  const GroupOperationFailure(this.message);
}

//! ==== BizBundle States ====
class GroupBizOperationInProgress extends TuyaCameraState {}

class GroupBizOperationSuccess extends TuyaCameraState {
  final Map<String, dynamic> result;
  const GroupBizOperationSuccess(this.result);
}

class GroupBizOperationFailure extends TuyaCameraState {
  final String message;
  const GroupBizOperationFailure(this.message);
}
