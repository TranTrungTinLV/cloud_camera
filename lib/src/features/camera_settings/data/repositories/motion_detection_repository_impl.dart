import 'package:camera_app/src/features/camera_settings/data/datasources/motion_detection_data_source.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/motion_detection_repository.dart';

// Triển khai repository cho tính năng phát hiện chuyển động
// Lớp này kết nối giữa tầng use case và tầng nguồn dữ liệu
class MotionDetectionRepositoryImpl implements MotionDetectionRepository {
  final MotionDetectionDataSource dataSource;

  MotionDetectionRepositoryImpl(this.dataSource);

  // Lấy cài đặt phát hiện chuyển động từ thiết bị thông qua datasource
  @override
  Future<Map<String, dynamic>> getMotionDetectionSettings(String deviceId, String channelId) async {
    return await dataSource.getMotionDetectionSettings(deviceId, channelId);
  }

  // Cập nhật cài đặt phát hiện chuyển động thông qua datasource
  @override
  Future<bool> updateMotionDetectionSettings(
    String deviceId,
    String channelId, {
    required bool enabled,
    required String sensitivity,
  }) async {
    return await dataSource.updateMotionDetectionSettings(
      deviceId,
      channelId,
      enabled: enabled,
      sensitivity: sensitivity,
    );
  }
}
