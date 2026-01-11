class SharedDeviceEntity {
  final String? name;
  final String? devId;
  final bool? isCamera;
  final bool? isOnline;
  final int? onlineType; // Tuya online type rawValue

  const SharedDeviceEntity({this.name, this.devId, this.isCamera, this.isOnline, this.onlineType});

  SharedDeviceEntity copyWith({String? name, String? devId, bool? isCamera, bool? isOnline, int? onlineType}) {
    return SharedDeviceEntity(
      name: name ?? this.name,
      devId: devId ?? this.devId,
      isCamera: isCamera ?? this.isCamera,
      isOnline: isOnline ?? this.isOnline,
      onlineType: onlineType ?? this.onlineType,
    );
  }
}
