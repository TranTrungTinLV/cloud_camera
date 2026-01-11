import 'package:camera_app/src/features/videos/domain/repositories/ptz_preset_repository.dart';

class GetPresetListUseCase {
  final PTZPresetRepository repository;
  GetPresetListUseCase(this.repository);

  Future<List<Map<String, dynamic>>> call(String did, int channel) {
    return repository.getPresetList(did, channel);
  }
}
