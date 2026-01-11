import 'package:camera_app/src/features/cam_private_mode/domain/entities/sleep_schedule_entity.dart';
import 'package:camera_app/src/features/cam_private_mode/domain/repositories/sleep_schedule_repository.dart';
import 'package:camera_app/src/features/cam_private_mode/domain/usecases/spleep_schedule.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'sleep_schedule_event.dart';
part 'sleep_schedule_state.dart';

class SleepBloc extends Bloc<SleepEvent, SleepState> {
  final ApplySleepScheduleUseCase useCase;
  final SleepRepository repository;

  SleepBloc(this.useCase, this.repository) : super(SleepInitial()) {
    on<ToggleSleepOnTime>(_onToggleSleepOnTime);
    on<SubmitSleepSchedule>(_onSubmitSleepSchedule);
    on<ApplyPresetSchedule>(_onApplyPresetSchedule);
    on<SetDefaultSchedule>(_onSetDefaultSchedule);
    on<SubmitCustomSchedule>(_onSubmitCustomSchedule);
  }

  void _onToggleSleepOnTime(ToggleSleepOnTime event, Emitter<SleepState> emit) {
    emit(SleepScheduleEnabled(event.enabled));
  }

  Future<void> _onSubmitSleepSchedule(SubmitSleepSchedule event, Emitter<SleepState> emit) async {
    emit(SleepSubmitting());
    try {
      await useCase(event.schedule);
      emit(SleepSubmitted());
    } catch (_) {
      emit(SleepError("sleep_schedule_setup_error"));
    }
  }

  Future<void> _onApplyPresetSchedule(ApplyPresetSchedule event, Emitter<SleepState> emit) async {
    final xml = _generatePresetScheduleXml(event.start, event.end);
    try {
      await repository.sendSleepScheduleXml(event.deviceId, xml);
      emit(SleepSubmitted(message: 'sleep_schedule_success'));
      emit(SleepScheduleEnabled(true, selectedIndex: event.selectedIndex));
    } catch (_) {
      emit(SleepError("sleep_schedule_send_error"));
    }
  }

  void _onSetDefaultSchedule(SetDefaultSchedule event, Emitter<SleepState> emit) {
    emit(SleepScheduleEnabled(true, selectedIndex: event.selectedIndex));
  }

  Future<void> _onSubmitCustomSchedule(SubmitCustomSchedule event, Emitter<SleepState> emit) async {
    final xml = _generateCustomScheduleXml(event.start, event.end, event.days);
    try {
      await repository.sendSleepScheduleXml(event.deviceId, xml);
      emit(SleepSubmitted(message: "sleep_custom_schedule_success"));
      emit(SleepScheduleEnabled(true, selectedIndex: event.selectedIndex));
      emit(
        SleepCustomScheduleLoaded(
          settings: {'startTime': event.start, 'endTime': event.end, 'days': event.days},
          selectedIndex: event.selectedIndex,
          enabled: true,
        ),
      );
    } catch (_) {
      emit(SleepError("sleep_custom_schedule_error"));
    }
  }

  String _generatePresetScheduleXml(String start, String end) {
    return '''
      <Schedule>
        <Enable>true</Enable>
        <Period>
          <Start>$start</Start>
          <End>$end</End>
        </Period>
      </Schedule>
    ''';
  }

  String _generateCustomScheduleXml(String start, String end, List<String> days) {
    final daysXml = days.map((e) => '<Day>$e</Day>').join();
    return '''
      <Schedule>
        <Enable>true</Enable>
        <Period>
          <Start>$start</Start>
          <End>$end</End>
          <Days>$daysXml</Days>
        </Period>
      </Schedule>
    ''';
  }
}
