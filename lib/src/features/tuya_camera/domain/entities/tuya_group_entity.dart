class TuyaGroupEntity {
  final int groupId;
  final String name;

  TuyaGroupEntity({required this.groupId, required this.name});

  factory TuyaGroupEntity.fromMap(Map<String, dynamic> map) {
    return TuyaGroupEntity(groupId: map['groupId'] ?? 0, name: map['name'] ?? '');
  }
}
