import 'package:camera_app/src/features/tuya_camera/data/utils/tuya_data_converter.dart';
import 'package:camera_app/src/features/tuya_camera/domain/entities/tuya_group_entity.dart';

/// Mã DP (Data Point) cho các chức năng của camera Tuya
class DpCodes {
  static const String basicIndicator = '101'; // Đèn báo cơ bản
  static const String basicFlip = '103'; // Lật hình ảnh cơ bản
  static const String basicOsd = '104'; // Hiển thị OSD
  static const String basicPrivate = '105'; // Chế độ riêng tư
  static const String basicWdr = '107'; // Dải động rộng
  static const String sdFormat = '111'; // Định dạng thẻ SD
  static const String ptzStop = '116'; // Dừng PTZ
  static const String ipcAutoSiren = '120'; // Còi báo động tự động
  static const String ptzCalibration = '132'; // Hiệu chỉnh PTZ
  static const String motionSwitch = '134'; // Bật/tắt phát hiện chuyển động
  static const String floodlightSwitch = '138'; // Bật/tắt đèn pha
  static const String wirelessAwake = '149'; // Bật/tắt đèn pha
  static const String decibelSwitch = '139'; // Bật/tắt cảm biến decibel
  static const String cruiseStatus = '179';
  static const String turnOnOffLight = '150'; // Bật/tắt đèn
  static const String alarm = '159'; // Báo động
  static const String motionTracking = '161'; // Theo dõi chuyển động
  static const String restart = '162'; // Khởi động lại
  static const String zoomStop = '164'; // Dừng zoom
  static const String motionAreaSwitch = '168'; // Bật/tắt vùng phát hiện chuyển động
  static const String motionAreaConfig = '169'; // Cấu hình vùng phát hiện chuyển động
  static const String humanoidFilter = '170'; // Lọc hình người
  static const String cruiseSwitch = '174'; // Bật/tắt chế độ tuần tra
  static const String cruiseMode = '175'; // Chế độ tuần tra
  static const String basicShimmer = '180'; // Hiệu ứng nhấp nháy
  static const String onvifSwitch = '237'; // Bật/tắt ONVIF
  static const String ipAddress = '240'; // Địa chỉ IP
  static const String isSDCard = '110'; // status Thẻ SD
}

class TuyaCameraEntity {
  // Core properties
  final String devId;
  final String name;
  final String iconUrl;
  final bool isOnline;
  final bool? isPrivateMode;
  final String? thumbnailPath; // 🆕 Thêm field thumbnail
  final List<TuyaGroupEntity>? groups;
  final List<TuyaGroupEntity>? sharedGroups; // 🆕 Thêm field sharedGroups
  final String? cloudStorage;
  // Status properties
  final bool? isCloudOnline;
  final bool? isLocalOnline;
  final bool? isShare;

  // Configuration properties
  final Map<String, dynamic> dps;
  final Map<String, dynamic> dpCodes;
  final String? productId;
  final String? category;
  final String? categoryCode;

  // Network properties
  final String? ip;
  final String? mac;
  final String? localKey;
  final String? uuid;

  // Location & organization properties
  final int? roomId;
  final int? homeId;
  final String? timezoneId;
  final String? nodeId;
  final String? parentId;
  final String? devKey;
  final int? homeDisplayOrder;
  final String? latitude;
  final String? longitude;
  final String? remarkName;
  // Technical properties
  final int? sharedTime;
  final int? accessType;

  final List<Map<String, dynamic>> schema;
  final String? cadv;
  final String? productVer;
  final String? uiName;
  final String? uiId;
  final String? pv;
  final String? verSw; // 🆕 Firmware version
  final bool? supportGroup;
  final String? gwType;
  final String? dpName;

  const TuyaCameraEntity({
    required this.devId,
    required this.name,
    required this.iconUrl,
    required this.isOnline,
    this.isCloudOnline,
    this.isLocalOnline,
    this.isShare,
    this.thumbnailPath, // 🆕 Thêm vào constructor
    this.dps = const <String, dynamic>{},
    this.dpCodes = const <String, dynamic>{},
    this.productId,
    this.category,
    this.categoryCode,
    this.ip,
    this.mac,
    this.localKey,
    this.uuid,
    this.roomId,
    this.homeId,
    this.timezoneId,
    this.nodeId,
    this.parentId,
    this.devKey,
    this.homeDisplayOrder,
    this.sharedTime,
    this.accessType,
    // this.schema,
    this.schema = const <Map<String, dynamic>>[],
    this.cadv,
    this.productVer,
    this.uiName,
    this.uiId,
    this.pv,
    this.verSw, // 🆕 Firmware version
    this.latitude,
    this.longitude,
    this.supportGroup,
    this.gwType,
    this.dpName,
    this.isPrivateMode,
    this.groups,
    this.sharedGroups,
    this.remarkName, // 🆕 Thêm vào constructor
    this.cloudStorage,
  });

