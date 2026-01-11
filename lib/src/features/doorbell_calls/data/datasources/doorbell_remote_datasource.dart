import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/doorbell_call_model.dart';
import '../../domain/entities/doorbell_call.dart';

/// Remote data source for doorbell calls via native MethodChannel/EventChannel
class DoorbellRemoteDataSource {
  static const _methodChannel = MethodChannel('tuya_doorbell');
  static const _eventChannel = EventChannel('tuya_doorbell_events');

  /// Singleton instance
  static final DoorbellRemoteDataSource _instance = DoorbellRemoteDataSource._internal();
  factory DoorbellRemoteDataSource() => _instance;
  DoorbellRemoteDataSource._internal();

  /// Stream of doorbell events from native
  Stream<DoorbellEventModel>? _eventStream;

  /// Get stream of doorbell events
  Stream<DoorbellEventModel> get eventStream {
    _eventStream ??= _eventChannel
        .receiveBroadcastStream()
        .map((event) {
          debugPrint('🔔 Doorbell event received: $event');
          if (event is Map) {
            return DoorbellEventModel.fromJson(event.cast<String, dynamic>());
          }
          throw Exception('Invalid event format');
        })
        .handleError((error) {
          debugPrint('❌ Doorbell event error: $error');
        });
    return _eventStream!;
  }

  /// Register doorbell listener to start receiving calls
  Future<bool> registerListener() async {
    try {
      final result = await _methodChannel.invokeMethod('registerListener');
      debugPrint('✅ Doorbell listener registered: $result');
      return result['status'] == 'registered' || result['status'] == 'already_registered';
    } catch (e) {
      debugPrint('❌ Failed to register doorbell listener: $e');
      return false;
    }
  }

  /// Unregister doorbell listener
  Future<bool> unregisterListener() async {
    try {
      final result = await _methodChannel.invokeMethod('unregisterListener');
      debugPrint('✅ Doorbell listener unregistered: $result');
      return result['status'] == 'unregistered';
    } catch (e) {
      debugPrint('❌ Failed to unregister doorbell listener: $e');
      return false;
    }
  }

  /// Answer an incoming doorbell call
  /// Returns deviceId if successful for navigating to live view
  Future<AnswerCallResult> answerCall(String messageId) async {
    try {
      final result = await _methodChannel.invokeMethod('answerCall', {
        'messageId': messageId,
      });
      debugPrint('✅ Call answered: $result');
      return AnswerCallResult(
        success: result['status'] == 'answered',
        deviceId: result['deviceId'] as String?,
        messageId: result['messageId'] as String?,
      );
    } catch (e) {
      debugPrint('❌ Failed to answer call: $e');
      return AnswerCallResult(success: false, error: e.toString());
    }
  }

  /// Refuse/decline an incoming doorbell call
  Future<bool> refuseCall(String messageId) async {
    try {
      final result = await _methodChannel.invokeMethod('refuseCall', {
        'messageId': messageId,
      });
      debugPrint('✅ Call refused: $result');
      return result['status'] == 'refused';
    } catch (e) {
      debugPrint('❌ Failed to refuse call: $e');
      return false;
    }
  }

  /// Hang up an active doorbell call
  Future<bool> hangupCall(String messageId) async {
    try {
      final result = await _methodChannel.invokeMethod('hangupCall', {
        'messageId': messageId,
      });
      debugPrint('✅ Call hung up: $result');
      return result['status'] == 'hungup';
    } catch (e) {
      debugPrint('❌ Failed to hang up call: $e');
      return false;
    }
  }

  /// Generate call model from push notification
  Future<bool> generateFromPush({
    required String deviceId,
    required String messageType,
    required String messageId,
    required int startTime,
    String? cid,
  }) async {
    try {
      final result = await _methodChannel.invokeMethod('generateFromPush', {
        'deviceId': deviceId,
        'messageType': messageType,
        'messageId': messageId,
        'startTime': startTime,
        'cid': cid,
      });
      debugPrint('✅ Call generated from push: $result');
      return result['status'] == 'generated';
    } catch (e) {
      debugPrint('❌ Failed to generate call from push: $e');
      return false;
    }
  }

  /// Get current active call info
  Future<DoorbellCallModel?> getCurrentCall() async {
    try {
      final result = await _methodChannel.invokeMethod('getCurrentCall');
      if (result != null && result is Map) {
        return DoorbellCallModel.fromJson(result.cast<String, dynamic>());
      }
      return null;
    } catch (e) {
      debugPrint('❌ Failed to get current call: $e');
      return null;
    }
  }

  /// Get call by message ID
  Future<DoorbellCallModel?> getCallByMessageId(String messageId) async {
    try {
      final result = await _methodChannel.invokeMethod('getCallByMessageId', {
        'messageId': messageId,
      });
      if (result != null && result is Map) {
        return DoorbellCallModel.fromJson(result.cast<String, dynamic>());
      }
      return null;
    } catch (e) {
      debugPrint('❌ Failed to get call by messageId: $e');
      return null;
    }
  }

  /// Set call timeout in seconds (default 25)
  Future<bool> setCallTimeout(int seconds) async {
    try {
      await _methodChannel.invokeMethod('setCallTimeout', {
        'timeout': seconds,
      });
      return true;
    } catch (e) {
      debugPrint('❌ Failed to set call timeout: $e');
      return false;
    }
  }

  /// Set whether to ignore subsequent calls when already in a call
  Future<bool> setIgnoreWhenCalling(bool ignore) async {
    try {
      await _methodChannel.invokeMethod('setIgnoreWhenCalling', {
        'ignore': ignore,
      });
      return true;
    } catch (e) {
      debugPrint('❌ Failed to set ignore when calling: $e');
      return false;
    }
  }
}

/// Result of answering a doorbell call
class AnswerCallResult {
  final bool success;
  final String? deviceId;
  final String? messageId;
  final String? error;

  const AnswerCallResult({
    required this.success,
    this.deviceId,
    this.messageId,
    this.error,
  });
}
