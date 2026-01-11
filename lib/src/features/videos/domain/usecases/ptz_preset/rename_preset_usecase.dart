import 'package:camera_app/src/features/videos/domain/entities/preset_item.dart';
import 'package:camera_app/src/features/videos/domain/repositories/ptz_preset_repository.dart';

class RenamePresetUseCase {
  final PTZPresetRepository repository;

  RenamePresetUseCase(this.repository);

  Future<void> call(String did, PresetItem item, String newName) {
    return repository.renamePreset(did, item, newName);
  }
}
