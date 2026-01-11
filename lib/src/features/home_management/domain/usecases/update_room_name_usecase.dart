import '../../domain/repositories/room_repository.dart';

class UpdateRoomNameUseCase {
  final RoomRepository repository;

  UpdateRoomNameUseCase(this.repository);

  Future<void> call(String homeId, int roomId, String newRoomName) async {
    if (newRoomName.trim().isEmpty) {
      throw Exception('Tên phòng không được để trống');
    }

    await repository.updateRoomName(roomId, homeId, newRoomName.trim());
  }
}
