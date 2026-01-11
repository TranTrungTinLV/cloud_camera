import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';

import '../repositories/room_repository.dart';

/// UseCase lấy danh sách thiết bị trong phòng và chưa thuộc phòng
class GetDevicesOfRoomUseCase {
  final RoomRepository repository;
  GetDevicesOfRoomUseCase(this.repository);
  Future<(List<TuyaCameraEntity>, List<TuyaCameraEntity>)> call(int homeId, int roomId) =>
      repository.getDevicesOfRoom(homeId, roomId);
}
