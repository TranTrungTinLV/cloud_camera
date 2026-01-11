import 'package:equatable/equatable.dart';

abstract class TuyaCameraEvent extends Equatable {
  const TuyaCameraEvent();

  @override
  List<Object?> get props => [];
}

class GetDeviceByIdEvent extends TuyaCameraEvent {
  final String devId;

  const GetDeviceByIdEvent(this.devId);

  @override
  List<Object?> get props => [devId];
}

class GetAllDevicesEvent extends TuyaCameraEvent {
  const GetAllDevicesEvent();
}

class UpdateDeviceEvent extends TuyaCameraEvent {
  final String devId;
  final String name;
  final String? iconUrl;

  const UpdateDeviceEvent({required this.devId, required this.name, this.iconUrl});

  @override
  List<Object?> get props => [devId, name, iconUrl];
}

class DeleteDeviceEvent extends TuyaCameraEvent {
  final String devId;

  const DeleteDeviceEvent(this.devId);

  @override
  List<Object?> get props => [devId];
}

class RefreshDevicesEvent extends TuyaCameraEvent {
  const RefreshDevicesEvent();
}

class SetDpValueEvent extends TuyaCameraEvent {
  final String deviceId;
  final String dpCode;
  final bool value; // true/false hoặc giá trị khác nếu cần
  const SetDpValueEvent({required this.deviceId, required this.dpCode, required this.value});
}

class ClearCacheEvent extends TuyaCameraEvent {}

class ThumbnailUpdatedEvent extends TuyaCameraEvent {
  final ThumbnailUpdatedEvent updateEvent;

  const ThumbnailUpdatedEvent(this.updateEvent);

  @override
  List<Object> get props => [updateEvent];
}

/// 🆕 Event để lấy homeId hiện tại
class GetCurrentHomeIdEvent extends TuyaCameraEvent {
  const GetCurrentHomeIdEvent();
}

// !!

class MotionSensStarted extends TuyaCameraEvent {
  final String devId;
  const MotionSensStarted(this.devId);
}

class MotionSensChanged extends TuyaCameraEvent {
  final int level;
  final String devId;
  const MotionSensChanged(this.level, this.devId);
}

class SetDpJsonValueEvent extends TuyaCameraEvent {
  final String deviceId;
  final Map<String, dynamic> dps;

  const SetDpJsonValueEvent({required this.deviceId, required this.dps});
}

class GetDpJsonValueEvent extends TuyaCameraEvent {
  final String devId;
  final String dpCode;

  const GetDpJsonValueEvent({required this.devId, required this.dpCode});
}

/// Event để lấy cường độ tín hiệu WiFi của thiết bị
class GetWifiSignalStrengthEvent extends TuyaCameraEvent {
  final String deviceId;

  const GetWifiSignalStrengthEvent({required this.deviceId});

  @override
  List<Object?> get props => [deviceId];
}

// ==== Group Events ====
class CreateGroupEvent extends TuyaCameraEvent {
  final int homeId;
  final String productId;
  final String name;
  final List<String> deviceIds;

  const CreateGroupEvent({required this.homeId, required this.productId, required this.name, required this.deviceIds});
}

class UpdateGroupEvent extends TuyaCameraEvent {
  final int groupId;
  final List<String> deviceIds;

  const UpdateGroupEvent({required this.groupId, required this.deviceIds});
}

class AddOrUpdateGroupEvent extends TuyaCameraEvent {
  final int homeId;
  final String productId;
  final String name;
  final List<String> deviceIds;

  const AddOrUpdateGroupEvent({
    required this.homeId,
    required this.productId,
    required this.name,
    required this.deviceIds,
  });
}

// !================================================= BIZ BUNDLE ==================================================
class FetchDeviceListBizEvent extends TuyaCameraEvent {
  final int homeId;
  final String devId;
  const FetchDeviceListBizEvent({required this.homeId, required this.devId});
}

class DismissGroupBizEvent extends TuyaCameraEvent {
  final int homeId;
  final int groupId;
  const DismissGroupBizEvent({required this.homeId, required this.groupId});
}

class CreateOrUpdateGroupBizEvent extends TuyaCameraEvent {
  final int homeId;
  final String devId;
  final List<String> deviceIds;
  const CreateOrUpdateGroupBizEvent({required this.homeId, required this.devId, required this.deviceIds});
}

class UpdateGroupBizEvent extends TuyaCameraEvent {
  final int homeId;
  final int groupId;
  final List<String> deviceIds;
  const UpdateGroupBizEvent({required this.homeId, required this.groupId, required this.deviceIds});
}
