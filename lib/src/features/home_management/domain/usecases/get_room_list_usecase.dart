import '../entities/home_entity.dart';
import '../entities/room_entity.dart';
import '../repositories/room_repository.dart';

class GetRoomListUseCase {
  final RoomRepository repository;
  GetRoomListUseCase(this.repository);
  Future<(HomeEntity?, List<RoomEntity>)> call() => repository.getHomeAndRoomList();
}
