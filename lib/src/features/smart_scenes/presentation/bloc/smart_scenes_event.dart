part of 'smart_scenes_bloc.dart';

abstract class SmartScenesEvent extends Equatable {
  const SmartScenesEvent();
  @override
  List<Object?> get props => [];
}

class LoadScenesEvent extends SmartScenesEvent {
  final int homeId;
  const LoadScenesEvent(this.homeId);
}

class ExecuteSceneEvent extends SmartScenesEvent {
  final String sceneId;
  const ExecuteSceneEvent(this.sceneId);
}
