part of 'room_bloc.dart';

abstract class RoomEvent {}

class RoomRequested extends RoomEvent {}

class AddRoomRequested extends RoomEvent {
  final String roomName;
  AddRoomRequested(this.roomName);
}

class RoomEditToggled extends RoomEvent {}

class RoomDeleteMarked extends RoomEvent {
  final int roomId;
  RoomDeleteMarked(this.roomId);
}

class RoomDeleteUnmarked extends RoomEvent {
  final int roomId;
  RoomDeleteUnmarked(this.roomId);
}

class RoomDeleteSaved extends RoomEvent {}

// Event để load danh sách thiết bị trong phòng
class RoomDevicesRequested extends RoomEvent {
  final int homeId;
  final int roomId;
  RoomDevicesRequested(this.homeId, this.roomId);
}

class AddDeviceToRoomRequested extends RoomEvent {
  final int roomId;
  final String homeId;
  final String devId;
  AddDeviceToRoomRequested(this.roomId, this.devId, this.homeId);
}

class RemoveDeviceFromRoomRequested extends RoomEvent {
  final int roomId;
  final String devId;
  final String homeId;
  RemoveDeviceFromRoomRequested(this.roomId, this.devId, this.homeId);
}

// Thêm event mới để refresh data
class RoomDataRefreshRequested extends RoomEvent {}

// Events cho update room name
class UpdateRoomNameRequested extends RoomEvent {
  final String homeId;
  final int roomId;
  final String newRoomName;

  UpdateRoomNameRequested({required this.homeId, required this.roomId, required this.newRoomName});
}

class UpdateRoomNameReset extends RoomEvent {}
