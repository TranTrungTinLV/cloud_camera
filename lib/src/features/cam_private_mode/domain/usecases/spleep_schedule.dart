import 'package:camera_app/src/features/cam_private_mode/domain/entities/sleep_schedule_entity.dart';
import 'package:camera_app/src/features/cam_private_mode/domain/repositories/sleep_schedule_repository.dart';

class ApplySleepScheduleUseCase {
  final SleepRepository repository;

  ApplySleepScheduleUseCase(this.repository);

  Future<void> call(SleepScheduleEntity schedule) {
    return repository.applySleepSchedule(schedule);
  }
}
