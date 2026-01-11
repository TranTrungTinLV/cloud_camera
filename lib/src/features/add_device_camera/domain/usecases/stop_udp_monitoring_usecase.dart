/// -------------------------------------------------------------------------
/// 📁 stop_udp_monitoring_usecase.dart
///
/// ✅ Mục đích:
/// Use case dừng UDP monitoring (tương tự kill method trong ShakeThread).
///
/// ✅ Chức năng:
/// - Dừng UDP monitoring
/// - Clean up resources
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/add_device_camera/domain/repositories/wifi_config_repository.dart';

class StopUdpMonitoringUseCase {
  final WiFiConfigRepository repository;

  StopUdpMonitoringUseCase(this.repository);

  /// Dừng UDP monitoring
  Future<void> call() async {
    await repository.stopUdpMonitoring();
  }
}
