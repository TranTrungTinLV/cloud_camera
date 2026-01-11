import '../entities/ble_device.dart';
import '../repositories/ble_device_repository.dart';

class ScanBleDevicesUseCase {
  final BleDeviceRepository repository;
  ScanBleDevicesUseCase(this.repository);

  Stream<List<BleDevice>> call() => repository.scanDevices();
}
