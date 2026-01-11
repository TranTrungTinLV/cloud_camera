import 'package:camera_app/src/features/playback/domain/entities/playback_control.dart';
import 'package:camera_app/src/features/playback/domain/repositories/playback_repository.dart';

class ToggleAudioPlaybackUseCase {
  final PlaybackRepository repository;

  ToggleAudioPlaybackUseCase(this.repository);

  Future<AudioRecordPlayBackEntity> call({
    required String did,
    required int channel,
    required bool isPlayControl,
    required int mute,
  }) {
    return repository.getAudioRecordPlayback(
      did: did,
      channel: channel,
      isPlayControl: isPlayControl,
      mute: mute, // 👈 truyền xuống
    );
  }
}
