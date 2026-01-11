part of 'frame_rate_bloc.dart';

abstract class FrameRateEvent {}

class LoadFrameRate extends FrameRateEvent {
  final String deviceId;
  final int channel;
  LoadFrameRate(this.deviceId, this.channel);
}

class SelectFrameMode extends FrameRateEvent {
  final int? index;
  final FrameRateConfig config;
  final bool isFromCustom;

  SelectFrameMode({required this.config, this.isFromCustom = false, this.index});
}
