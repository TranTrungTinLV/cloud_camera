/// -------------------------------------------------------------------------
/// 📁 device_management_event.dart
///
/// ✅ Mục đích:
/// Events cho DeviceManagementBloc.
/// Định nghĩa tất cả các actions có thể thực hiện với thiết bị.
/// -------------------------------------------------------------------------
library;

import 'package:equatable/equatable.dart';

abstract class DeviceManagementEvent extends Equatable {
  const DeviceManagementEvent();

  @override
  List<Object?> get props => [];
}

/// Event xác thực thiết bị
class AuthenticateDeviceEvent extends DeviceManagementEvent {
  final String deviceId;
  final String sessionId;

  const AuthenticateDeviceEvent({required this.deviceId, required this.sessionId});

  @override
  List<Object?> get props => [deviceId, sessionId];
}

/// Event thiết lập kết nối P2P
class EstablishP2PConnectionEvent extends DeviceManagementEvent {
  final String deviceId;
  final String ipAddress;
  final int port;

  const EstablishP2PConnectionEvent({required this.deviceId, required this.ipAddress, required this.port});

  @override
  List<Object?> get props => [deviceId, ipAddress, port];
}

/// Event lấy danh sách thiết bị
class GetDeviceListEvent extends DeviceManagementEvent {
  final String sessionToken;

  const GetDeviceListEvent({required this.sessionToken});

  @override
  List<Object?> get props => [sessionToken];
}

/// Event kiểm tra ownership
class CheckDeviceOwnershipEvent extends DeviceManagementEvent {
  final String sessionToken;
  final String deviceId;

  const CheckDeviceOwnershipEvent({required this.sessionToken, required this.deviceId});

  @override
  List<Object?> get props => [sessionToken, deviceId];
}

/// Event thêm thiết bị vào account
class AddDeviceToAccountEvent extends DeviceManagementEvent {
  final String sessionToken;
  final String deviceId;
  final String deviceAlias;

  const AddDeviceToAccountEvent({required this.sessionToken, required this.deviceId, required this.deviceAlias});

  @override
  List<Object?> get props => [sessionToken, deviceId, deviceAlias];
}

/// Event gửi thông tin thiết bị
class SendDeviceInfoEvent extends DeviceManagementEvent {
  final String sessionToken;
  final String deviceId;
  final Map<String, dynamic> deviceInfo;

  const SendDeviceInfoEvent({required this.sessionToken, required this.deviceId, required this.deviceInfo});

  @override
  List<Object?> get props => [sessionToken, deviceId, deviceInfo];
}

/// Event lấy trạng thái contacts
class GetContactsStateEvent extends DeviceManagementEvent {
  final String sessionToken;

  const GetContactsStateEvent({required this.sessionToken});

  @override
  List<Object?> get props => [sessionToken];
}

/// Event reset về trạng thái ban đầu
class ResetDeviceManagementEvent extends DeviceManagementEvent {
  const ResetDeviceManagementEvent();
}
