/// Entity cho Room trong Home
class RoomEntity {
  final int roomId;
  final String name;

  const RoomEntity({required this.roomId, required this.name});

  RoomEntity copyWith({int? roomId, String? name}) {
    return RoomEntity(roomId: roomId ?? this.roomId, name: name ?? this.name);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RoomEntity && other.roomId == roomId;
  }

  @override
  int get hashCode => roomId.hashCode;

  @override
  String toString() => 'RoomEntity(roomId: $roomId, name: $name)';
}

/// Entity cho Group trong Home
class GroupEntity {
  final String groupId;
  final String name;
  final bool isOnline;
  final String productId;
  final String iconUrl;
  final String category;

  const GroupEntity({
    required this.groupId,
    required this.name,
    required this.isOnline,
    required this.productId,
    required this.iconUrl,
    required this.category,
  });

  GroupEntity copyWith({
    String? groupId,
    String? name,
    bool? isOnline,
    String? productId,
    String? iconUrl,
    String? category,
  }) {
    return GroupEntity(
      groupId: groupId ?? this.groupId,
      name: name ?? this.name,
      isOnline: isOnline ?? this.isOnline,
      productId: productId ?? this.productId,
      iconUrl: iconUrl ?? this.iconUrl,
      category: category ?? this.category,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GroupEntity && other.groupId == groupId;
  }

  @override
  int get hashCode => groupId.hashCode;

  @override
  String toString() => 'GroupEntity(groupId: $groupId, name: $name)';
}
