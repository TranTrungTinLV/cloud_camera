import 'package:camera_app/src/features/camera_settings/data/datasources/human_detection_data_source.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/human_detection_repository.dart';

// Triển khai repository cho tính năng phát hiện hình người
// Lớp này kết nối giữa tầng use case và tầng nguồn dữ liệu
class HumanDetectionRepositoryImpl implements HumanDetectionRepository {
  final HumanDetectionDataSource dataSource;

  HumanDetectionRepositoryImpl(this.dataSource);

  // Lấy cài đặt phát hiện hình người từ thiết bị thông qua datasource
  @override
  Future<Map<String, dynamic>> getHumanDetectionSettings(String deviceId) async {
    return await dataSource.getHumanDetectionSettings(deviceId);
  }

  // Cập nhật cài đặt phát hiện hình người thông qua datasource
  @override
  Future<bool> updateHumanDetectionSettings(
    String deviceId, {
    required bool enabled,
    required String sensitivity,
  }) async {
    return await dataSource.updateHumanDetectionSettings(deviceId, enabled: enabled, sensitivity: sensitivity);
  }
}
