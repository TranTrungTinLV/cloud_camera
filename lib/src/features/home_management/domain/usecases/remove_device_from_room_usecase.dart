import '../repositories/room_repository.dart';

class RemoveDeviceFromRoomUseCase {
  final RoomRepository repository;
  RemoveDeviceFromRoomUseCase(this.repository);

  Future<void> call(int roomId, String devId, String homeId) async {
    return repository.removeDeviceFromRoom(roomId, devId, homeId);
  }
}
