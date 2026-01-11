import 'package:camera_app/src/features/videos/domain/repositories/ptz_preset_repository.dart';
import 'package:camera_app/src/features/videos/domain/entities/preset_item.dart';

class DeletePresetUseCase {
  final PTZPresetRepository repository;

  DeletePresetUseCase(this.repository);

  Future<void> call(String did, List<PresetItem> items) {
    return repository.deletePreset(did, items);
  }
}
