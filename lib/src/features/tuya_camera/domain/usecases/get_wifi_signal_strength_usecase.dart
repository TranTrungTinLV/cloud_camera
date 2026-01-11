import 'package:camera_app/src/features/camera_settings/domain/entities/wifi_signal_result.dart';
import 'package:camera_app/src/features/tuya_camera/domain/repositories/tuya_camera_repository.dart';
import 'package:flutter/foundation.dart';

/// Use case để lấy cường độ tín hiệu WiFi của thiết bị camera
///
/// Trả về cường độ tín hiệu dưới dạng string (ví dụ: "-45 dBm")
/// Trả về null nếu không lấy được hoặc có lỗi
class GetWifiSignalStrengthUseCase {
  final TuyaCameraRepository repository;

  GetWifiSignalStrengthUseCase(this.repository);

  /// Lấy cường độ tín hiệu WiFi cho device
  ///
  /// [deviceId] - ID của thiết bị cần lấy tín hiệu WiFi
  ///
  /// Returns:
  /// - String: Cường độ tín hiệu (ví dụ: "-45 dBm")
  /// - null: Nếu không lấy được hoặc có lỗi
  Future<WifiSignalResult?> call(String deviceId) async {
    if (deviceId.isEmpty) {
      return null;
    }

    try {
      final signalStrength = await repository.getWifiSignalStrength(deviceId);

      if (signalStrength != null) {
        debugPrint('✅ [GetWifiSignalStrengthUseCase] Successfully got WiFi signal strength: $signalStrength');
        return signalStrength;
      } else {
        debugPrint('❌ [GetWifiSignalStrengthUseCase] WiFi signal strength is null for device: $deviceId');
        return null;
      }
    } catch (e) {
      debugPrint('❌ [GetWifiSignalStrengthUseCase] Error getting WiFi signal strength: $e');
      return null;
    }
  }
}
