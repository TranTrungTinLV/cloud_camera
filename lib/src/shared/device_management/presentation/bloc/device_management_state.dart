/// -------------------------------------------------------------------------
/// 📁 device_management_state.dart
///
/// ✅ Mục đích:
/// States cho DeviceManagementBloc.
/// Đại diện cho các trạng thái khác nhau của device management operations.
/// -------------------------------------------------------------------------
library;

import 'package:equatable/equatable.dart';

import '../../domain/entities/auth_result_entity.dart';

abstract class DeviceManagementState extends Equatable {
  const DeviceManagementState();

  @override
  List<Object?> get props => [];
}

/// Trạng thái ban đầu
class DeviceManagementInitial extends DeviceManagementState {
  const DeviceManagementInitial();
}

/// Đang thực hiện operation
class DeviceManagementLoading extends DeviceManagementState {
  final String operation;

  const DeviceManagementLoading({required this.operation});

  @override
  List<Object?> get props => [operation];
}

/// Xác thực thành công
class DeviceAuthenticationSuccess extends DeviceManagementState {
  final AuthResultEntity authResult;

  const DeviceAuthenticationSuccess({required this.authResult});

  @override
  List<Object?> get props => [authResult];
}

/// Kết nối P2P thành công
class P2PConnectionSuccess extends DeviceManagementState {
  final String deviceId;
  final String ipAddress;
  final int port;

  const P2PConnectionSuccess({required this.deviceId, required this.ipAddress, required this.port});

  @override
  List<Object?> get props => [deviceId, ipAddress, port];
}

/// Lấy danh sách thiết bị thành công
// class DeviceListSuccess extends DeviceManagementState {
//   final List<DeviceEntity> devices;

//   const DeviceListSuccess({required this.devices});

//   @override
//   List<Object?> get props => [devices];
// }

/// Kiểm tra ownership thành công
class DeviceOwnershipCheckSuccess extends DeviceManagementState {
  final String deviceId;
  final bool isOwner;

  const DeviceOwnershipCheckSuccess({required this.deviceId, required this.isOwner});

  @override
  List<Object?> get props => [deviceId, isOwner];
}

/// Thêm thiết bị thành công
class AddDeviceSuccess extends DeviceManagementState {
  final String deviceId;
  final String deviceAlias;

  const AddDeviceSuccess({required this.deviceId, required this.deviceAlias});

  @override
  List<Object?> get props => [deviceId, deviceAlias];
}

/// Gửi device info thành công
class SendDeviceInfoSuccess extends DeviceManagementState {
  final Map<String, dynamic> result;

  const SendDeviceInfoSuccess({required this.result});

  @override
  List<Object?> get props => [result];
}

/// Lấy contacts state thành công
class ContactsStateSuccess extends DeviceManagementState {
  final Map<String, dynamic> contactsState;

  const ContactsStateSuccess({required this.contactsState});

  @override
  List<Object?> get props => [contactsState];
}

/// Lỗi trong quá trình thực hiện
class DeviceManagementError extends DeviceManagementState {
  final String errorMessage;
  final String? operation;

  const DeviceManagementError({required this.errorMessage, this.operation});

  @override
  List<Object?> get props => [errorMessage, operation];
}
