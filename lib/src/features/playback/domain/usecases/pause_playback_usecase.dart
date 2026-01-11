import 'package:camera_app/src/features/playback/domain/repositories/playback_repository.dart';

class PausePlaybackUseCase {
  final PlaybackRepository remote;

  PausePlaybackUseCase(this.remote);

  Future<void> call(String did) => remote.pausePlayback(did);
}
