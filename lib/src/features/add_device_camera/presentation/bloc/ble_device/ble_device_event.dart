import '../../../domain/entities/ble_device.dart';

abstract class BleDeviceEvent {}

/// Bắt đầu scan thiết bị BLE
class StartScanBleDevices extends BleDeviceEvent {
  final int timeout;
  StartScanBleDevices({this.timeout = 60000});
}

/// Dừng scan
class StopScanBleDevices extends BleDeviceEvent {}

/// Kết nối/Pairing thiết bị combo (BLE + WiFi)
class ConnectToBleDevice extends BleDeviceEvent {
  final BleDevice device;
  final Map<String, dynamic> params;
  ConnectToBleDevice(this.device, this.params);
}

/// Pairing thiết bị BLE thuần (không cần WiFi)
class ConnectPureBleDevice extends BleDeviceEvent {
  final BleDevice device;
  final int? homeId;
  final int timeout;
  ConnectPureBleDevice(this.device, {this.homeId, this.timeout = 60000});
}

/// Thiết bị được phát hiện trong quá trình scan
class BleDeviceDiscovered extends BleDeviceEvent {
  final List<BleDevice> devices;
  BleDeviceDiscovered(this.devices);
}

/// Kết quả pairing từ native
class BleDevicePairingResult extends BleDeviceEvent {
  final Map<String, dynamic> result;
  BleDevicePairingResult(this.result);
}

/// Lấy thông tin thiết bị từ cloud (tên, icon)
class GetDeviceInfoEvent extends BleDeviceEvent {
  final BleDevice device;
  GetDeviceInfoEvent(this.device);
}

/// Kết nối đến thiết bị BLE offline (đã pair trước đó)
class ConnectOfflineDeviceEvent extends BleDeviceEvent {
  final String devId;
  final int timeout;
  final bool forceConnect;
  ConnectOfflineDeviceEvent(this.devId, {this.timeout = 10000, this.forceConnect = false});
}

/// Ngắt kết nối thiết bị BLE
class DisconnectDeviceEvent extends BleDeviceEvent {
  final String devId;
  DisconnectDeviceEvent(this.devId);
}

/// Kiểm tra trạng thái online của thiết bị
class CheckDeviceOnlineEvent extends BleDeviceEvent {
  final String devId;
  CheckDeviceOnlineEvent(this.devId);
}
