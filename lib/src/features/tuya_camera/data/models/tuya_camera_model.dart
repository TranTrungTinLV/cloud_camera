import '../../domain/entities/tuya_camera_entity.dart';
import '../utils/tuya_data_converter.dart';

class TuyaCameraModel extends TuyaCameraEntity {
  TuyaCameraModel({
    required super.devId,
    required super.name,
    required super.iconUrl,
    required super.isOnline,
    super.isCloudOnline,
    super.isLocalOnline,
    super.isShare,
    super.dps,
    super.dpCodes,
    super.productId,
    super.category,
    super.categoryCode,
    super.ip,
    super.mac,
    super.localKey,
    super.uuid,
    super.roomId,
    super.homeId,
    super.timezoneId,
    super.nodeId,
    super.parentId,
    super.devKey,
    super.homeDisplayOrder,
    super.sharedTime,
    super.accessType,
    super.schema,
    super.cadv,
    super.productVer,
    super.uiName,
    super.uiId,
    super.pv,
    super.verSw, //Firmware version
    super.latitude,
    super.longitude,
    super.supportGroup,
    super.gwType,
    super.dpName,
    super.isPrivateMode,

    super.thumbnailPath,
  });

  /// Trả về một bản sao với isShare được cập nhật, giữ nguyên các field khác
  TuyaCameraModel markShared([bool value = true]) {
    return TuyaCameraModel(
      devId: devId,
      name: name,
      iconUrl: iconUrl,
      isOnline: isOnline,
      isCloudOnline: isCloudOnline,
      isLocalOnline: isLocalOnline,
      isShare: value,
      dps: dps,
      dpCodes: dpCodes,
      productId: productId,
      category: category,
      categoryCode: categoryCode,
      ip: ip,
      mac: mac,
      localKey: localKey,
      uuid: uuid,
      roomId: roomId,
      homeId: homeId,
      timezoneId: timezoneId,
      nodeId: nodeId,
      parentId: parentId,
      devKey: devKey,
      homeDisplayOrder: homeDisplayOrder,
      sharedTime: sharedTime,
      accessType: accessType,
      cadv: cadv,
      productVer: productVer,
      uiName: uiName,
      uiId: uiId,
      pv: pv,
      verSw: verSw, // 🆕 Firmware version
      latitude: latitude,
      longitude: longitude,
      supportGroup: supportGroup,
      gwType: gwType,
      dpName: dpName,
      isPrivateMode: isPrivateMode,
      thumbnailPath: thumbnailPath,
    );
  }

  factory TuyaCameraModel.fromMap(Map<String, dynamic> map) {
    final dps = TuyaDataConverter.safeDpsConversion(map['dps']);
    final dpCodes = TuyaDataConverter.safeDpsConversion(map['dpCodes']);
    final privateMode = TuyaDataConverter.safePrivateModeConversion(dps);
    final schemaList = TuyaDataConverter.safeSchemaConversion(map['schema']);

    return TuyaCameraModel(
      devId: TuyaDataConverter.safeStringConversion(map['devId']) ?? '',
      name: TuyaDataConverter.safeStringConversion(map['name']) ?? '',
      iconUrl: TuyaDataConverter.safeStringConversion(map['iconUrl']) ?? '',
      isOnline: TuyaDataConverter.safeBoolConversion(map['isOnline']) ?? false,
      isCloudOnline: TuyaDataConverter.safeBoolConversion(map['isCloudOnline']),
      isLocalOnline: TuyaDataConverter.safeBoolConversion(map['isLocalOnline']),
      isShare: TuyaDataConverter.safeBoolConversion(map['isShare']),
      dps: dps,

      dpCodes: dpCodes,
      productId: TuyaDataConverter.safeStringConversion(map['productId']),
      category: TuyaDataConverter.safeStringConversion(map['category']),
      categoryCode: TuyaDataConverter.safeStringConversion(map['categoryCode']),
      ip: TuyaDataConverter.safeStringConversion(map['ip']),
      mac: TuyaDataConverter.safeStringConversion(map['mac']),
      localKey: TuyaDataConverter.safeStringConversion(map['localKey']),
      uuid: TuyaDataConverter.safeStringConversion(map['uuid']),
      roomId: TuyaDataConverter.safeIntConversion(map['roomId']),
      homeId: TuyaDataConverter.safeIntConversion(map['homeId']),
      timezoneId: TuyaDataConverter.safeStringConversion(map['timezoneId']),
      nodeId: TuyaDataConverter.safeStringConversion(map['nodeId']),
      parentId: TuyaDataConverter.safeStringConversion(map['parentId']),
      devKey: TuyaDataConverter.safeStringConversion(map['devKey']),
      homeDisplayOrder: TuyaDataConverter.safeIntConversion(map['homeDisplayOrder']),
      sharedTime: TuyaDataConverter.safeIntConversion(map['sharedTime']),
      accessType: TuyaDataConverter.safeIntConversion(map['accessType']),
      schema: schemaList,
      cadv: TuyaDataConverter.safeStringConversion(map['cadv']),
      productVer: TuyaDataConverter.safeStringConversion(map['productVer']),
      uiName: TuyaDataConverter.safeStringConversion(map['uiName']),
      uiId: TuyaDataConverter.safeStringConversion(map['uiId']),
      pv: TuyaDataConverter.safeStringConversion(map['pv']),
      verSw: TuyaDataConverter.safeStringConversion(map['verSw']), // 🆕 Firmware version
      latitude: TuyaDataConverter.safeStringConversion(map['latitude']),
      longitude: TuyaDataConverter.safeStringConversion(map['longitude']),
      supportGroup: TuyaDataConverter.safeBoolConversion(map['supportGroup']),
      gwType: TuyaDataConverter.safeStringConversion(map['gwType']),
      dpName: TuyaDataConverter.safeStringConversion(map['dpName']),
      isPrivateMode: privateMode,
      thumbnailPath: TuyaDataConverter.safeStringConversion(map['thumbnailPath']),
    );
  }
}
