import 'package:camera_app/src/features/camera_settings/domain/entities/device_cap_entity.dart';
import 'package:camera_app/src/features/camera_settings/domain/entities/frame_config_entity.dart';

abstract class FrameRateRepository {
  Future<void> setFrameRate(FrameRateConfig config);
  Future<double> getCurrentFrameRate(String deviceId, int channel);
  Future<DeviceCapEntity> getDeviceCapabilities(String deviceId);
}
