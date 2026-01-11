import '../entities/ble_device.dart';
import '../repositories/ble_device_repository.dart';

class ConnectBleDeviceUseCase {
  final BleDeviceRepository repository;
  ConnectBleDeviceUseCase(this.repository);

  Future<void> call(BleDevice device, Map<String, dynamic> params) {
    return repository.connectDevice(device, params);
  }
}
