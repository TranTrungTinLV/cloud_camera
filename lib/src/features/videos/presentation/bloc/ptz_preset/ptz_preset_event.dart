part of 'ptz_preset_bloc.dart';

abstract class PTZPresetEvent {}

class SetPresetEvent extends PTZPresetEvent {
  final String name;
  SetPresetEvent(this.name);
}

class GotoPresetEvent extends PTZPresetEvent {
  final PresetItem item;
  GotoPresetEvent(this.item);
}

class LoadPresetListEvent extends PTZPresetEvent {
  final String? message;
  LoadPresetListEvent({this.message});
}

class SetCruiseModeEvent extends PTZPresetEvent {}

class DeletePresetEvent extends PTZPresetEvent {
  final PresetItem item;
  DeletePresetEvent(this.item);
}

class RenamePresetEvent extends PTZPresetEvent {
  final PresetItem item;
  final String newName;
  RenamePresetEvent(this.item, this.newName);
}

class CheckSupportEvent extends PTZPresetEvent {}

