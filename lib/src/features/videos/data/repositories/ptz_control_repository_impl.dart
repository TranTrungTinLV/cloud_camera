import 'package:camera_app/src/features/videos/data/models/device_capabilities.dart';
import 'package:camera_app/src/features/videos/domain/repositories/ptz_control_repository.dart';
import 'package:get_it/get_it.dart';

import '../datasources/ptz_control_remote_datasource.dart';

class PtzControlRepositoryImpl implements PtzControlRepository {
  final PtzControlRemoteDataSource dataSource;

  PtzControlRepositoryImpl({required this.dataSource});

  /// Factory constructor để tạo instance từ dependencies đã đăng ký
  factory PtzControlRepositoryImpl.fromDependencies() {
    return PtzControlRepositoryImpl(dataSource: GetIt.instance<PtzControlRemoteDataSource>());
  }

  @override
  Future<DeviceCapabilities> getDeviceCapabilities(String deviceId) async {
    final response = await dataSource.getDeviceCapabilities(deviceId);
    return DeviceCapabilities.fromJson(response);
  }

  @override
  Future<void> sendPtzCommand(
    String deviceId,
    String direction,
    String action, {
    int channel = 0,
    int speed = 5,
    int lastTime = 0,
  }) async {
    await dataSource.sendPtzCommand(deviceId, direction, action, channel: channel, speed: speed, lastTime: lastTime);
  }

  @override
  Future<void> zoomIn(String deviceId) async {
    await dataSource.zoomIn(deviceId);
  }

  @override
  Future<void> zoomOut(String deviceId) async {
    await dataSource.zoomOut(deviceId);
  }

  @override
  Future<void> zoomStop(String deviceId) async {
    await dataSource.zoomStop(deviceId);
  }
}
