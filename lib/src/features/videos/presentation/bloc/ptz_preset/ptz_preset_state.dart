part of 'ptz_preset_bloc.dart';

abstract class PTZPresetState {}

class PTZPresetInitial extends PTZPresetState {}

class PTZPresetLoading extends PTZPresetState {}

class PTZPresetSuccess extends PTZPresetState {
  final String message;
  PTZPresetSuccess(this.message);
}

class PTZPresetFailure extends PTZPresetState {
  final String message;
  PTZPresetFailure(this.message);
}

class PTZPresetListLoaded extends PTZPresetState {
  final List<PresetItem> presets;
  final String? message;
  PTZPresetListLoaded(this.presets, {this.message});
}

class SetPTZPresetFailure extends PTZPresetState {
  final String message;
  SetPTZPresetFailure(this.message);
}

class SetPTZPresetListLoaded extends PTZPresetState {
  final String? message;
  SetPTZPresetListLoaded({this.message});
}

class DeletePTZPresetSuccess extends PTZPresetState {
  final String? message;
  DeletePTZPresetSuccess({this.message});
}

class DeletePTZPresetFailure extends PTZPresetState {
  final String message;
  DeletePTZPresetFailure(this.message);
}

class PTZSupportLoaded extends PTZPresetState {
  final bool isSupported;
  PTZSupportLoaded(this.isSupported);
}

class RenamePTZPresetFailure extends PTZPresetState {
  final String message;
  RenamePTZPresetFailure(this.message);
}

