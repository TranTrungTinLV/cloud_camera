import 'package:camera_app/src/features/camera_settings/data/datasources/frame_rate_data_source.dart';
import 'package:camera_app/src/features/camera_settings/domain/entities/device_cap_entity.dart';
import 'package:camera_app/src/features/camera_settings/domain/entities/frame_config_entity.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/frame_rate_repository.dart';

class FrameRateRepositoryImpl implements FrameRateRepository {
  final FrameRateRemoteDataSource remote;

  FrameRateRepositoryImpl(this.remote);

  @override
  Future<void> setFrameRate(FrameRateConfig config) {
    return remote.setFrameRate(config);
  }

  @override
  Future<double> getCurrentFrameRate(String deviceId, int channel) {
    return remote.getCurrentFrameRate(deviceId, channel);
  }

  @override
  Future<DeviceCapEntity> getDeviceCapabilities(String deviceId) {
    return remote.getDeviceCapabilities(deviceId);
  }
}
