import 'package:camera_app/src/features/home/domain/repositories/device_repository.dart';
import 'package:camera_app/src/features/tuya_camera/domain/entities/tuya_camera_entity.dart';

class GetDeviceByIdUseCase {
  final DeviceRepository repository;

  GetDeviceByIdUseCase(this.repository);

  Future<TuyaCameraEntity> call(String devId) async {
    final map = await repository.getDeviceById(devId);
    if (map == null) throw Exception("Không tìm thấy thiết bị với ID: $devId");
    return TuyaCameraEntity.fromMap(map); // ✅ Parse map thành entity
  }
}
