import 'package:camera_app/src/features/playback/domain/entities/playback_control.dart';

PlaybackSpeed getNextSpeed(PlaybackSpeed current) {
  switch (current) {
    case PlaybackSpeed.x1:
      return PlaybackSpeed.x2;
    case PlaybackSpeed.x2:
      return PlaybackSpeed.x4;
    case PlaybackSpeed.x4:
      return PlaybackSpeed.x8;
    case PlaybackSpeed.x8:
      return PlaybackSpeed.x1;
  }
}