  // DP State Getters - Sử dụng generic helper method
  bool? get isMotionTrackingEnabled => _getDpBoolValue(DpCodes.motionTracking);
  bool? get isMotionSwitchEnabled => _getDpBoolValue(DpCodes.motionSwitch);
  bool? get isPrivateModeEnabled => _getDpBoolValue(DpCodes.basicPrivate);
  bool? get isAlarmEnabled => _getDpBoolValue(DpCodes.alarm);
  bool? get isFloodlightEnabled => _getDpBoolValue(DpCodes.floodlightSwitch);
  bool? get isAwakeWireless => _getDpBoolValue(DpCodes.wirelessAwake);
  bool? get isFlipBasic => _getDpBoolValue(DpCodes.basicFlip);

  bool? get isIndicatorEnabled => _getDpBoolValue(DpCodes.basicIndicator);
  bool? get isOsdEnabled => _getDpBoolValue(DpCodes.basicOsd);
  bool? get isWdrEnabled => _getDpBoolValue(DpCodes.basicWdr);
  bool? get isAutoSirenEnabled => _getDpBoolValue(DpCodes.ipcAutoSiren);
  bool? get isDecibelSwitchEnabled => _getDpBoolValue(DpCodes.decibelSwitch);
  bool? get isCruiseStatus => _getDpBoolValue(DpCodes.cruiseStatus);

  bool? get isLightEnabled => _getDpBoolValue(DpCodes.turnOnOffLight);
  bool? get isMotionAreaSwitchEnabled => _getDpBoolValue(DpCodes.motionAreaSwitch);
  bool? get isHumanoidFilterEnabled => _getDpBoolValue(DpCodes.humanoidFilter);
  bool? get isCruiseSwitchEnabled => _getDpBoolValue(DpCodes.cruiseSwitch);
  bool? get isShimmerEnabled => _getDpBoolValue(DpCodes.basicShimmer);
  bool? get isOnvifSwitchEnabled => _getDpBoolValue(DpCodes.onvifSwitch);
  bool? get isSdCard => _getDpBoolValue(DpCodes.isSDCard);
  bool? get hasBattery => dps.containsKey('145') || schema.any((s) => s['id']?.toString() == '145');

  /// Kiểm tra thiết bị có DP 145 (battery/power) thực sự tồn tại trong dps
  /// Sử dụng getter này để tránh polling DP 145 cho thiết bị không hỗ trợ
  bool get hasActualBatteryDp => dps.containsKey('145');

  /// Kiểm tra thiết bị có dùng pin/năng lượng thấp không
  /// ⚠️ LƯU Ý: Getter này có thể trả về true dựa trên schema/category,
  /// ngay cả khi DP 145 chưa có trong dps. Để kiểm tra chính xác,
  /// sử dụng [hasActualBatteryDp] thay thế.
  bool get isLowPowerDevice {
    // Ưu tiên: Kiểm tra DPS thực tế trước (chính xác nhất)
    if (dps.containsKey('149') || dps.containsKey('145')) return true;

    // Fallback: Kiểm tra schema (có thể false positive nếu DP chưa được khởi tạo)
    if (schema.any((s) => s['id']?.toString() == '149' || s['id']?.toString() == '145')) return true;

    // Fallback: Kiểm tra theo Category (có thể false positive)
    final cat = (category ?? '').toLowerCase();
    final catCode = (categoryCode ?? '').toLowerCase();
    if (cat == 'bf' || cat == 'sp' || cat == 'dv' || catCode.contains('4g')) return true;

    return false;
  }

  /// Kiểm tra thiết bị có phải là camera 4G không
  bool get is4GDevice {
    final cat = (category ?? '').toLowerCase();
    final catCode = (categoryCode ?? '').toLowerCase();
    return cat == 'sp' || catCode.contains('4g') || catCode.contains('nb-iot') || catCode == 'dghsxj';
  }

  // Helper methods
  bool? _getDpBoolValue(String dpCode) {
    return TuyaDataConverter.safeBoolConversion(dps[dpCode]);
  }

  // String? _getDpStringValue(String dpCode) {
  //   return TuyaDataConverter.safeStringConversion(dps[dpCode]);
  // }

