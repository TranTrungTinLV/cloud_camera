import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';

class UpdateGroupBizUseCase {
  final TuyaCameraRepository repository;

  UpdateGroupBizUseCase(this.repository);

  Future<Map<String, dynamic>> call({required int homeId, required int groupId, required List<String> deviceIds}) {
    return repository.updateGroupBiz(homeId: homeId, groupId: groupId, deviceIds: deviceIds);
  }
}
