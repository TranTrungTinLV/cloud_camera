/// Entity cho tính năng mời thành viên chia sẻ thiết bị
class InviteMemberEntity {
  final String? memberId;
  final String? nickName;
  final String? userName;
  final String? iconUrl;
  final String? uid;
  final int? shareMode;
  final int? endTime;
  final String? mobile;
  final String? name;
  final String? remarkName;
  final bool? autoSharing;
  final List<SharedDeviceEntity>? devices;

  InviteMemberEntity({
    this.memberId,
    this.nickName,
    this.userName,
    this.iconUrl,
    this.uid,
    this.shareMode,
    this.endTime,
    this.mobile,
    this.name,
    this.remarkName,
    this.autoSharing,
    this.devices,
  });

  InviteMemberEntity copyWith({
    String? memberId,
    String? nickName,
    String? userName,
    String? iconUrl,
    String? uid,
    int? shareMode,
    int? endTime,
    String? mobile,
    String? name,
    String? remarkName,
    bool? autoSharing,
    List<SharedDeviceEntity>? devices,
  }) {
    return InviteMemberEntity(
      memberId: memberId ?? this.memberId,
      nickName: nickName ?? this.nickName,
      userName: userName ?? this.userName,
      iconUrl: iconUrl ?? this.iconUrl,
      uid: uid ?? this.uid,
      shareMode: shareMode ?? this.shareMode,
      endTime: endTime ?? this.endTime,
      mobile: mobile ?? this.mobile,
      name: name ?? this.name,
      remarkName: remarkName ?? this.remarkName,
      autoSharing: autoSharing ?? this.autoSharing,
      devices: devices ?? this.devices,
    );
  }
}

/// Entity cho thiết bị được chia sẻ
class SharedDeviceEntity {
  final String? iconUrl;
  final String? devId;
  final String? name;
  final bool? share;
  final String? roomName;
  final String? homeName;

  SharedDeviceEntity({this.iconUrl, this.devId, this.name, this.share, this.roomName, this.homeName});

  SharedDeviceEntity copyWith({
    String? iconUrl,
    String? devId,
    String? name,
    bool? share,
    String? roomName,
    String? homeName,
  }) {
    return SharedDeviceEntity(
      iconUrl: iconUrl ?? this.iconUrl,
      devId: devId ?? this.devId,
      name: name ?? this.name,
      share: share ?? this.share,
      roomName: roomName ?? this.roomName,
      homeName: homeName ?? this.homeName,
    );
  }
}
