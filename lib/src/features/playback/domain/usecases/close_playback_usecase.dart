import 'package:camera_app/src/features/playback/domain/repositories/playback_repository.dart';

class ClosePlaybackUseCase {
  final PlaybackRepository repo;
  ClosePlaybackUseCase(this.repo);

  Future<void> call(String did, int channel) {
    return repo.closePlayback(did, channel);
  }
}
