/// -------------------------------------------------------------------------
/// 📁 File: get_device_list_usecase.dart
///
/// ✅ Mục đích:
/// Usecase định nghĩa logic nghiệp vụ để lấy thông tin danh sách và chi tiết thiết bị.
///
/// ✅ Flow tổng thể:
/// - Gọi repository để lấy dữ liệu thiết bị.
/// - Cung cấp 2 phương thức lấy danh sách thiết bị và thông tin thiết bị theo ID.
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';

import '../repositories/device_repository.dart';

class GetDeviceListUseCase {
  final DeviceRepository repository;

  GetDeviceListUseCase(this.repository);

  Future<List<TuyaCameraModel>> call() {
    return repository.getDevices();
  }
}
