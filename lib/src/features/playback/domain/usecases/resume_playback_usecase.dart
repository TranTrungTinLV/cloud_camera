import 'package:camera_app/src/features/playback/domain/repositories/playback_repository.dart';

class ResumePlaybackUseCase {
  final PlaybackRepository remote;

  ResumePlaybackUseCase(this.remote);

  Future<void> call(String did) => remote.resumePlayback(did);
}
