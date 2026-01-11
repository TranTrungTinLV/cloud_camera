import 'package:camera_app/src/features/tuya_camera/domain/repositories/tuya_camera_repository.dart';

class UpdateGroupUseCase {
  final TuyaCameraRepository repository;

  UpdateGroupUseCase(this.repository);

  /// Update danh sách device trong group
  ///
  /// [groupId] - ID của group
  /// [deviceIds] - Danh sách deviceId mới
  ///
  /// Return: true nếu thành công
  Future<bool> call({required int groupId, required List<String> deviceIds}) async {
    if (groupId <= 0) {
      throw Exception("groupId không hợp lệ");
    }
    if (deviceIds.isEmpty) {
      throw Exception("Danh sách deviceIds không được rỗng");
    }

    return await repository.updateGroup(groupId: groupId, deviceIds: deviceIds);
  }
}
