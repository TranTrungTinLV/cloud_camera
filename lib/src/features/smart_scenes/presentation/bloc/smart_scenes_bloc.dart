library;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/smart_scene.dart';
import '../../domain/repositories/smart_scene_repository.dart';

part 'smart_scenes_event.dart';
part 'smart_scenes_state.dart';

class SmartScenesBloc extends Bloc<SmartScenesEvent, SmartScenesState> {
  final SmartSceneRepository repository;
  SmartScenesBloc(this.repository) : super(const SmartScenesState()) {
    on<LoadScenesEvent>(_onLoadScenes);
    on<ExecuteSceneEvent>(_onExecute);
  }

  Future<void> _onLoadScenes(LoadScenesEvent event, Emitter<SmartScenesState> emit) async {
    emit(state.copyWith(isLoading: true));
    try {
      final list = await repository.getSimpleSceneList(homeId: event.homeId);
      emit(state.copyWith(isLoading: false, scenes: list));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<void> _onExecute(ExecuteSceneEvent event, Emitter<SmartScenesState> emit) async {
    try {
      await repository.executeScene(sceneId: event.sceneId);
      emit(state.copyWith(lastExecutedSceneId: event.sceneId));
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }
}
