part of 'room_bloc.dart';

abstract class RoomState {}

class RoomInitial extends RoomState {}

class RoomLoading extends RoomState {}

class RoomLoaded extends RoomState {
  final HomeEntity? home;
  final List<RoomEntity> rooms;
  final bool isEditing;
  final Set<int> pendingDeleteRoomIds;

  RoomLoaded(this.home, this.rooms, {this.isEditing = false, Set<int>? pendingDeleteRoomIds})
    : pendingDeleteRoomIds = pendingDeleteRoomIds ?? {};

  RoomLoaded copyWith({HomeEntity? home, List<RoomEntity>? rooms, bool? isEditing, Set<int>? pendingDeleteRoomIds}) {
    return RoomLoaded(
      home ?? this.home,
      rooms ?? this.rooms,
      isEditing: isEditing ?? this.isEditing,
      pendingDeleteRoomIds: pendingDeleteRoomIds ?? this.pendingDeleteRoomIds,
    );
  }
}

class RoomError extends RoomState {
  final String message;
  RoomError(this.message);
}

// States cho quản lý thiết bị trong phòng
class RoomDevicesLoading extends RoomState {
  final HomeEntity? home;
  final List<RoomEntity> rooms;
  RoomDevicesLoading(this.home, this.rooms);
}

class RoomDevicesLoaded extends RoomState {
  final HomeEntity? home;
  final List<RoomEntity> rooms;
  final List<TuyaCameraEntity> devicesInRoom;
  final List<TuyaCameraEntity> devicesNotInRoom;
  final Set<String> processingDeviceIds;

  RoomDevicesLoaded(
    this.home,
    this.rooms,
    this.devicesInRoom,
    this.devicesNotInRoom, {
    this.processingDeviceIds = const {},
  });

  RoomDevicesLoaded copyWith({
    HomeEntity? home,
    List<RoomEntity>? rooms,
    List<TuyaCameraEntity>? devicesInRoom,
    List<TuyaCameraEntity>? devicesNotInRoom,
    Set<String>? processingDeviceIds,
  }) {
    return RoomDevicesLoaded(
      home ?? this.home,
      rooms ?? this.rooms,
      devicesInRoom ?? this.devicesInRoom,
      devicesNotInRoom ?? this.devicesNotInRoom,
      processingDeviceIds: processingDeviceIds ?? this.processingDeviceIds,
    );
  }
}

class RoomDevicesError extends RoomState {
  final HomeEntity? home;
  final List<RoomEntity> rooms;
  final String message;
  RoomDevicesError(this.home, this.rooms, this.message);
}

class RoomDeviceInitial extends RoomState {}

class RoomDeviceLoading extends RoomState {}

class RoomDeviceSuccess extends RoomState {}

class RoomDeviceFailure extends RoomState {
  final String error;
  RoomDeviceFailure(this.error);
}

// States cho update room name
class UpdateRoomNameInitial extends RoomState {}

class UpdateRoomNameLoading extends RoomState {}

class UpdateRoomNameSuccess extends RoomState {
  final String message;
  final String newRoomName;

  UpdateRoomNameSuccess({required this.message, required this.newRoomName});
}

class UpdateRoomNameFailure extends RoomState {
  final String message;

  UpdateRoomNameFailure(this.message);
}
