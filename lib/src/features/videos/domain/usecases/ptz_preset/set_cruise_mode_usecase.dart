import 'package:camera_app/src/features/videos/domain/repositories/ptz_preset_repository.dart';

class SetCruiseModeUseCase {
  final PTZPresetRepository repo;
  SetCruiseModeUseCase(this.repo);

  Future<void> call() => repo.stopCruise();
}
