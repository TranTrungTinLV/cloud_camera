import 'package:bloc/bloc.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/checkhumantrackingsupport/check_human_tracking_support.dart';

part 'motion_tracking_event.dart';
part 'motion_tracking_state.dart';

class MotionTrackingBloc extends Bloc<MotionTrackingEvent, MotionTrackingState> {
  final CheckHumanTrackingSupport checkSupport;
  final StartTracking startTracking;
  final StopTracking stopTracking;
  final SetPresetPosition setPreset;
  final GoToPreset goToPreset;
  final PtzMove ptzMove;
  MotionTrackingBloc({
    required this.checkSupport,
    required this.startTracking,
    required this.stopTracking,
    required this.setPreset,
    required this.goToPreset,
    required this.ptzMove,
  }) : super(MotionTrackingInitial()) {
    on<CheckSupportEvent>((event, emit) async {
      emit(MotionTrackingLoading());
      try {
        final supported = await checkSupport(event.did);
        emit(MotionTrackingSuccess());
      } catch (e) {
        emit(MotionTrackingFailure(e.toString()));
      }
    });

    on<StartTrackingEvent>((event, emit) async {
      emit(MotionTrackingLoading());
      try {
        await startTracking(event.did);
        emit(MotionTrackingSuccess(message: 'motion_tracking_start_success'));
      } catch (e) {
        emit(MotionTrackingFailure(e.toString()));
      }
    });

    on<StopTrackingEvent>((event, emit) async {
      emit(MotionTrackingLoading());
      try {
        await stopTracking(event.did);
        emit(MotionTrackingSuccess(message: 'motion_tracking_stop_success'));
      } catch (e) {
        emit(MotionTrackingFailure(e.toString()));
      }
    });

    on<SetPresetEvent>((event, emit) async {
      emit(MotionTrackingLoading());
      try {
        await setPreset(event.did, event.channel, event.presetId);
        emit(MotionTrackingSuccess(message: 'motion_tracking_modify_success'));
      } catch (e) {
        emit(MotionTrackingFailure(e.toString()));
      }
    });

    on<GoToPresetEvent>((event, emit) async {
      emit(GotoPresetLoading(duration: event.minute));

      try {
        await goToPreset(event.did, event.channel, event.presetId, event.minute);
        emit(GotoPresetLoaded(message: "motion_tracking_rest_success"));
      } catch (e) {
        emit(MotionTrackingFailure(e.toString()));
      }
    });

    on<PTZMoveEvent>((event, emit) async {
      emit(PTZMoveLoading());
      try {
        await ptzMove(event.did, event.channel, event.direction, event.speed, event.durationMs);
        emit(PTZMoveLoaded(message: 'motion_tracking_ptz_success'));
      } catch (e) {
        emit(MotionTrackingFailure(e.toString()));
      }
    });
  }
}
