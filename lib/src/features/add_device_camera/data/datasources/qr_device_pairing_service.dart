import 'dart:developer' as developer;

import 'package:flutter/services.dart';

class QrDevicePairingService {
  static const platform = MethodChannel('tuya_device_pairing');

  static bool isDeviceQrCode(String url) {
    return url.contains("https://") && url.contains("uuid");
  }

  /// Parse QR code from device and start pairing
  /// Returns device ID if successful
  static Future<Map<String, dynamic>?> startQrDevicePairing({
    required String qrUrl,
    required int homeId,
    int timeout = 100,
  }) async {
    try {
      developer.log('🚀 Starting QR device pairing with URL: $qrUrl');

      final result = await platform.invokeMethod('startQrCodeDevicePairing', {
        'url': qrUrl,
        'homeId': homeId,
        'timeout': timeout,
      });

      if (result is Map) {
        final success = result['success'] as bool? ?? false;
        if (success) {
          developer.log('✅ Device paired successfully: ${result['devId']}');
          return {'success': true, 'devId': result['devId']};
        }
      }

      return null;
    } on PlatformException catch (e) {
      developer.log('❌ QR device pairing failed: ${e.message}', error: e);
      return {'success': false, 'error': e.message};
    } catch (e) {
      developer.log('❌ Unexpected error during QR pairing: $e', error: e);
      return {'success': false, 'error': e.toString()};
    }
  }

  static Future<String?> extractUuid(String qrUrl) async {
    try {
      final result = await platform.invokeMethod('parseQrCode', {'url': qrUrl});

      if (result is Map && result['uuid'] != null) {
        return result['uuid'] as String;
      }

      return null;
    } catch (e) {
      developer.log('❌ extractUuid error: $e');
      return null;
    }
  }

  static Future<void> destroyPairing() async {
    try {
      await platform.invokeMethod('destroy_pairing');
    } catch (e) {
      developer.log('❌ destroyPairing failed: $e');
    }
  }

  /// Check if URL is a Tuya device QR code

  /// Check if URL is a device share link
  static bool isDeviceShareLink(String url) {
    // Share links have different format
    return url.contains('share') || url.contains('sharing') || url.contains('/s/'); // Common share link patterns
  }
}
