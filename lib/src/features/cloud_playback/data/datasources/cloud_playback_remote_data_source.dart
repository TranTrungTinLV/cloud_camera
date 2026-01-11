import 'package:flutter/services.dart';

import '../../domain/entities/cloud_playback_entity.dart';

abstract class CloudPlaybackRemoteDataSource {
  Future<bool> checkCloudSupport(String deviceId);
  Future<CloudState> fetchCloudState(String deviceId);
  Future<CloudState> loadCloudData(String deviceId);
  Future<List<CloudDayEntity>> reloadCloudDays(String deviceId);
  Future<List<CloudTimePieceEntity>> getCloudTimeline(String deviceId, int dayTimestamp);
  Future<List<CloudTimeEventEntity>> getCloudTimeEvents(
    String deviceId,
    int dayTimestamp, {
    int offset = 0,
    int limit = -1,
  });
  Future<void> playCloudVideo({
    required String deviceId,
    required int startTime,
    required int endTime,
    bool isEvent = false,
  });
  Future<void> pauseCloudVideo(String deviceId);
  Future<void> resumeCloudVideo(String deviceId);
  Future<void> stopCloudVideo(String deviceId);
  Future<void> setMute(String deviceId, bool mute);
  Future<bool> isMuted(String deviceId);
  Future<void> startRecord(String deviceId, {String? filePath});
  Future<void> stopRecord(String deviceId);
  Future<void> takeSnapshot(String deviceId, {String? filePath, String? thumbnailPath});
  Future<String> downloadCloudVideo({
    required String deviceId,
    required int startTime,
    required int duration,
  });
  Future<void> pauseDownload(String deviceId);
  Future<void> resumeDownload(String deviceId);
  Future<void> cancelDownload(String deviceId);
  Future<void> deleteCloudVideo({required String deviceId, required int startTime, required int duration});
  Future<void> deleteAllDayCloudVideo({required String deviceId, required int startTime, required int duration});
  Future<void> setPlaybackSpeed(String deviceId, int speed);
  Future<void> destroy(String deviceId);
}

class CloudPlaybackRemoteDataSourceImpl implements CloudPlaybackRemoteDataSource {
  static const _channel = MethodChannel('tuya_cloud_playback');

  @override
  Future<bool> checkCloudSupport(String deviceId) async {
    final result = await _channel.invokeMethod('checkCloudSupport', {'devId': deviceId});
    return result['isSupported'] as bool? ?? false;
  }

  @override
  Future<CloudState> fetchCloudState(String deviceId) async {
    final result = await _channel.invokeMethod('fetchCloudState', {'devId': deviceId});
    return CloudState.fromMap(Map<String, dynamic>.from(result));
  }

  @override
  Future<CloudState> loadCloudData(String deviceId) async {
    final result = await _channel.invokeMethod('loadCloudData', {'devId': deviceId});
    return CloudState.fromMap(Map<String, dynamic>.from(result));
  }

  @override
  Future<List<CloudDayEntity>> reloadCloudDays(String deviceId) async {
    final result = await _channel.invokeMethod('reloadCloudDays', {'devId': deviceId});
    final days = (result['cloudDays'] as List?) ?? [];
    return days.map((e) => CloudDayEntity.fromMap(Map<String, dynamic>.from(e))).toList();
  }

  @override
  Future<List<CloudTimePieceEntity>> getCloudTimeline(String deviceId, int dayTimestamp) async {
    final result = await _channel.invokeMethod('getCloudTimeline', {'devId': deviceId, 'dayTimestamp': dayTimestamp});
    final pieces = (result['timePieces'] as List?) ?? [];
    return pieces.map((e) => CloudTimePieceEntity.fromMap(Map<String, dynamic>.from(e))).toList();
  }

