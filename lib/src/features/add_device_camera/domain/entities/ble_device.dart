/// Entity đại diện cho thiết bị BLE được scan
/// Theo cấu trúc ScanDeviceBean của Tuya SDK
class BleDevice {
  final String uuid;
  final String mac;
  final String productId;
  final int deviceType;
  final String configType;
  final String address;

  // Thông tin từ cloud (sau khi gọi getDeviceInfo)
  final String? name;
  final String? iconUrl;

  // Flags từ ScanDeviceBean
  final int flag;
  final bool isBind;
  final bool isSupport5G;
  final bool isShared;
  final bool supportBleOnlyPairing;  // Hỗ trợ pairing qua BLE nếu WiFi không khả dụng
  final bool requireQrScan;           // Yêu cầu scan QR để pairing

  /// True nếu là thiết bị BLE thuần (không cần WiFi)
  bool get isPureBle =>
      deviceType == 200 || deviceType == 300 || deviceType == 400;

  /// True nếu là thiết bị combo (BLE + WiFi)
  bool get isComboDevice =>
      configType == 'config_type_wifi' ||
      deviceType == 301 || deviceType == 304 ||
      deviceType == 401 || deviceType == 404;

  BleDevice({
    required this.uuid,
    required this.mac,
    required this.productId,
    required this.deviceType,
    required this.configType,
    required this.address,
    this.name,
    this.iconUrl,
    this.flag = 0,
    this.isBind = false,
    this.isSupport5G = false,
    this.isShared = false,
    this.supportBleOnlyPairing = false,
    this.requireQrScan = false,
  });

  /// Tạo từ map (nhận từ native)
  factory BleDevice.fromMap(Map<String, dynamic> map) {
    return BleDevice(
      uuid: map['uuid'] ?? '',
      mac: map['mac'] ?? '',
      productId: map['productId'] ?? '',
      deviceType: (map['deviceType'] as num?)?.toInt() ?? 0,
      configType: map['configType'] ?? '',
      address: map['address'] ?? '',
      name: map['name'],
      iconUrl: map['icon'] ?? map['iconUrl'],
      flag: (map['flag'] as num?)?.toInt() ?? 0,
      isBind: map['isBind'] ?? false,
      isSupport5G: map['isSupport5G'] ?? false,
      isShared: map['isShared'] ?? false,
      supportBleOnlyPairing: map['supportBleOnlyPairing'] ?? false,
      requireQrScan: map['requireQrScan'] ?? false,
    );
  }

  /// Chuyển thành map để gửi đến native
  Map<String, dynamic> toMap() {
    return {
      'uuid': uuid,
      'mac': mac,
      'productId': productId,
      'deviceType': deviceType,
      'configType': configType,
      'address': address,
      'name': name,
      'iconUrl': iconUrl,
      'flag': flag,
    };
  }

  /// Copy với thông tin mới (sau khi getDeviceInfo)
  BleDevice copyWith({
    String? name,
    String? iconUrl,
  }) {
    return BleDevice(
      uuid: uuid,
      mac: mac,
      productId: productId,
      deviceType: deviceType,
      configType: configType,
      address: address,
      name: name ?? this.name,
      iconUrl: iconUrl ?? this.iconUrl,
      flag: flag,
      isBind: isBind,
      isSupport5G: isSupport5G,
      isShared: isShared,
      supportBleOnlyPairing: supportBleOnlyPairing,
      requireQrScan: requireQrScan,
    );
  }

  @override
  String toString() {
    return 'BleDevice(uuid: $uuid, name: $name, productId: $productId, '
           'deviceType: $deviceType, isPureBle: $isPureBle, isCombo: $isComboDevice)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BleDevice && other.uuid == uuid;
  }

  @override
  int get hashCode => uuid.hashCode;
}
