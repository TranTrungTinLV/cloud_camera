import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';

class DismissGroupBizUseCase {
  final TuyaCameraRepository repository;

  DismissGroupBizUseCase(this.repository);

  Future<bool> call({required int homeId, required int groupId}) {
    return repository.dismissGroupBiz(homeId: homeId, groupId: groupId);
  }
}
