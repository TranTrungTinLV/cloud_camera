import 'package:camera_app/src/features/playback/domain/repositories/playback_repository.dart';

class SetPlaybackSpeed {
  final PlaybackRepository repo;
  SetPlaybackSpeed(this.repo);

  Future<void> call(String did, int speed) {
    return repo.setPlaybackSpeed(did, speed);
  }
}