  @override
  Future<List<CloudTimeEventEntity>> getCloudTimeEvents(
    String deviceId,
    int dayTimestamp, {
    int offset = 0,
    int limit = -1,
  }) async {
    final result = await _channel.invokeMethod('getCloudTimeEvents', {
      'devId': deviceId,
      'dayTimestamp': dayTimestamp,
      'offset': offset,
      'limit': limit,
    });
    final events = (result['timeEvents'] as List?) ?? [];
    return events.map((e) => CloudTimeEventEntity.fromMap(Map<String, dynamic>.from(e))).toList();
  }

  @override
  Future<void> playCloudVideo({
    required String deviceId,
    required int startTime,
    required int endTime,
    bool isEvent = false,
  }) async {
    await _channel.invokeMethod('playCloudVideo', {
      'devId': deviceId,
      'startTime': startTime,
      'endTime': endTime,
      'isEvent': isEvent,
    });
  }

  @override
  Future<void> pauseCloudVideo(String deviceId) async {
    await _channel.invokeMethod('pauseCloudVideo', {'devId': deviceId});
  }

  @override
  Future<void> resumeCloudVideo(String deviceId) async {
    await _channel.invokeMethod('resumeCloudVideo', {'devId': deviceId});
  }

  @override
  Future<void> stopCloudVideo(String deviceId) async {
    await _channel.invokeMethod('stopCloudVideo', {'devId': deviceId});
  }

  @override
  Future<void> setMute(String deviceId, bool mute) async {
    await _channel.invokeMethod('setMute', {'devId': deviceId, 'mute': mute});
  }

  @override
  Future<bool> isMuted(String deviceId) async {
    final result = await _channel.invokeMethod('isMuted', {'devId': deviceId});
    return result['isMuted'] as bool? ?? true;
  }

  @override
  Future<void> startRecord(String deviceId, {String? filePath}) async {
    await _channel.invokeMethod('startCloudRecordLocalMP4', {
      'devId': deviceId,
      if (filePath != null) 'filePath': filePath,
    });
  }

  @override
  Future<void> stopRecord(String deviceId) async {
    await _channel.invokeMethod('stopCloudRecordLocalMP4', {'devId': deviceId});
  }

  @override
  Future<void> takeSnapshot(String deviceId, {String? filePath, String? thumbnailPath}) async {
    await _channel.invokeMethod('takeSnapshot', {
      'devId': deviceId,
      if (filePath != null) 'filePath': filePath,
      if (thumbnailPath != null) 'thumbnailPath': thumbnailPath,
    });
  }

  @override
  Future<String> downloadCloudVideo({
    required String deviceId,
    required int startTime,
    required int duration,
  }) async {
    final result = await _channel.invokeMethod('downloadCloudVideo', {
      'devId': deviceId,
      'startTime': startTime,
      'duration': duration,
    });
    return result['filePath'] as String? ?? '';
  }

  @override
  Future<void> pauseDownload(String deviceId) async {
    await _channel.invokeMethod('pauseDownload', {'devId': deviceId});
  }

  @override
  Future<void> resumeDownload(String deviceId) async {
    await _channel.invokeMethod('resumeDownload', {'devId': deviceId});
  }

  @override
  Future<void> cancelDownload(String deviceId) async {
    await _channel.invokeMethod('cancelDownload', {'devId': deviceId});
  }

  @override
  Future<void> deleteCloudVideo({required String deviceId, required int startTime, required int duration}) async {
    await _channel.invokeMethod('deleteCloudVideo', {'devId': deviceId, 'startTime': startTime, 'duration': duration});
  }

  @override
  Future<void> deleteAllDayCloudVideo({required String deviceId, required int startTime, required int duration}) async {
    await _channel.invokeMethod('deleteAllDayCloudVideo', {
      'devId': deviceId,
      'startTime': startTime,
      'duration': duration,
    });
  }

  @override
  Future<void> setPlaybackSpeed(String deviceId, int speed) async {
    await _channel.invokeMethod('setPlaybackSpeed', {'devId': deviceId, 'speed': speed});
  }

  @override
  Future<void> destroy(String deviceId) async {
    await _channel.invokeMethod('destroy', {'devId': deviceId});
  }
}