  // int? _getDpIntValue(String dpCode) {
  //   return TuyaDataConverter.safeIntConversion(dps[dpCode]);
  // }

  // Computed properties
  bool get hasValidId => devId.isNotEmpty;
  bool get hasValidName => name.isNotEmpty;
  bool get isFullyOnline => isOnline && (isCloudOnline ?? false) && (isLocalOnline ?? false);
  bool get hasNetworkInfo => ip != null && mac != null;
  bool get hasLocationInfo => latitude != null && longitude != null;

  // Factory constructor update
  factory TuyaCameraEntity.fromMap(Map<String, dynamic> map) {
    return TuyaCameraEntity(
      devId: map['devId']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      iconUrl: map['iconUrl']?.toString() ?? '',
      isOnline: TuyaDataConverter.safeBoolConversion(map['isOnline']) ?? false,
      groups: (map['groupList'] as List?)?.map((g) => TuyaGroupEntity.fromMap(Map<String, dynamic>.from(g))).toList(),
      sharedGroups:
          (map['sharedGroupList'] as List?)
              ?.map((g) => TuyaGroupEntity.fromMap(Map<String, dynamic>.from(g)))
              .toList(), // 🆕 Thêm parse sharedGroupList
      thumbnailPath: TuyaDataConverter.safeStringConversion(map['thumbnailPath']), // 🆕
      isCloudOnline: TuyaDataConverter.safeBoolConversion(map['isCloudOnline']),
      isLocalOnline: TuyaDataConverter.safeBoolConversion(map['isLocalOnline']),
      isShare: TuyaDataConverter.safeBoolConversion(map['isShare']),
      dps: TuyaDataConverter.safeDpsConversion(map['dps']),
      dpCodes: TuyaDataConverter.safeDpsConversion(map['dpCodes']),
      productId: TuyaDataConverter.safeStringConversion(map['productId']),
      category: TuyaDataConverter.safeStringConversion(map['category']),
      categoryCode: TuyaDataConverter.safeStringConversion(map['categoryCode']),
      ip: TuyaDataConverter.safeStringConversion(map['ip']),
      mac: TuyaDataConverter.safeStringConversion(map['mac']),
      localKey: TuyaDataConverter.safeStringConversion(map['localKey']),
      uuid: TuyaDataConverter.safeStringConversion(map['uuid']),
      roomId: TuyaDataConverter.safeIntConversion(map['roomId']),
      remarkName: TuyaDataConverter.safeStringConversion(map['remarkName']),
      homeId: TuyaDataConverter.safeIntConversion(map['homeId']),
      timezoneId: TuyaDataConverter.safeStringConversion(map['timezoneId']),
      nodeId: TuyaDataConverter.safeStringConversion(map['nodeId']),
      parentId: TuyaDataConverter.safeStringConversion(map['parentId']),
      devKey: TuyaDataConverter.safeStringConversion(map['devKey']),
      homeDisplayOrder: TuyaDataConverter.safeIntConversion(map['homeDisplayOrder']),
      sharedTime: TuyaDataConverter.safeIntConversion(map['sharedTime']),
      accessType: TuyaDataConverter.safeIntConversion(map['accessType']),
      schema: TuyaDataConverter.safeSchemaConversion(map['schema']),
      cadv: TuyaDataConverter.safeStringConversion(map['cadv']),
      productVer: TuyaDataConverter.safeStringConversion(map['productVer']),
      uiName: TuyaDataConverter.safeStringConversion(map['uiName']),
      uiId: TuyaDataConverter.safeStringConversion(map['uiId']),
      pv: TuyaDataConverter.safeStringConversion(map['pv']),
      latitude: TuyaDataConverter.safeStringConversion(map['latitude']),
      longitude: TuyaDataConverter.safeStringConversion(map['longitude']),
      supportGroup: TuyaDataConverter.safeBoolConversion(map['supportGroup']),
      gwType: TuyaDataConverter.safeStringConversion(map['gwType']),
      dpName: TuyaDataConverter.safeStringConversion(map['dpName']),
      isPrivateMode: TuyaDataConverter.safeBoolConversion(map['isPrivateMode']),
      cloudStorage: TuyaDataConverter.safeStringConversion(map['cloudStorage']),
    );
  }

