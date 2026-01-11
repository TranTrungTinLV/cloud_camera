// lib/src/features/playback/data/repositories/playback_repository_impl.dart

import 'package:camera_app/src/features/alert_message/domain/entities/available_day_entity.dart';
import 'package:camera_app/src/features/playback/domain/entities/playback_control.dart';

import '../../domain/repositories/playback_repository.dart';
import '../datasources/playback_remote_data_source.dart';

class PlaybackRepositoryListImpl implements PlaybackRepository {
  final PlaybackRemoteDataSource remoteDataSource;

  PlaybackRepositoryListImpl({required this.remoteDataSource});

  @override
  Future<void> seekPlayback(String did, int seekTime) async {
    // print("⏩ Seek playback $did to $seekTime");
    await remoteDataSource.seekTo(did, seekTime);
  }

  @override
  Future<void> setPlaybackSpeed(String did, int speed) async {
    print("⚡ Change playback speed for $did to $speed ");
    return remoteDataSource.setPlaybackSpeed(did, speed.toInt());
  }

  @override
  Future<void> closePlayback(String did, int channel) async {
    print("🛑 Close playback for $did | channel: $channel");
    return remoteDataSource.stopPlayback(did);
  }

  @override
  Future<AudioRecordPlayBackEntity> getAudioRecordPlayback({
    required String did,
    required int channel,
    required bool isPlayControl,
    required int mute,
  }) {
    return remoteDataSource.getAudioRecordPlayback(
      did: did,
      channel: channel,
      isPlayControl: isPlayControl,
      mute: mute,
    );
  }

  @override
  Future<void> pausePlayback(String did) {
    // TODO: implement pausePlayback
    return remoteDataSource.pausePlayback(did);
  }

  @override
  Future<void> resumePlayback(String did) {
    // TODO: implement resumePlayback
    return remoteDataSource.resumePlayback(did);
  }

  @override
  Future<AvailableDayEntity> getAvailableDays(String devId, int year, int month) async {
    return remoteDataSource.getPlaybackDays(devId, year, month);
  }

  // Alert message methods removed

  @override
  Future<List<int>> getSupportedSpeeds(String devId) {
    // TODO: implement getSupportedSpeeds
    return remoteDataSource.getSupportedSpeeds(devId);
  }

  // Alert message methods removed
}
