import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';

class CreateOrUpdateGroupBizUseCase {
  final TuyaCameraRepository repository;

  CreateOrUpdateGroupBizUseCase(this.repository);

  Future<Map<String, dynamic>> call({required int homeId, required String devId, required List<String> deviceIds}) {
    return repository.createOrUpdateGroupBiz(homeId: homeId, devId: devId, deviceIds: deviceIds);
  }
}
