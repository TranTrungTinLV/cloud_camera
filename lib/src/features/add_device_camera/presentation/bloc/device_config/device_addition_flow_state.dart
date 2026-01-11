/// -------------------------------------------------------------------------
/// 📁 device_addition_flow_state.dart
///
/// ✅ Mục đích:
/// Định nghĩa các states cho luồng thêm thiết bị.
/// Bao gồm: initial, loading, success, error và các trạng thái trung gian.
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/tuya_camera/domain/entities/tuya_camera_entity.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/entities/device_addition_flow_entity.dart';

abstract class DeviceAdditionFlowState extends Equatable {
  const DeviceAdditionFlowState();

  @override
  List<Object?> get props => [];
}

/// Trạng thái ban đầu
class DeviceAdditionFlowInitial extends DeviceAdditionFlowState {
  const DeviceAdditionFlowInitial();
}

/// Trạng thái đang xử lý
class DeviceAdditionFlowInProgress extends DeviceAdditionFlowState {
  /// Thông tin chi tiết về luồng hiện tại
  final DeviceAdditionFlowEntity flowEntity;

  const DeviceAdditionFlowInProgress({required this.flowEntity});

  @override
  List<Object?> get props => [flowEntity];
}

/// Trạng thái hoàn thành thành công
class DeviceAdditionFlowSuccess extends DeviceAdditionFlowState {
  /// Thông tin thiết bị đã được thêm thành công
  final DeviceAdditionFlowEntity flowEntity;

  const DeviceAdditionFlowSuccess({required this.flowEntity});

  @override
  List<Object?> get props => [flowEntity];
}

/// Trạng thái lỗi
class DeviceAdditionFlowError extends DeviceAdditionFlowState {
  /// Thông tin lỗi
  final String errorMessage;

  /// Thông tin luồng tại thời điểm xảy ra lỗi
  final DeviceAdditionFlowEntity? flowEntity;

  const DeviceAdditionFlowError({required this.errorMessage, this.flowEntity});

  @override
  List<Object?> get props => [errorMessage, flowEntity];
}

/// Trạng thái đã hủy
class DeviceAdditionFlowCancelled extends DeviceAdditionFlowState {
  const DeviceAdditionFlowCancelled();
}

class CreatedHomeManagementLoading extends DeviceAdditionFlowState {}

class CreatedHomeManagementSuccess extends DeviceAdditionFlowState {
  final String? message;
  final int homeId;
  const CreatedHomeManagementSuccess({this.message, required this.homeId});
}

class CreatedHomeManagementFailure extends DeviceAdditionFlowState {
  final String? message;
  const CreatedHomeManagementFailure({this.message});
}

// getToken
class GetTokenLoading extends DeviceAdditionFlowState {}

class GetTokenSuccess extends DeviceAdditionFlowState {
  final String? message;
  final String token;
  const GetTokenSuccess({this.message, required this.token});
}

class GetTokenFailure extends DeviceAdditionFlowState {
  final String? message;
  const GetTokenFailure({this.message});
}

//  Configure Wifi Device
class ConfigureWifiDeviceLoading extends DeviceAdditionFlowState {}

class ConfigureWifiDeviceSuccess extends DeviceAdditionFlowState {
  final String? message;
  final String base64Qr;
  const ConfigureWifiDeviceSuccess({this.message, required this.base64Qr});
}

class ConfigureWifiDeviceFailure extends DeviceAdditionFlowState {
  final String? message;
  const ConfigureWifiDeviceFailure({this.message});
}

class PairingInitial extends DeviceAdditionFlowState {}

class PairingListening extends DeviceAdditionFlowState {}

class PairingSuccess extends DeviceAdditionFlowState {
  final String devId;
  const PairingSuccess(this.devId);
}

class PairingFailure extends DeviceAdditionFlowState {
  final String message;
  const PairingFailure(this.message);
}

class PairingScanQRListening extends DeviceAdditionFlowState {}

class PairingScanQRSuccess extends DeviceAdditionFlowState {
  final String devId;
  const PairingScanQRSuccess(this.devId);
}

class PairingScanQRFailure extends DeviceAdditionFlowState {
  final String message;
  const PairingScanQRFailure(this.message);
}

class DeviceInitial extends DeviceAdditionFlowState {}

class DeviceLoading extends DeviceAdditionFlowState {}

class DeviceLoaded extends DeviceAdditionFlowState {
  final List<TuyaCameraEntity> devices;
  const DeviceLoaded(this.devices);
}

class DeviceError extends DeviceAdditionFlowState {
  final String message;
  const DeviceError(this.message);
}

class ReadyForPairComboDevice extends DeviceAdditionFlowState {
  final int homeId;
  final String token;

  const ReadyForPairComboDevice({required this.homeId, required this.token});
}
