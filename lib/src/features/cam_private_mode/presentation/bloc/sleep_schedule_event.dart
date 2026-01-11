part of 'sleep_schedule_bloc.dart';

abstract class SleepEvent {}

class ToggleSleepOnTime extends SleepEvent {
  final bool enabled;

  ToggleSleepOnTime(this.enabled);
}

class SubmitSleepSchedule extends SleepEvent {
  final SleepScheduleEntity schedule;

  SubmitSleepSchedule(this.schedule);
}

class ApplyPresetSchedule extends SleepEvent {
  final String deviceId;
  final String start;
  final String end;
  final int selectedIndex; // ✅ thêm selectedIndex

  ApplyPresetSchedule({required this.deviceId, required this.start, required this.end, required this.selectedIndex});
}

class SubmitCustomSchedule extends SleepEvent {
  final String deviceId;
  final String start;
  final String end;
  final List<String> days;
  final int selectedIndex; // ✅ Thêm chỉ số

  SubmitCustomSchedule({
    required this.deviceId,
    required this.start,
    required this.end,
    required this.days,
    required this.selectedIndex, // ✅ Thêm vào constructor
  });
}

class SetDefaultSchedule extends SleepEvent {
  final String deviceId;
  final int selectedIndex;

  SetDefaultSchedule(this.deviceId, {required this.selectedIndex});
}
