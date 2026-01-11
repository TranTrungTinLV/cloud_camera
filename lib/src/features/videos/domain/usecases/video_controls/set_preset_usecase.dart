import 'package:camera_app/src/features/videos/domain/repositories/ptz_preset_repository.dart';

class SetPresetUseCase {
  final PTZPresetRepository repository;

  SetPresetUseCase(this.repository);

  Future<void> call(String did, int channel, String name) {
    return repository.setPreset(did, channel, name);
  }
}
