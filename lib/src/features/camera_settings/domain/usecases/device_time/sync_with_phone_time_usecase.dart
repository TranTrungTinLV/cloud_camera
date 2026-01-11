import 'package:camera_app/src/features/camera_settings/domain/repositories/device_time_repository.dart';

class SyncWithPhoneTimeUseCase {
  final DeviceTimeRepository repository;

  SyncWithPhoneTimeUseCase(this.repository);

  Future<bool> execute({required String deviceId, required bool isDST, required int timezone}) async {
    return await repository.syncWithPhoneTime(deviceId, isDST, timezone);
  }
}
