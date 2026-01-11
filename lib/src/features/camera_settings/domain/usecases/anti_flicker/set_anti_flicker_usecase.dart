import 'package:camera_app/src/features/camera_settings/domain/repositories/night_view_repository.dart';

class SetAntiFlickerUseCase {
  final NightViewRepository repository;

  SetAntiFlickerUseCase(this.repository);

  Future<void> call(String deviceId, String frequency) {
    return repository.setAntiFlicker(deviceId, frequency);
  }
}
