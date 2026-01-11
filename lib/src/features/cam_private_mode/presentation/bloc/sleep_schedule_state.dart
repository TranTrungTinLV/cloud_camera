part of 'sleep_schedule_bloc.dart';

abstract class SleepState {}

class SleepInitial extends SleepState {}

class SleepScheduleEnabled extends SleepState {
  final bool enabled;
  final int? selectedIndex;
  SleepScheduleEnabled(this.enabled, {this.selectedIndex});
}

class SleepSubmitting extends SleepState {}

class SleepSubmitted extends SleepState {
  final String? message;
  SleepSubmitted({this.message});
}

class SleepError extends SleepState {
  final String message;
  SleepError(this.message);
}

class SleepCustomScheduleLoaded extends SleepScheduleEnabled {
  final Map<String, dynamic> settings;

  SleepCustomScheduleLoaded({required this.settings, required int selectedIndex, required bool enabled})
    : super(enabled, selectedIndex: selectedIndex);
}
