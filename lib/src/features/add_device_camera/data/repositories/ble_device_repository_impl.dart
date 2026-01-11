import '../../domain/entities/ble_device.dart';
import '../../domain/repositories/ble_device_repository.dart';
import '../datasources/ble_device_datasource.dart';

class BleDeviceRepositoryImpl implements BleDeviceRepository {
  final BleDeviceDataSource dataSource;
  BleDeviceRepositoryImpl(this.dataSource);

  @override
  Stream<List<BleDevice>> scanDevices() async* {
    final List<BleDevice> devices = [];

    yield [];
    await for (final device in dataSource.scanDevices()) {
      if (!devices.any((d) => d.uuid == device.uuid)) {
        devices.add(device);
        yield List.of(devices);
      }
    }
  }

  @override
  Future<void> stopScan() => dataSource.stopScan();

  @override
  Future<void> connectDevice(BleDevice device, Map<String, dynamic> params) {
    return dataSource.connectDevice(params);
  }

  @override
  Stream<Map<String, dynamic>> pairingResultStream() {
    return dataSource.pairingResultStream();
  }
}
