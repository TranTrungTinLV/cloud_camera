import 'package:camera_app/src/features/playback/core/constants/playback_constants.dart';
import 'package:flutter/services.dart';

/// Service để quản lý audio controls cho playback
class PlaybackAudioController {
  final MethodChannel _channel = const MethodChannel(PlaybackConstants.methodChannelName);

  // Audio state
  bool _isMuted = true;
  bool _isSpeakerMode = true;
  int _audioEffect = AudioEffect.none;

  bool get isMuted => _isMuted;
  bool get isSpeakerMode => _isSpeakerMode;
  int get audioEffect => _audioEffect;

  /// Mute/Unmute audio
  Future<Map<String, dynamic>> setMute(String deviceId, bool mute) async {
    try {
      final result = await _channel.invokeMethod('toggleMute', {'devId': deviceId, 'mute': mute ? 1 : 0});

      // Accept both "success" (String) and true (bool)
      if (result == true || result == "success") {
        _isMuted = mute;
        return {'success': true};
      }

      return {'success': false};
    } catch (e) {
      throw Exception('Failed to set mute: $e');
    }
  }

  /// Switch between speaker and earpiece
  Future<bool> setLoudSpeakerStatus(String deviceId, bool enable) async {
    try {
      final result = await _channel.invokeMethod('setLoudSpeakerStatus', {'devId': deviceId, 'enable': enable});
      _isSpeakerMode = enable;
      return result ?? false;
    } catch (e) {
      throw Exception('Failed to switch audio output: $e');
    }
  }

  /// Set custom audio effect
  Future<bool> setAudioEffect(String deviceId, int effectType) async {
    try {
      final result = await _channel.invokeMethod('setAudioEffect', {'devId': deviceId, 'type': effectType});
      _audioEffect = effectType;
      return result ?? false;
    } catch (e) {
      throw Exception('Failed to set audio effect: $e');
    }
  }

  /// Start two-way talk
  Future<bool> startAudioTalk(String deviceId) async {
    try {
      final result = await _channel.invokeMethod('startAudioTalk', {'devId': deviceId});
      return result ?? false;
    } catch (e) {
      throw Exception('Failed to start audio talk: $e');
    }
  }

  /// Stop two-way talk
  Future<bool> stopAudioTalk(String deviceId) async {
    try {
      final result = await _channel.invokeMethod('stopAudioTalk', {'devId': deviceId});
      return result ?? false;
    } catch (e) {
      throw Exception('Failed to stop audio talk: $e');
    }
  }
}

/// Audio effect types
class AudioEffect {
  static const int none = 0;
  static const int boy = 1;
  static const int uncle = 2;
  static const int robot = 3;
  static const int girl = 4;
}
