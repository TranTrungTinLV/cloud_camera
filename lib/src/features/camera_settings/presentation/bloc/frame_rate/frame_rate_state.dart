part of 'frame_rate_bloc.dart';

abstract class FrameRateState {}

class FrameRateInitial extends FrameRateState {}

class FrameRateLoading extends FrameRateState {}

class FrameRateLoaded extends FrameRateState {
  final double currentFps;
  final int selectedIndex;
  final FrameRateConfig? config; // Optional
  final bool isCustom; // <-- Thêm flag này
  FrameRateLoaded(this.currentFps, this.selectedIndex, {this.config, this.isCustom = false});
}

class FrameRateError extends FrameRateState {
  final String message;
  FrameRateError(this.message);
}
