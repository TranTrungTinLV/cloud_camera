import '../entities/room_entity.dart';
import '../repositories/room_repository.dart';

class AddRoomToCurrentHomeUseCase {
  final RoomRepository repository;
  AddRoomToCurrentHomeUseCase(this.repository);
  Future<RoomEntity?> call(String roomName) => repository.addRoomToCurrentHome(roomName);
}
