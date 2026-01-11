/// -------------------------------------------------------------------------
/// 📁 start_udp_monitoring_usecase.dart
///
/// ✅ Mục đích:
/// Use case khởi tạo UDP monitoring theo document ShakeThread.
/// Tương tự như khởi tạo ShakeThread singleton trong document.
///
/// ✅ Chức năng:
/// - Khởi tạo UDP monitoring class
/// - Thiết lập target IP, ports và shake data
/// - Bắt đầu monitoring UDP responses
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/add_device_camera/domain/repositories/wifi_config_repository.dart';

class StartUdpMonitoringUseCase {
  final WiFiConfigRepository repository;

  StartUdpMonitoringUseCase(this.repository);

  /// Bắt đầu UDP monitoring với các tham số theo document
  Future<void> call({
    String targetIP = '255.255.255.255',
    int destPort = 5555,
    int receivePort = 5556,
    List<int> shakeData = const [0x00, 0x00, 0x02, 0x5B],
  }) async {
    await repository.startUdpMonitoring(
      targetIP: targetIP,
      destPort: destPort,
      receivePort: receivePort,
      shakeData: shakeData,
    );
  }
}
