/// -------------------------------------------------------------------------
/// 📁 wifi_config_repository.dart
///
/// ✅ Mục đích:
/// Repository interface định nghĩa các method cho việc cấu hình WiFi thiết bị.
/// Theo clean architecture, domain layer chỉ định nghĩa interface.
///
/// ✅ Chức năng:
/// - configureWiFi: Gửi cấu hình WiFi qua UDP
/// - startUdpMonitoring: Bắt đầu monitor UDP
/// - stopUdpMonitoring: Dừng monitor UDP
/// - parseUdpResponse: Parse response từ thiết bị
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/add_device_camera/domain/entities/udp_response_entity.dart';
import 'package:camera_app/src/features/add_device_camera/domain/entities/wifi_config_entity.dart';

abstract class WiFiConfigRepository {
  /// Gửi cấu hình WiFi tới thiết bị qua UDP
  Future<bool> configureWiFi(WiFiConfigEntity config);

  /// Bắt đầu UDP monitoring để nhận response
  Future<void> startUdpMonitoring({
    required String targetIP,
    required int destPort,
    required int receivePort,
    required List<int> shakeData,
  });

  /// Dừng UDP monitoring
  Future<void> stopUdpMonitoring();

  /// Parse response data từ thiết bị
  UdpResponseEntity parseUdpResponse(List<int> responseData);

  /// Stream để lắng nghe UDP responses
  Stream<UdpResponseEntity> get udpResponseStream;

  Future<int> addHomeWithName(String lat, String lon, String geoName);
  Future<String> getToken(int homeId);
  Future<String> startConfigWifi(String? ssid, String? password, String token, int timeout);
  // Stream<String> listenForDevicePairing();
}
