import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';

/// Service để lấy thông tin WiFi SSID trên cả iOS và Android
class WiFiService {
  static const _channel = MethodChannel('wifi_service');

  /// Lấy SSID của WiFi mà điện thoại đang kết nối
  /// 
  /// Trả về [String] SSID nếu thành công, [null] nếu thất bại
  /// 
  /// **iOS**: Sử dụng native method channel qua SystemConfiguration
  /// **Android**: Sử dụng network_info_plus với location permission
  static Future<String?> getCurrentWifiSSID() async {
    try {
      String? wifiName;

      if (Platform.isIOS) {
        // iOS: Use native method channel
        wifiName = await _getSSIDFromNativeIOS();
      } else if (Platform.isAndroid) {
        // Android: Use network_info_plus with permission check
        wifiName = await _getSSIDFromAndroid();
      }

      if (wifiName != null && wifiName.isNotEmpty) {
        // Remove quotes if present (iOS sometimes returns SSID with quotes)
        String cleanSSID = wifiName.replaceAll('"', '');
        debugPrint('✅ WiFiService: Current WiFi SSID: $cleanSSID');
        return cleanSSID;
      } else {
        debugPrint('⚠️ WiFiService: No WiFi SSID found');
        return null;
      }
    } catch (e) {
      debugPrint('❌ WiFiService: Error getting WiFi SSID: $e');
      return null;
    }
  }

  /// Lấy SSID từ native iOS (sử dụng method channel)
  static Future<String?> _getSSIDFromNativeIOS() async {
    try {
      final ssid = await _channel.invokeMethod<String>('getCurrentWifiSSID');
      debugPrint('✅ WiFiService: iOS WiFi SSID from native: $ssid');
      return ssid;
    } on PlatformException catch (e) {
      debugPrint('❌ WiFiService: PlatformException getting WiFi SSID from native iOS: ${e.code} - ${e.message}');
      return null;
    } catch (e) {
      debugPrint('❌ WiFiService: Error getting WiFi SSID from native iOS: $e');
      return null;
    }
  }

  /// Lấy SSID từ Android (sử dụng network_info_plus)
  static Future<String?> _getSSIDFromAndroid() async {
    try {
      // Request location permission (required for WiFi info on Android)
      final status = await Permission.location.request();
      
      if (!status.isGranted) {
        debugPrint('⚠️ WiFiService: Location permission not granted, cannot get WiFi SSID on Android');
        return null;
      }

      final networkInfo = NetworkInfo();
      final wifiName = await networkInfo.getWifiName();
      
      debugPrint('✅ WiFiService: Android WiFi SSID: $wifiName');
      return wifiName;
    } catch (e) {
      debugPrint('❌ WiFiService: Error getting WiFi SSID from Android: $e');
      return null;
    }
  }

  /// Kiểm tra xem có quyền location không (cần thiết cho Android)
  static Future<bool> hasLocationPermission() async {
    if (Platform.isAndroid) {
      final status = await Permission.location.status;
      return status.isGranted;
    }
    // iOS không cần kiểm tra quyền location riêng, native code sẽ xử lý
    return true;
  }

  /// Request quyền location (cần thiết cho Android)
  static Future<bool> requestLocationPermission() async {
    if (Platform.isAndroid) {
      final status = await Permission.location.request();
      return status.isGranted;
    }
    // iOS không cần request quyền location từ Flutter, native code sẽ xử lý
    return true;
  }
}
