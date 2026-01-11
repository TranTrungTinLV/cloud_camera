import 'package:camera_app/src/features/alert_message/domain/entities/available_day_entity.dart';
import 'package:camera_app/src/features/playback/domain/repositories/playback_repository.dart';

class GetAvailableDaysUseCase {
  final PlaybackRepository repository;

  GetAvailableDaysUseCase(this.repository);

  Future<AvailableDayEntity> call(String devId, int year, int month) {
    return repository.getAvailableDays(devId, year, month);
  }
}
