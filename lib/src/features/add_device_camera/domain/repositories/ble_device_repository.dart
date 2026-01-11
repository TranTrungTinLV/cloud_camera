import '../entities/ble_device.dart';

abstract class BleDeviceRepository {
  Stream<List<BleDevice>> scanDevices();
  Future<void> stopScan();
  Future<void> connectDevice(BleDevice device, Map<String, dynamic> params);
  Stream<Map<String, dynamic>> pairingResultStream();
}
