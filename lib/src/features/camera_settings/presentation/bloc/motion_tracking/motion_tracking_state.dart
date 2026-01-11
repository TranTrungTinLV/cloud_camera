part of 'motion_tracking_bloc.dart';

abstract class MotionTrackingState {}

class MotionTrackingInitial extends MotionTrackingState {}

class MotionTrackingLoading extends MotionTrackingState {}

class MotionTrackingSuccess extends MotionTrackingState {
  final String? message;
  MotionTrackingSuccess({this.message});
}

class MotionTrackingFailure extends MotionTrackingState {
  final String message;
  MotionTrackingFailure(this.message);
}

class GotoPresetLoading extends MotionTrackingState {
  final int? duration;
  GotoPresetLoading({this.duration});
}

class GotoPresetLoaded extends MotionTrackingState {
  @override
  final String? message;
  GotoPresetLoaded({this.message});
}

class PTZMoveLoading extends MotionTrackingState {
  final Duration? duration;
  PTZMoveLoading({this.duration});
}

class PTZMoveLoaded extends MotionTrackingState {
  @override
  final String? message;
  PTZMoveLoaded({this.message});
}