  // Copy with method
  TuyaCameraEntity copyWith({
    String? devId,
    String? name,
    String? iconUrl,
    bool? isOnline,
    bool? isCloudOnline,
    bool? isLocalOnline,
    bool? isShare,
    String? thumbnailPath, // 🆕 Thêm vào copyWith
    Map<String, dynamic>? dps,
    Map<String, dynamic>? dpCodes,
    String? productId,
    String? category,
    String? categoryCode,
    String? ip,
    String? mac,
    String? localKey,
    String? uuid,
    int? roomId,
    int? homeId,
    String? timezoneId,
    String? nodeId,
    String? parentId,
    String? devKey,
    int? homeDisplayOrder,
    int? sharedTime,
    int? accessType,
    List<Map<String, dynamic>>? schema,
    String? cadv,
    String? productVer,
    String? uiName,
    String? uiId,
    String? pv,
    String? latitude,
    String? longitude,
    bool? supportGroup,
    String? gwType,
    String? dpName,
    bool? isPrivateMode,
    List<TuyaGroupEntity>? groups,
    List<TuyaGroupEntity>? sharedGroups, // 🆕 Thêm vào copyWith
    String? remarkName,
    String? cloudStorage,
  }) {
    return TuyaCameraEntity(
      devId: devId ?? this.devId,
      name: name ?? this.name,
      iconUrl: iconUrl ?? this.iconUrl,
      isOnline: isOnline ?? this.isOnline,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath, // 🆕
      isCloudOnline: isCloudOnline ?? this.isCloudOnline,
      isLocalOnline: isLocalOnline ?? this.isLocalOnline,
      isShare: isShare ?? this.isShare,
      dps: dps ?? this.dps,
      dpCodes: dpCodes ?? this.dpCodes,
      productId: productId ?? this.productId,
      category: category ?? this.category,
      categoryCode: categoryCode ?? this.categoryCode,
      ip: ip ?? this.ip,
      mac: mac ?? this.mac,
      localKey: localKey ?? this.localKey,
      uuid: uuid ?? this.uuid,
      roomId: roomId ?? this.roomId,
      homeId: homeId ?? this.homeId,
      remarkName: remarkName ?? remarkName,

      timezoneId: timezoneId ?? this.timezoneId,
      nodeId: nodeId ?? this.nodeId,
      parentId: parentId ?? this.parentId,
      devKey: devKey ?? this.devKey,
      homeDisplayOrder: homeDisplayOrder ?? this.homeDisplayOrder,
      sharedTime: sharedTime ?? this.sharedTime,
      accessType: accessType ?? this.accessType,
      schema: schema ?? this.schema,
      cadv: cadv ?? this.cadv,
      productVer: productVer ?? this.productVer,
      uiName: uiName ?? this.uiName,
      uiId: uiId ?? this.uiId,
      pv: pv ?? this.pv,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      supportGroup: supportGroup ?? this.supportGroup,
      gwType: gwType ?? this.gwType,
      dpName: dpName ?? this.dpName,
      isPrivateMode: isPrivateMode ?? this.isPrivateMode,
      groups: groups ?? this.groups,
      sharedGroups: sharedGroups ?? this.sharedGroups, // 🆕 Thêm vào copyWith
      cloudStorage: cloudStorage ?? this.cloudStorage,
    );
  }

  // Equality and hashCode
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TuyaCameraEntity && other.devId == devId;
  }

  @override
  int get hashCode => devId.hashCode;

  // toString method
  @override
  String toString() {
    return 'TuyaCameraEntity('
        'devId: $devId, '
        'name: $name, '
        'isOnline: $isOnline, '
        'isPrivateMode: $isPrivateModeEnabled, '
        'thumbnailPath: $thumbnailPath, '
        'motionSwitch: $isMotionSwitchEnabled, '
        'flipBasic $isFlipBasic'
        'floodlight: $isFloodlightEnabled, '
        'wirelessAwake: $isAwakeWireless, '
        'alarm: $isAlarmEnabled, '
        'motionTracking: $isMotionTrackingEnabled'
        'iconUrl: $iconUrl, '
        'isCloudOnline: $isCloudOnline, '
        'isLocalOnline: $isLocalOnline, '
        'isShare: $isShare, '
        'dps: $dps, '
        'productId: $productId, '
        'category: $category, '
        'ip: $ip, '
        'mac: $mac, '
        'localKey: $localKey, '
        'uuid: $uuid, '
        'roomId: $roomId, '
        'remarkName: $remarkName, '
        'homeId: $homeId, '
        'timezoneId: $timezoneId, '
        'nodeId: $nodeId, '
        'parentId: $parentId, '
        'devKey: $devKey, '
        'homeDisplayOrder: $homeDisplayOrder, '
        ')';
  }
}
