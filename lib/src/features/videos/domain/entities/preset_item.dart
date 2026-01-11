class PresetItem {
  final String? id;
  final String? mpId;
  final String? name;
  final String? pic; // có thể là URL (Tuya có encrypt – tạm để placeholder)
  final String? pos; // raw string từ SDK, nếu cần parse thì làm thêm
  final String? encryption; // Thêm trường encryption

  const PresetItem({this.id, this.mpId, this.name, this.pic, this.pos, this.encryption});

  String get idOrMpId => id ?? mpId ?? '';

  factory PresetItem.fromMap(Map<String, dynamic> m) {
    return PresetItem(
      id: m['id']?.toString() ?? m['pointId']?.toString(), // Fix: Map pointId from native
      mpId: m['mpId']?.toString(),
      name: m['name']?.toString(),
      pic: m['pic']?.toString(),
      pos: m['pos']?.toString(),
      encryption: m['encryption']?.toString(),
    );
  }
}
