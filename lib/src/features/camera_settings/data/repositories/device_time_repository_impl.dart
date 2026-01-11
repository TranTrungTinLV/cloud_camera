import 'package:camera_app/src/features/camera_settings/data/datasources/device_time_data_source.dart';
import 'package:camera_app/src/features/camera_settings/data/models/device_time_model.dart';
import 'package:camera_app/src/features/camera_settings/domain/entities/device_time.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/device_time_repository.dart';

class DeviceTimeRepositoryImpl implements DeviceTimeRepository {
  final DeviceTimeDataSource dataSource;

  DeviceTimeRepositoryImpl(this.dataSource);

  @override
  Future<bool> syncDeviceTime(DeviceTime deviceTime) async {
    // Chuyển đổi entity thành model nếu nó chưa phải là model
    final model =
        deviceTime is DeviceTimeModel
            ? deviceTime
            : DeviceTimeModel(
              dateTimeFormat: deviceTime.dateTimeFormat,
              timeFormat: deviceTime.timeFormat,
              systemTime: deviceTime.systemTime,
              dst: deviceTime.dst,
              deviceId: deviceTime.deviceId,
              timezone: deviceTime.timezone,
            );

    return await dataSource.syncDeviceTime(model);
  }

  @override
  String getCurrentFormattedTime() {
    return dataSource.getCurrentFormattedTime();
  }

  @override
  Future<DeviceTime?> getDeviceTime(String deviceId) async {
    return await dataSource.getDeviceTime(deviceId);
  }

  @override
  Future<int?> getDeviceTimezone(String deviceId) async {
    return await dataSource.getDeviceTimezone(deviceId);
  }

  @override
  Future<bool?> getDeviceDST(String deviceId) async {
    return await dataSource.getDeviceDST(deviceId);
  }

  @override
  Future<bool> syncWithPhoneTime(String deviceId, bool isDST, int timezone) async {
    return await dataSource.syncWithPhoneTime(deviceId, isDST, timezone);
  }
}
