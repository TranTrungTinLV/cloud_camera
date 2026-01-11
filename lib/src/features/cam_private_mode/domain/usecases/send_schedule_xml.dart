import 'package:camera_app/src/features/cam_private_mode/domain/repositories/sleep_schedule_repository.dart';

class SendScheduleXmlUseCase {
  final SleepRepository repository;
  SendScheduleXmlUseCase(this.repository);

  Future<void> call(String deviceId, String xml) {
    return repository.sendSleepScheduleXml(deviceId, xml);
  }
}
