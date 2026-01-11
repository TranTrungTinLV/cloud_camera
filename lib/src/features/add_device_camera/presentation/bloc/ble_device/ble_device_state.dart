import '../../../domain/entities/ble_device.dart';

abstract class BleDeviceState {}

/// Trạng thái ban đầu
class BleDeviceInitial extends BleDeviceState {}

/// Đang scan thiết bị
class BleDeviceScanning extends BleDeviceState {}

/// Scan thành công, có danh sách thiết bị
class BleDeviceScanSuccess extends BleDeviceState {
  final List<BleDevice> devices;
  BleDeviceScanSuccess(this.devices);
}

/// Scan thất bại
class BleDeviceScanFailure extends BleDeviceState {
  final String message;
  BleDeviceScanFailure(this.message);
}

/// Đang kết nối/pairing thiết bị
class BleDeviceConnecting extends BleDeviceState {
  final BleDevice device;
  BleDeviceConnecting(this.device);
}

/// Pairing thành công
class BleDeviceConnectSuccess extends BleDeviceState {
  final Map<String, dynamic> result;
  BleDeviceConnectSuccess(this.result);
}

/// Pairing thất bại
class BleDeviceConnectFailure extends BleDeviceState {
  final String message;
  final int? errorCode;
  final String? errorDetail;
  BleDeviceConnectFailure(this.message, {this.errorCode, this.errorDetail});
}

/// Đã lấy được thông tin thiết bị từ cloud
class BleDeviceInfoLoaded extends BleDeviceState {
  final BleDevice device;
  BleDeviceInfoLoaded(this.device);
}

/// Trạng thái online của thiết bị
class BleDeviceOnlineStatus extends BleDeviceState {
  final String devId;
  final bool isBleLocalOnline;
  final bool isCloudOnline;
  BleDeviceOnlineStatus({
    required this.devId,
    required this.isBleLocalOnline,
    required this.isCloudOnline,
  });

  bool get isOnline => isBleLocalOnline || isCloudOnline;
}

/// Đang kết nối đến thiết bị offline
class BleDeviceReconnecting extends BleDeviceState {
  final String devId;
  BleDeviceReconnecting(this.devId);
}

/// Kết nối lại thành công
class BleDeviceReconnectSuccess extends BleDeviceState {
  final String devId;
  BleDeviceReconnectSuccess(this.devId);
}

/// Kết nối lại thất bại
class BleDeviceReconnectFailure extends BleDeviceState {
  final String devId;
  final String message;
  BleDeviceReconnectFailure(this.devId, this.message);
}
