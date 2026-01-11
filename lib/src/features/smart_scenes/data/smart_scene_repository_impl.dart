library;

import 'dart:async';

import '../domain/entities/smart_scene.dart';
import '../domain/repositories/smart_scene_repository.dart';
import 'smart_scenes_platform_channel.dart';

class SmartSceneRepositoryImpl implements SmartSceneRepository {
  final SmartScenesPlatformChannel platform;
  SmartSceneRepositoryImpl({SmartScenesPlatformChannel? platform})
    : platform = platform ?? SmartScenesPlatformChannel();

  @override
  Future<List<SmartScene>> getSimpleSceneList({required int homeId}) async {
    final result = await platform.getSimpleSceneList(homeId: homeId);
    return (result as List<dynamic>).map((e) => _mapScene(e as Map)).toList();
  }

  @override
  Future<SmartScene> fetchSceneDetail({required String sceneId, int? gid, bool? supportHome, String? ruleGenre}) async {
    final result = await platform.fetchSceneDetail(
      sceneId: sceneId,
      gid: gid,
      supportHome: supportHome,
      ruleGenre: ruleGenre,
    );
    return _mapScene(result as Map);
  }

  @override
  Future<List<dynamic>> getConditionList({required bool fahrenheit}) =>
      platform.getConditionList(fahrenheit: fahrenheit);

  @override
  Future<List<dynamic>> getActionDeviceList({required int homeId}) => platform.getActionDeviceList(homeId: homeId);

  @override
  Future<List<dynamic>> getConditionDeviceList({required int homeId}) =>
      platform.getConditionDeviceList(homeId: homeId);

  @override
  Future<List<dynamic>> getNewActionDeviceDPList({required String devId}) =>
      platform.getNewActionDeviceDPList(devId: devId);

  @override
  Future<List<dynamic>> getConditionDeviceDPList({required String devId}) =>
      platform.getConditionDeviceDPList(devId: devId);

  @override
  Future<List<String>> getSmartSceneBackgroundCover() async {
    final result = await platform.getSmartSceneBackgroundCover();
    return (result).cast<String>();
  }

  @override
  Future<SmartScene> addNewScene({
    required String name,
    required int homeId,
    String? background,
    bool showFirstPage = true,
    required List<SmartSceneCondition> preConditions,
    required List<SmartSceneCondition> conditions,
    required List<SmartSceneAction> actions,
    required String matchType,
  }) async {
    final result = await platform.addNewScene(
      name: name,
      homeId: homeId,
      background: background,
      showFirstPage: showFirstPage,
      preConditions: preConditions,
      conditions: conditions,
      actions: actions,
      matchType: matchType,
    );
    return _mapScene(result as Map);
  }

  @override
  Future<void> modifyScene({
    required String sceneId,
    required String name,
    String? background,
    bool showFirstPage = true,
    required List<SmartSceneCondition> preConditions,
    required List<SmartSceneCondition> conditions,
    required List<SmartSceneAction> actions,
    required String matchType,
  }) => platform.modifyScene(
    sceneId: sceneId,
    name: name,
    background: background,
    showFirstPage: showFirstPage,
    preConditions: preConditions,
    conditions: conditions,
    actions: actions,
    matchType: matchType,
  );

  @override
  Future<void> deleteScene({required String sceneId, required int homeId}) =>
      platform.deleteScene(sceneId: sceneId, homeId: homeId);

  @override
  Future<void> executeScene({required String sceneId}) => platform.executeScene(sceneId: sceneId);

  @override
  Future<void> enableScene({required String sceneId}) => platform.enableScene(sceneId: sceneId);

  @override
  Future<void> disableScene({required String sceneId}) => platform.disableScene(sceneId: sceneId);

  @override
  Future<void> sortScenes({required int homeId, required List<String> sceneIdList}) =>
      platform.sortScenes(homeId: homeId, sceneIdList: sceneIdList);

  @override
  Future<List<dynamic>> getSmartSceneLogs({
    required int homeId,
    required int startTime,
    required int endTime,
    required int size,
    String? lastId,
    int? lastRecordTime,
  }) {
    return platform.getSmartSceneLogs(
      homeId: homeId,
      startTime: startTime,
      endTime: endTime,
      size: size,
      lastId: lastId,
      lastRecordTime: lastRecordTime,
    );
  }

  SmartScene _mapScene(Map data) {
    return SmartScene(
      sceneId: data['sceneId']?.toString() ?? '',
      name: data['name']?.toString() ?? '',
      enabled: data['enabled'] == true,
      conditions: [],
      actions: [],
      preConditions: [],
      matchType: data['matchType']?.toString() ?? 'ANY',
      ruleGenre: data['ruleGenre']?.toString() ?? 'Manual',
      linkageType: data['linkageType']?.toString() ?? 'Cloud',
    );
  }
}
