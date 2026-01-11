part of 'smart_scenes_bloc.dart';

class SmartScenesState extends Equatable {
  final bool isLoading;
  final String? error;
  final List<SmartScene> scenes;
  final String? lastExecutedSceneId;

  const SmartScenesState({this.isLoading = false, this.error, this.scenes = const [], this.lastExecutedSceneId});

  SmartScenesState copyWith({bool? isLoading, String? error, List<SmartScene>? scenes, String? lastExecutedSceneId}) {
    return SmartScenesState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      scenes: scenes ?? this.scenes,
      lastExecutedSceneId: lastExecutedSceneId,
    );
  }

  @override
  List<Object?> get props => [isLoading, error, scenes, lastExecutedSceneId];
}
