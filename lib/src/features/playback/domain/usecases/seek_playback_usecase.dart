import 'package:camera_app/src/features/playback/domain/repositories/playback_repository.dart';

class SeekPlayback {
  final PlaybackRepository repo;
  SeekPlayback(this.repo);

  Future<void> call(String did, int seekTime) {
    return repo.seekPlayback(did, seekTime);
  }
}
