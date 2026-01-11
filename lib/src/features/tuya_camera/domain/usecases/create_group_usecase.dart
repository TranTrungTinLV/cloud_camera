import 'package:camera_app/src/features/tuya_camera/domain/repositories/tuya_camera_repository.dart';

class CreateGroupUseCase {
  final TuyaCameraRepository repository;

  CreateGroupUseCase(this.repository);

  /// Tạo group mới
  ///
  /// [homeId] - Home ID (bắt buộc)
  /// [productId] - PID của device
  /// [name] - Tên group
  /// [deviceIds] - Danh sách deviceId để add vào group
  ///
  /// Return: Map chứa thông tin group (bao gồm groupId)
  Future<Map<String, dynamic>> call({
    required int homeId,
    required String productId,
    required String name,
    required List<String> deviceIds,
  }) async {
    if (deviceIds.isEmpty) {
      throw Exception("Danh sách deviceIds không được rỗng");
    }

    return await repository.createGroup(homeId: homeId, productId: productId, name: name, deviceIds: deviceIds);
  }
}
