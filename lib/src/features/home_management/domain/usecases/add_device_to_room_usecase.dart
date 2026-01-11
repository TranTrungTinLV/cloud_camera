import '../repositories/room_repository.dart';

class AddDeviceToRoomUseCase {
  final RoomRepository repository;
  AddDeviceToRoomUseCase(this.repository);

  Future<void> call(int roomId, String devId, String homeId) async {
    return repository.addDeviceToRoom(roomId, devId, homeId);
  }
}
