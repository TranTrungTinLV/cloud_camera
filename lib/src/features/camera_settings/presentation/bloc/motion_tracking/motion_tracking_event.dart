part of 'motion_tracking_bloc.dart';

abstract class MotionTrackingEvent {}

class CheckSupportEvent extends MotionTrackingEvent {
  final String did;
  CheckSupportEvent(this.did);
}

class StartTrackingEvent extends MotionTrackingEvent {
  final String did;
  StartTrackingEvent(this.did);
}

class StopTrackingEvent extends MotionTrackingEvent {
  final String did;
  StopTrackingEvent(this.did);
}

class SetPresetEvent extends MotionTrackingEvent {
  final String did;
  final int channel;
  final int presetId;
  SetPresetEvent(this.did, this.channel, this.presetId);
}

class GoToPresetEvent extends MotionTrackingEvent {
  final String did;
  final int channel;
  final int presetId;
  final int minute; // 👈 thêm
  GoToPresetEvent(this.did, this.channel, this.presetId, this.minute);
}

class PTZMoveEvent extends MotionTrackingEvent {
  final String did;
  final int channel;
  final int presetId;
  final String direction;

  final int speed;
  final Duration durationMs;

  PTZMoveEvent(this.did, this.channel, this.direction, this.presetId, this.speed, this.durationMs);
}
