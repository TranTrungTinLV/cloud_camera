import 'package:camera_app/src/features/videos/domain/repositories/ptz_preset_repository.dart';

class CheckSupportCollectionPointUseCase {
  final PTZPresetRepository repository;

  CheckSupportCollectionPointUseCase(this.repository);

  Future<bool> call(String did) {
    return repository.isSupportCollectionPoint(did);
  }
}
