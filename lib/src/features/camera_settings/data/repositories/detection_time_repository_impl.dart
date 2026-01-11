import 'package:camera_app/src/features/camera_settings/data/datasources/detection_time_data_source.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/detection_time_repository.dart';
import 'package:flutter/foundation.dart';

// Lớp triển khai repository quản lý thời gian phát hiện
class DetectionTimeRepositoryImpl implements DetectionTimeRepository {
  final DetectionTimeDataSource _dataSource;

  DetectionTimeRepositoryImpl(this._dataSource);

  @override
  Future<Map<String, dynamic>> getDetectionTimeSettings(String deviceId) async {
    try {
      // Gọi phương thức từ nguồn dữ liệu để lấy cài đặt
      return await _dataSource.getDetectionTimeSettings(deviceId);
    } catch (e) {
      debugPrint('Lỗi repository khi lấy cài đặt thời gian phát hiện: $e');
      return {};
    }
  }

  @override
  Future<bool> updateDetectionTimeSettings(
    String deviceId, {
    required bool eveningModeEnabled,
    required bool dayTimeModeEnabled,
    required Map<String, dynamic>? customTimeSettings,
  }) async {
    try {
      // Gọi phương thức từ nguồn dữ liệu để cập nhật cài đặt
      return await _dataSource.updateDetectionTimeSettings(
        deviceId,
        eveningModeEnabled: eveningModeEnabled,
        dayTimeModeEnabled: dayTimeModeEnabled,
        customTimeSettings: customTimeSettings,
      );
    } catch (e) {
      debugPrint('Lỗi repository khi cập nhật cài đặt thời gian phát hiện: $e');
      return false;
    }
  }
}
