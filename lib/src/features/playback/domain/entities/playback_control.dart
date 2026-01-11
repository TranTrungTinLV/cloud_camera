import 'dart:typed_data';

class PlaybackControlResultEnitity {
  final bool isSuccess;
  final String result; // "ok", "auth_failure", etc.

  PlaybackControlResultEnitity({required this.isSuccess, required this.result});
}

enum PlaybackSpeed { x1, x2, x4, x8 }

class PlaybackControlEntity {
  PlaybackControlEntity({
    this.speed,
    this.iconPlayBack,
    this.iconPlayBack2,
    required this.labelPlayBack,
    this.isActive = false,
    this.onTap,
  });
  final Object? iconPlayBack;
  final Object? iconPlayBack2;
  final PlaybackSpeed? speed;
  final String labelPlayBack;
  final bool isActive;
  final VoidCallback? onTap;
}

typedef VoidCallback = void Function();

class LocalRecordResultEntity {
  final bool isSuccess;
  final String? mp4FilePath;
  final int? progress;

  LocalRecordResultEntity({required this.isSuccess, this.mp4FilePath, this.progress});
}

class AudioRecordPlayBackEntity {
  final String did;
  final int channel;
  final bool isPlayControl;
  AudioRecordPlayBackEntity({required this.did, required this.channel, this.isPlayControl = false});
}

class SnapshotEntity {
  final Uint8List imageData;
  final int width;
  final int height;

  SnapshotEntity({required this.imageData, required this.width, required this.height});
}

class PlayBackSpeedEntity {
  final String did;
  final int speed;
  final String timeStr;

  PlayBackSpeedEntity({required this.speed, required this.did, required this.timeStr});
}

class ChangePlayBackSpeedEntity {
  final String did;
  final int speed;
  final String channel;

  ChangePlayBackSpeedEntity({required this.speed, required this.did, required this.channel});
}
