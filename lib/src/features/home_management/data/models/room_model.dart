import '../../domain/entities/room_entity.dart';

class RoomModel {
  final int roomId;
  final String name;
  RoomModel({required this.roomId, required this.name});

  factory RoomModel.fromJson(Map<String, dynamic> json) => RoomModel(
    roomId: json['roomId'] is int ? json['roomId'] : int.tryParse(json['roomId'].toString()) ?? 0,
    name: json['name'] ?? '',
  );

  RoomEntity toEntity() => RoomEntity(roomId: roomId, name: name);
}
