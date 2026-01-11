import 'package:camera_app/src/features/camera_settings/domain/entities/invite_member_entity.dart';

/// Model cho tính năng mời thành viên chia sẻ thiết bị
class InviteMemberModel extends InviteMemberEntity {
  InviteMemberModel({
    super.memberId,
    super.nickName,
    super.userName,
    super.iconUrl,
    super.uid,
    super.shareMode,
    super.endTime,
    super.mobile,
    super.name,
    super.remarkName,
    super.autoSharing,
    super.devices,
  });

  /// Tạo từ Map (từ native iOS)
  factory InviteMemberModel.fromMap(Map<String, dynamic> map) {
    return InviteMemberModel(
      memberId: map['memberId']?.toString(),
      nickName: map['nickName']?.toString(),
      userName: map['userName']?.toString(),
      iconUrl: map['iconUrl']?.toString(),
      uid: map['uid']?.toString(),
      shareMode: map['shareMode']?.toInt(),
      endTime: map['endTime']?.toInt(),
      mobile: map['mobile']?.toString(),
      name: map['name']?.toString(),
      remarkName: map['remarkName']?.toString(),
      autoSharing: map['autoSharing']?.toBool(),
      devices:
          map['devices'] != null
              ? List<SharedDeviceModel>.from(map['devices'].map((x) => SharedDeviceModel.fromMap(x)))
              : null,
    );
  }

  /// Chuyển thành Map (để gửi sang native iOS)
  Map<String, dynamic> toMap() {
    return {
      'memberId': memberId,
      'nickName': nickName,
      'userName': userName,
      'iconUrl': iconUrl,
      'uid': uid,
      'shareMode': shareMode,
      'endTime': endTime,
      'mobile': mobile,
      'name': name,
      'remarkName': remarkName,
      'autoSharing': autoSharing,
      'devices': devices?.map((x) => (x as SharedDeviceModel).toMap()).toList(),
    };
  }

  /// Chuyển thành Entity
  InviteMemberEntity toEntity() {
    return InviteMemberEntity(
      memberId: memberId,
      nickName: nickName,
      userName: userName,
      iconUrl: iconUrl,
      uid: uid,
      shareMode: shareMode,
      endTime: endTime,
      mobile: mobile,
      name: name,
      remarkName: remarkName,
      autoSharing: autoSharing,
      devices: devices,
    );
  }

  /// Tạo từ Entity
  factory InviteMemberModel.fromEntity(InviteMemberEntity entity) {
    return InviteMemberModel(
      memberId: entity.memberId,
      nickName: entity.nickName,
      userName: entity.userName,
      iconUrl: entity.iconUrl,
      uid: entity.uid,
      shareMode: entity.shareMode,
      endTime: entity.endTime,
      mobile: entity.mobile,
      name: entity.name,
      remarkName: entity.remarkName,
      autoSharing: entity.autoSharing,
      devices: entity.devices,
    );
  }
}

/// Model cho thiết bị được chia sẻ
class SharedDeviceModel extends SharedDeviceEntity {
  SharedDeviceModel({super.iconUrl, super.devId, super.name, super.share, super.roomName, super.homeName});

  /// Tạo từ Map (từ native iOS)
  factory SharedDeviceModel.fromMap(Map<String, dynamic> map) {
    return SharedDeviceModel(
      iconUrl: map['iconUrl']?.toString(),
      devId: map['devId']?.toString(),
      name: map['name']?.toString(),
      share: map['share']?.toBool(),
      roomName: map['roomName']?.toString(),
      homeName: map['homeName']?.toString(),
    );
  }

  /// Chuyển thành Map (để gửi sang native iOS)
  Map<String, dynamic> toMap() {
    return {
      'iconUrl': iconUrl,
      'devId': devId,
      'name': name,
      'share': share,
      'roomName': roomName,
      'homeName': homeName,
    };
  }

  /// Chuyển thành Entity
  SharedDeviceEntity toEntity() {
    return SharedDeviceEntity(
      iconUrl: iconUrl,
      devId: devId,
      name: name,
      share: share,
      roomName: roomName,
      homeName: homeName,
    );
  }

  /// Tạo từ Entity
  factory SharedDeviceModel.fromEntity(SharedDeviceEntity entity) {
    return SharedDeviceModel(
      iconUrl: entity.iconUrl,
      devId: entity.devId,
      name: entity.name,
      share: entity.share,
      roomName: entity.roomName,
      homeName: entity.homeName,
    );
  }
}
