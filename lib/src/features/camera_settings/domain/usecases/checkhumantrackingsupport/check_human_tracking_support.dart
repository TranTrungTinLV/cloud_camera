import 'package:camera_app/src/features/camera_settings/domain/repositories/motion_tracking_repository.dart';

class CheckHumanTrackingSupport {
  final MotionTrackingRepository repository;
  CheckHumanTrackingSupport(this.repository);
  Future<bool> call(String did) => repository.checkHumanTrackingSupport(did);
}

class StartTracking {
  final MotionTrackingRepository repository;
  StartTracking(this.repository);
  Future<void> call(String did) => repository.startTracking(did);
}

class StopTracking {
  final MotionTrackingRepository repository;
  StopTracking(this.repository);
  Future<void> call(String did) => repository.stopTracking(did);
}

class SetPresetPosition {
  final MotionTrackingRepository repository;
  SetPresetPosition(this.repository);
  Future<void> call(String did, int channel, int presetId) => repository.setPresetPosition(did, channel, presetId);
}

class GoToPreset {
  final MotionTrackingRepository repository;
  GoToPreset(this.repository);
  Future<void> call(String did, int channel, int presetId, int minute) =>
      repository.goToPreset(did, channel, presetId, minute);
}

class PtzMove {
  final MotionTrackingRepository repository;
  PtzMove(this.repository);
  Future<void> call(String did, int channel, String direction, int speed, Duration durationMs) =>
      repository.ptzMove(did, channel, direction, speed, durationMs);
}
