import 'package:equatable/equatable.dart';

abstract class DeviceTimeEvent extends Equatable {
  const DeviceTimeEvent();

  @override
  List<Object?> get props => [];
}

class SyncDeviceTimeEvent extends DeviceTimeEvent {
  final String deviceId;
  final bool isDST;
  final int timezone;

  const SyncDeviceTimeEvent({required this.deviceId, required this.isDST, required this.timezone});

  @override
  List<Object?> get props => [deviceId, isDST, timezone];
}

class LoadDeviceTimeEvent extends DeviceTimeEvent {
  final String? deviceId;
  final int? timezone;

  const LoadDeviceTimeEvent({this.deviceId, this.timezone});

  @override
  List<Object?> get props => [deviceId, timezone];
}

class UpdateTimezoneEvent extends DeviceTimeEvent {
  final int timezone;

  const UpdateTimezoneEvent({required this.timezone});

  @override
  List<Object?> get props => [timezone];
}

/// Event để lấy thông tin thời gian từ thiết bị
class FetchDeviceTimeInfoEvent extends DeviceTimeEvent {
  final String deviceId;

  const FetchDeviceTimeInfoEvent({required this.deviceId});

  @override
  List<Object?> get props => [deviceId];
}

/// Event để đồng bộ thời gian thiết bị với thời gian của điện thoại
class SyncWithPhoneTimeEvent extends DeviceTimeEvent {
  final String deviceId;
  final bool isDST;
  final int timezone;

  const SyncWithPhoneTimeEvent({required this.deviceId, required this.isDST, required this.timezone});

  @override
  List<Object?> get props => [deviceId, isDST, timezone];
}
