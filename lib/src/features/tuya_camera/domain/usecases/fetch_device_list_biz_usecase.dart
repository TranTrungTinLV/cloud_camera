import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';

class FetchDeviceListBizUseCase {
  final TuyaCameraRepository repository;

  FetchDeviceListBizUseCase(this.repository);

  Future<Map<String, dynamic>> call({required int homeId, required String devId}) {
    return repository.fetchDeviceListBiz(homeId: homeId, devId: devId);
  }
}
