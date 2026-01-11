import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class TuyaDeviceSharingUIService {
  static const MethodChannel _channel = MethodChannel('tuya_device_sharing_ui');
  static const EventChannel _eventChannel = EventChannel('tuya_device_sharing_ui_event');

  /// Show native device sharing UI
  static Future<String?> showDeviceSharingUI({required String deviceId}) async {
    try {
      debugPrint('🔄 Calling native showDeviceSharingUI with deviceId: $deviceId');

      final result = await _channel.invokeMethod('showDeviceSharingUI', {'deviceId': deviceId});

      debugPrint('✅ Native call successful: $result');
      return result as String?;
    } on PlatformException catch (e) {
      debugPrint('❌ Error showing device sharing UI: ${e.message}');
      debugPrint('❌ Error code: ${e.code}');
      debugPrint('❌ Error details: ${e.details}');
      rethrow;
    } catch (e) {
      debugPrint('❌ Unexpected error: $e');
      rethrow;
    }
  }

  /// Listen to device sharing events from native
  static Stream<Map<String, dynamic>> get onSharingEvent {
    return _eventChannel.receiveBroadcastStream().map<Map<String, dynamic>>((event) {
      debugPrint('📡 Received sharing event: $event');
      return Map<String, dynamic>.from(event);
    });
  }
}
