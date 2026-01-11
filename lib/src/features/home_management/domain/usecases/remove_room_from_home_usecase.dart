import '../repositories/room_repository.dart';

class RemoveRoomFromHomeUseCase {
  final RoomRepository repository;
  RemoveRoomFromHomeUseCase(this.repository);

  Future<void> call(int roomId) => repository.removeRoomFromHome(roomId);
}
