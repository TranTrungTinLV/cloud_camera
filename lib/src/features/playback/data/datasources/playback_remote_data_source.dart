// lib/src/features/playback/data/datasources/playback_remote_data_source.dart

import 'package:camera_app/src/features/alert_message/domain/entities/available_day_entity.dart';
import 'package:camera_app/src/features/playback/domain/entities/playback_control.dart';
import 'package:camera_app/src/features/playback/domain/entities/playback_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

abstract class PlaybackRemoteDataSource {
  Future<AudioRecordPlayBackEntity> getAudioRecordPlayback({
    required String did,
    required int channel,
    required bool isPlayControl,
    required int mute, // 👈 thêm
  });
  Future<List<PlaybackListEntity>> getPlaybackSegments(String devId, DateTime date);
  Future<void> setPlaybackSpeed(String devId, int speed);
  Future<List<int>> getSupportedSpeeds(String devId);
  Future<void> pausePlayback(String did);
  Future<void> resumePlayback(String did);
  Future<void> seekTo(String did, int timestampInDay);
  Future<AvailableDayEntity> getPlaybackDays(String devId, int year, int month);
  Future<void> stopPlayback(String devId);

  // Alert Message moved to alert_message feature
}

class PlaybackRemoteDataSourceImpl implements PlaybackRemoteDataSource {
  @override
  Future<AudioRecordPlayBackEntity> getAudioRecordPlayback({
    required String did,
    required int channel,
    required bool isPlayControl,
    required int mute,
  }) async {
    debugPrint("🔊 Audio playback control: $isPlayControl | mute: $mute");

    // Gọi native side
    await MethodChannel("tuya_playback").invokeMethod("toggleMute", {
      "devId": did,
      "mute": mute, // 👈 SDK cần 1 (mute) hoặc 0 (unmute)
    });

    return AudioRecordPlayBackEntity(did: did, channel: channel, isPlayControl: isPlayControl);
  }

  @override
  Future<List<PlaybackListEntity>> getPlaybackSegments(String devId, DateTime date) async {
    final result = await MethodChannel('tuya_playback').invokeMethod('queryRecordTimeSliceByDay', {
      'devId': devId,
      'year': date.year,
      'month': date.month,
      'day': date.day,
    });

    final List<Map<String, dynamic>> segments =
        (result['items'] as List).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();

    return segments
        .map(
          (e) => PlaybackListEntity(
            startTime: DateTime.fromMillisecondsSinceEpoch((e['startTime'] as int) * 1000),
            endTime: DateTime.fromMillisecondsSinceEpoch((e['endTime'] as int) * 1000),
            recordType: e['videoType'] == 0 ? 'all' : 'event',
            did: '',
            channel: 0,
          ),
        )
        .toList();
  }

  @override
  Future<void> setPlaybackSpeed(String devId, int speed) async {
    // TODO: implement setPlaybackSpeed
    await MethodChannel('tuya_playback').invokeMethod('setPlaybackSpeed', {'devId': devId, 'speed': speed});
  }

  @override
  Future<List<int>> getSupportedSpeeds(String devId) async {
    // TODO: implement getSupportedSpeeds
    final result = await MethodChannel('tuya_playback').invokeMethod('getSupportedPlaybackSpeeds', {'devId': devId});
    return (result['supportedSpeeds'] as List).cast<int>();
  }

  @override
  Future<void> stopPlayback(String devId) async {
    // TODO: implement stopPlayback
    await MethodChannel('tuya_playback').invokeMethod('stopPlayback', {'devId': devId});
  }

  @override
  Future<void> pausePlayback(String did) async {
    debugPrint("⏸️ Gọi pause playback playback=$did");
    await const MethodChannel("tuya_playback").invokeMethod("pausePlayback", {"devId": did});
  }

  @override
  Future<void> resumePlayback(String did) async {
    debugPrint("▶️ Resume playback SDK for did=$did");
    MethodChannel("tuya_playback")
        .invokeMethod("resumePlayback", {"devId": did})
        .then((value) {
          print("✅ Flutter: Resume result = $value");
        })
        .catchError((e) {
          print("❌ Flutter: Resume failed: $e");
        });
  }

  @override
  Future<void> seekTo(String did, int timestampInDay) async {
    await MethodChannel("tuya_playback").invokeMethod("seekTo", {"devId": did, "timestamp": timestampInDay});
  }

  @override
  Future<AvailableDayEntity> getPlaybackDays(String devId, int year, int month) async {
    debugPrint("🔍 Gọi queryRecordDays với $year-$month của $devId");

    final result = await MethodChannel(
      "tuya_playback",
    ).invokeMethod('queryRecordDays', {'devId': devId, 'year': year, 'month': month});

    if (result is Map) {
      try {
        final rawDays = result['dataDays'];
        if (rawDays is List) {
          final days = rawDays.map((e) => int.parse(e.toString())).toList();
          return AvailableDayEntity(year: year, month: month, days: days);
        } else {
          throw Exception("❌ dataDays is not a List (got: ${rawDays.runtimeType})");
        }
      } catch (e) {
        throw Exception("❌ Failed to parse days list: $e");
      }
    } else {
      throw Exception("❌ Expected Map but got: ${result.runtimeType}");
    }
  }

  //! Alert Message
  // Removed all alert_message methods
}
