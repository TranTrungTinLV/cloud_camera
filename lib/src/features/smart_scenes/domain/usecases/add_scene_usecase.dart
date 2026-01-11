library;

import '../entities/smart_scene.dart';
import '../repositories/smart_scene_repository.dart';

class AddSceneUseCase {
  final SmartSceneRepository repository;
  const AddSceneUseCase(this.repository);

  Future<SmartScene> call({
    required String name,
    required int homeId,
    String? background,
    bool showFirstPage = true,
    required List<SmartSceneCondition> preConditions,
    required List<SmartSceneCondition> conditions,
    required List<SmartSceneAction> actions,
    required String matchType,
  }) {
    return repository.addNewScene(
      name: name,
      homeId: homeId,
      background: background,
      showFirstPage: showFirstPage,
      preConditions: preConditions,
      conditions: conditions,
      actions: actions,
      matchType: matchType,
    );
  }
}
