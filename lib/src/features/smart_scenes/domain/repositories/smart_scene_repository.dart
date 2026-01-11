library;

import '../entities/smart_scene.dart';

abstract class SmartSceneRepository {
  Future<List<SmartScene>> getSimpleSceneList({required int homeId});
  Future<SmartScene> fetchSceneDetail({required String sceneId, int? gid, bool? supportHome, String? ruleGenre});
  Future<List<dynamic>> getConditionList({required bool fahrenheit});
  Future<List<dynamic>> getActionDeviceList({required int homeId});
  Future<List<dynamic>> getConditionDeviceList({required int homeId});
  Future<List<dynamic>> getNewActionDeviceDPList({required String devId});
  Future<List<dynamic>> getConditionDeviceDPList({required String devId});
  Future<List<String>> getSmartSceneBackgroundCover();

  Future<SmartScene> addNewScene({
    required String name,
    required int homeId,
    String? background,
    bool showFirstPage = true,
    required List<SmartSceneCondition> preConditions,
    required List<SmartSceneCondition> conditions,
    required List<SmartSceneAction> actions,
    required String matchType, // ANY/ALL
  });

  Future<void> modifyScene({
    required String sceneId,
    required String name,
    String? background,
    bool showFirstPage = true,
    required List<SmartSceneCondition> preConditions,
    required List<SmartSceneCondition> conditions,
    required List<SmartSceneAction> actions,
    required String matchType,
  });

  Future<void> deleteScene({required String sceneId, required int homeId});
  Future<void> executeScene({required String sceneId});
  Future<void> enableScene({required String sceneId});
  Future<void> disableScene({required String sceneId});
  Future<void> sortScenes({required int homeId, required List<String> sceneIdList});

  // Logs
  Future<List<dynamic>> getSmartSceneLogs({
    required int homeId,
    required int startTime,
    required int endTime,
    required int size,
    String? lastId,
    int? lastRecordTime,
  });
}
