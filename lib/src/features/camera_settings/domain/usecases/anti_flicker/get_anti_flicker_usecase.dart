import 'package:camera_app/src/features/camera_settings/domain/entities/anti_flicker_entity.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/night_view_repository.dart';

class GetAntiFlickerUseCase {
  final NightViewRepository repository;

  GetAntiFlickerUseCase(this.repository);

  Future<AntiFlickerEntity> call(String deviceId) {
    return repository.getAntiFlicker(deviceId);
  }
}
