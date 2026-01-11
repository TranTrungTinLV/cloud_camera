import 'package:camera_app/src/features/camera_settings/domain/entities/shared_device_entity.dart';

class SharedDeviceModel extends SharedDeviceEntity {
  const SharedDeviceModel({super.name, super.devId, super.isCamera, super.isOnline, super.onlineType});

  factory SharedDeviceModel.fromMap(Map<String, dynamic> map) {
    return SharedDeviceModel(
      name: map['name']?.toString(),
      devId: map['devId']?.toString(),
      isCamera: map['isCamera'] == true,
      isOnline: map['isOnline'] is bool ? map['isOnline'] as bool : null,
      onlineType: map['onlineType'] is int ? map['onlineType'] as int : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {'name': name, 'devId': devId, 'isCamera': isCamera, 'isOnline': isOnline, 'onlineType': onlineType};
  }

  SharedDeviceEntity toEntity() {
    return SharedDeviceEntity(name: name, devId: devId, isCamera: isCamera, isOnline: isOnline, onlineType: onlineType);
  }
}
