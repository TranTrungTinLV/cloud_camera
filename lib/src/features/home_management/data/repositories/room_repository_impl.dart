import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';

import '../../domain/entities/home_entity.dart';
import '../../domain/entities/room_entity.dart';
import '../../domain/repositories/room_repository.dart';
import '../datasources/room_datasource.dart';

class RoomRepositoryImpl implements RoomRepository {
  final RoomDatasource datasource;
  RoomRepositoryImpl(this.datasource);

  @override
  Future<(HomeEntity?, List<RoomEntity>)> getHomeAndRoomList() async {
    return await datasource.getHomeAndRoomList();
  }

  @override
  Future<RoomEntity?> addRoomToCurrentHome(String roomName) {
    return datasource.addRoomToCurrentHome(roomName);
  }

  @override
  Future<void> removeRoomFromHome(int roomId) {
    return datasource.removeRoomFromHome(roomId);
  }

  @override
  Future<(List<TuyaCameraEntity>, List<TuyaCameraEntity>)> getDevicesOfRoom(int homeId, int roomId) {
    return datasource.getDevicesOfRoom(homeId, roomId);
  }

  @override
  Future<void> addDeviceToRoom(int roomId, String devId, String homeId) {
    return datasource.addDeviceToRoom(roomId, devId, homeId);
  }

  @override
  Future<void> removeDeviceFromRoom(int roomId, String devId, String homeId) {
    return datasource.removeDeviceFromRoom(roomId, devId, homeId);
  }

  @override
  Future<void> updateRoomName(int roomId, String homeId, String newRoomName) {
    return datasource.updateRoomName(roomId, homeId, newRoomName);
  }
}
