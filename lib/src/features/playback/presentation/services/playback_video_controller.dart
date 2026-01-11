import 'package:flutter/services.dart';
import 'package:camera_app/src/features/playback/core/constants/playback_constants.dart';
import 'dart:io';

/// Service để quản lý video controls cho playback
class PlaybackVideoController {
  final MethodChannel _channel = const MethodChannel(PlaybackConstants.methodChannelName);

  // Video state
  int _currentClarity = PlaybackConstants.clarityHD;
  bool _isRecording = false;
  double? _videoBitRate;

  int get currentClarity => _currentClarity;
  bool get isRecording => _isRecording;
  double? get videoBitRate => _videoBitRate;

  /// Take screenshot from video
  Future<String?> takeSnapshot(String deviceId, {String? customPath}) async {
    try {
      // Generate default path if not provided
      final path = customPath ?? await _getDefaultSnapshotPath();

      final result = await _channel.invokeMethod('snapshot', {
        'devId': deviceId,
        'path': path,
      });

      return result as String?;
    } catch (e) {
      throw Exception('Failed to take snapshot: $e');
    }
  }

  /// Take snapshot with advanced config
  Future<String?> snapshotWithConfig(
    String deviceId, {
    int rotateMode = 0,
    String? directory,
    String? fileName,
    bool saveToAlbum = true,
  }) async {
    try {
      final dir = directory ?? await _getDefaultSnapshotPath();
      final file = fileName ?? '${DateTime.now().millisecondsSinceEpoch}.jpg';

      final result = await _channel.invokeMethod('snapshotWithConfig', {
        'devId': deviceId,
        'rotateMode': rotateMode,
        'directory': dir,
        'fileName': file,
        'saveToAlbum': saveToAlbum,
      });

      return result as String?;
    } catch (e) {
      throw Exception('Failed to take snapshot with config: $e');
    }
  }

  /// Get current video clarity/definition
  Future<int> getVideoClarity(String deviceId) async {
    try {
      final result = await _channel.invokeMethod('getVideoClarity', {
        'devId': deviceId,
      });
      _currentClarity = result as int? ?? PlaybackConstants.clarityHD;
      return _currentClarity;
    } catch (e) {
      throw Exception('Failed to get video clarity: $e');
    }
  }

  /// Set video clarity/definition (HD/SD/Ultra HD/Audio Only)
  Future<bool> setVideoClarity(String deviceId, int clarity) async {
    try {
      final result = await _channel.invokeMethod('setVideoClarity', {
        'devId': deviceId,
        'clarity': clarity,
      });

      if (result == true) {
        _currentClarity = clarity;
      }

      return result ?? false;
    } catch (e) {
      throw Exception('Failed to set video clarity: $e');
    }
  }

  /// Start local video recording
  Future<bool> startRecording(String deviceId, {String? customPath}) async {
    try {
      final path = customPath ?? await _getDefaultRecordingPath();

      final result = await _channel.invokeMethod('startRecordLocalMp4', {
        'devId': deviceId,
        'folderPath': path,
      });

      _isRecording = true;
      return result ?? false;
    } catch (e) {
      throw Exception('Failed to start recording: $e');
    }
  }

  /// Stop local video recording
  Future<bool> stopRecording(String deviceId) async {
    try {
      final result = await _channel.invokeMethod('stopRecordLocalMp4', {
        'devId': deviceId,
      });

      _isRecording = false;
      return result ?? false;
    } catch (e) {
      throw Exception('Failed to stop recording: $e');
    }
  }

  /// Get video bitrate in Kbps
  Future<double> getVideoBitRate(String deviceId) async {
    try {
      final result = await _channel.invokeMethod('getVideoBitRateKbps', {
        'devId': deviceId,
      });
      _videoBitRate = (result as num?)?.toDouble();
      return _videoBitRate ?? 0.0;
    } catch (e) {
      throw Exception('Failed to get video bitrate: $e');
    }
  }

  /// Set video rendering features using raw JSON
  /// For full control over Tuya DecPostProcess configuration
  Future<bool> setDeviceFeatures(
    String deviceId, {
    int? rotation,
    int? mirror,
  }) async {
    try {
      // Build Tuya DecPostProcess JSON
      final features = {
        'DecPostProcess': {
          if (rotation != null) 'rotation': rotation,
          if (mirror != null) 'mirror': mirror,
        }
      };

      final result = await _channel.invokeMethod('setDeviceFeatures', {
        'devId': deviceId,
        'renderFeaturesJson': _encodeJson(features),
      });

      return result?['success'] ?? false;
    } catch (e) {
      throw Exception('Failed to set device features: $e');
    }
  }

  /// Apply video scaling for fullscreen using Tuya DecPostProcess API
  /// This is the preferred method for handling fullscreen video rendering
  ///
  /// [containerWidth] / [containerHeight] - Target display dimensions
  /// [videoWidth] / [videoHeight] - Original video dimensions (default HD 1920x1080)
  /// [rotation] - 0=0°, 1=90°, 2=180°, 3=270°
  /// [mirror] - 0=none, 1=horizontal, 2=vertical
  Future<bool> applyVideoScaling(
    String deviceId, {
    required int containerWidth,
    required int containerHeight,
    int videoWidth = 1920,
    int videoHeight = 1080,
    int rotation = 0,
    int mirror = 0,
  }) async {
    try {
      final result = await _channel.invokeMethod('applyVideoScaling', {
        'devId': deviceId,
        'containerWidth': containerWidth,
        'containerHeight': containerHeight,
        'videoWidth': videoWidth,
        'videoHeight': videoHeight,
        'rotation': rotation,
        'mirror': mirror,
      });

      return result?['success'] ?? false;
    } catch (e) {
      throw Exception('Failed to apply video scaling: $e');
    }
  }

  /// Helper to encode JSON
  String _encodeJson(Map<String, dynamic> data) {
    return data.entries.map((e) => '"${e.key}":${_jsonValue(e.value)}').join(',');
  }

  String _jsonValue(dynamic value) {
    if (value is Map) {
      return '{${_encodeJson(value as Map<String, dynamic>)}}';
    } else if (value is String) {
      return '"$value"';
    }
    return '$value';
  }


  /// Enable/Disable Intelligent Video Analytics (IVA)
  Future<bool> setEnableIVA(String deviceId, bool enable) async {
    try {
      final result = await _channel.invokeMethod('setEnableIVA', {
        'devId': deviceId,
        'enable': enable,
      });

      return result ?? false;
    } catch (e) {
      throw Exception('Failed to set IVA: $e');
    }
  }

  /// Configure IVA properties
  Future<bool> setSmartRectFeatures(String deviceId, Map<String, dynamic> features) async {
    try {
      final result = await _channel.invokeMethod('setSmartRectFeatures', {
        'devId': deviceId,
        'features': features,
      });

      return result ?? false;
    } catch (e) {
      throw Exception('Failed to set smart rect features: $e');
    }
  }

  // Helper methods
  Future<String> _getDefaultSnapshotPath() async {
    final directory = Directory('/storage/emulated/0/DCIM/Camera');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory.path;
  }

  Future<String> _getDefaultRecordingPath() async {
    final directory = Directory('/storage/emulated/0/DCIM/Camera');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory.path;
  }
}

/// Video rotation modes
class VideoRotation {
  static const int none = 0;
  static const int rotate90 = 1;
  static const int rotate180 = 2;
  static const int rotate270 = 3;
}

/// Video mirror modes
class VideoMirror {
  static const int none = 0;
  static const int horizontal = 1;
  static const int vertical = 2;
}
