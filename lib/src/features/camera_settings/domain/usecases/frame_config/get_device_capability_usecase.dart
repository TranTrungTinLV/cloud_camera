import 'package:camera_app/src/features/camera_settings/domain/entities/device_cap_entity.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/frame_rate_repository.dart';

class GetDeviceCapabilityUseCase {
  final FrameRateRepository repo;

  GetDeviceCapabilityUseCase(this.repo);

  Future<DeviceCapEntity> call(String deviceId) {
    return repo.getDeviceCapabilities(deviceId);
  }
}
