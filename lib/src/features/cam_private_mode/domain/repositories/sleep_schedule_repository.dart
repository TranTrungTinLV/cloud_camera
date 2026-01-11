import 'package:camera_app/src/features/cam_private_mode/domain/entities/sleep_now.dart';
import 'package:camera_app/src/features/cam_private_mode/domain/entities/sleep_schedule_entity.dart';

abstract class SleepRepository {
  Future<void> applySleepSchedule(SleepScheduleEntity schedule);
  Future<void> sendSleepScheduleXml(String deviceId, String xml);
  Future<void> saveCustomSleepSchedule(String deviceId, String start, String end, List<String> days);
  Future<PrivacyZone> checkSupport(String deviceId);
  Future<void> togglePrivacyZone(String deviceId, bool enable);
}
