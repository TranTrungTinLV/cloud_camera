import '../repositories/ble_device_repository.dart';

class StopBleScanUseCase {
  final BleDeviceRepository repository;
  StopBleScanUseCase(this.repository);

  Future<void> call() => repository.stopScan();
}
