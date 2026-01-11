import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';

import '../entities/home_entity.dart';
import '../entities/room_entity.dart';

abstract class RoomRepository {
  Future<(HomeEntity?, List<RoomEntity>)> getHomeAndRoomList();
  Future<RoomEntity?> addRoomToCurrentHome(String roomName);
  Future<void> removeRoomFromHome(int roomId);

  /// Lấy danh sách thiết bị trong phòng và chưa thuộc phòng
  Future<(List<TuyaCameraEntity>, List<TuyaCameraEntity>)> getDevicesOfRoom(int homeId, int roomId);
  Future<void> addDeviceToRoom(int roomId, String devId, String homeId);
  Future<void> removeDeviceFromRoom(int roomId, String devId, String homeId);

  /// Cập nhật tên phòng
  Future<void> updateRoomName(int roomId, String homeId, String newRoomName);
}
