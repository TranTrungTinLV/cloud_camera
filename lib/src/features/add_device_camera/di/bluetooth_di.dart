import '../data/datasources/ble_device_datasource.dart';
import '../presentation/bloc/ble_device/ble_device_bloc.dart';

/// Dependency Injection cho Bluetooth feature
class BluetoothDI {
  /// Tạo BleDeviceBloc với tất cả dependencies
  static BleDeviceBloc provideBleDeviceBloc() {
    final dataSource = BleDeviceDataSource();

    return BleDeviceBloc(
      dataSource: dataSource,
      pairingResultStream: dataSource.pairingResultStream(),
    );
  }
}
