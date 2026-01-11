/// -------------------------------------------------------------------------
/// 📁 configure_wifi_usecase.dart
///
/// ✅ Mục đích:
/// Use case thực hiện việc cấu hình WiFi cho thiết bị camera.
/// Orchestrate việc gửi cấu hình qua UDP và nhận response.
///
/// ✅ Flow:
/// 1. Validate WiFi configuration
/// 2. Start UDP monitoring
/// 3. Send WiFi config via UDP
/// 4. Wait for response from device
/// 5. Parse response and return result
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/add_device_camera/domain/entities/udp_response_entity.dart';
import 'package:camera_app/src/features/add_device_camera/domain/entities/wifi_config_entity.dart';
import 'package:camera_app/src/features/add_device_camera/domain/repositories/wifi_config_repository.dart';
import 'package:flutter/material.dart';

class ConfigureWiFiUseCase {
  final WiFiConfigRepository repository;

  ConfigureWiFiUseCase(this.repository);

  /// Thực hiện cấu hình WiFi cho thiết bị
  Future<UdpResponseEntity> call(WiFiConfigEntity config) async {
    try {
      // Bắt đầu UDP monitoring trước khi gửi config
      await repository.startUdpMonitoring(
        targetIP: config.targetIP,
        destPort: config.destPort,
        receivePort: config.receivePort,
        shakeData: config.shakeData,
      );

      // Gửi cấu hình WiFi
      final success = await repository.configureWiFi(config);

      if (!success) {
        await repository.stopUdpMonitoring();
        return UdpResponseEntity(
          sessionId: '',
          deviceId: '',
          did: '',
          deviceName: '',
          ipAddress: '',
          port: 0,
          timestamp: DateTime.now(),
          isSuccess: false,
          message: 'Gửi cấu hình WiFi thất bại',
        );
      }

      // Lắng nghe response từ thiết bị (timeout 30s)
      final response = await repository.udpResponseStream.timeout(const Duration(seconds: 30)).first;

      await repository.stopUdpMonitoring();
      return response;
    } catch (e) {
      debugPrint("ConfigureWiFiUseCase: Exception caught - ${e.toString()}");
      await repository.stopUdpMonitoring();
      return UdpResponseEntity(
        sessionId: '',
        deviceId: '',
        did: '',
        deviceName: '',
        ipAddress: '',
        port: 0,
        timestamp: DateTime.now(),
        isSuccess: false,
        message: 'Lỗi cấu hình WiFi: ${e.toString()}',
      );
    }
  }
}
