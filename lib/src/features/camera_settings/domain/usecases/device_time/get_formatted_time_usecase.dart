import 'package:camera_app/src/features/camera_settings/domain/repositories/device_time_repository.dart';

class GetFormattedTimeUseCase {
  final DeviceTimeRepository repository;

  GetFormattedTimeUseCase(this.repository);

  String execute() {
    return repository.getCurrentFormattedTime();
  }
}
