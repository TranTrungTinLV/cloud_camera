import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';

class AddOrUpdateGroupUseCase {
  final TuyaCameraRepository repository;

  AddOrUpdateGroupUseCase(this.repository);

  Future<Map<String, dynamic>> call({
    required int homeId,
    required String productId,
    required String name,
    required List<String> deviceIds,
  }) async {
    if (deviceIds.isEmpty) {
      throw Exception("Danh sách deviceIds không được rỗng");
    }

    return await repository.addOrUpdateGroup(homeId: homeId, productId: productId, name: name, deviceIds: deviceIds);
  }
}
