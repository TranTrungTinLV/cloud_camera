import 'package:camera_app/src/features/camera_settings/domain/entities/frame_config_entity.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/frame_rate_repository.dart';

class SetFrameRateUseCase {
  final FrameRateRepository repository;
  SetFrameRateUseCase(this.repository);

  Future<void> call(FrameRateConfig config) => repository.setFrameRate(config);
}
