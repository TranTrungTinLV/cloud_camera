class BleDeviceModel {
  final String uuid;
  final String mac;
  final String productId;
  final int deviceType;
  final String configType;
  final String address;
  // final bool isActive;
  // final int bleType;

  BleDeviceModel({
    required this.uuid,
    required this.mac,
    required this.productId,
    required this.deviceType,
    required this.configType,
    required this.address,
    // required this.isActive,
    // required this.bleType,
  });

  factory BleDeviceModel.fromMap(Map<String, dynamic> map) {
    return BleDeviceModel(
      uuid: map['uuid'] ?? '',
      mac: map['mac'] ?? '',
      productId: map['productId'] ?? map['productKey'] ?? '',
      deviceType:
          (map['deviceType'] is int)
              ? map['deviceType'] as int
              : int.tryParse(map['deviceType']?.toString() ?? '') ?? 0,
      configType: map['configType'] ?? '',
      address: map['address'] ?? '',
      // isActive: map['isActive'] ?? false,
      // bleType: map['bleType'] ?? 0,
    );
  }
}
