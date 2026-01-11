import 'package:flutter/services.dart';

class TuyaCloudStorageDebuggerService {
  static const MethodChannel _channel = MethodChannel('tuya_cloud_storage_debugger');

  /// Mở UI debug của ThingCloudStorageDebugger
  ///
  /// [homeId] - Home ID trong Tuya (nơi chứa device)
  static Future<Map<String, dynamic>> openDebugger() async {
    try {
      final result = await _channel.invokeMethod('openDebugger');
      return Map<String, dynamic>.from(result);
    } on PlatformException catch (e) {
      throw Exception('Failed to open Cloud Storage Debugger: ${e.message}');
    }
  }
}
