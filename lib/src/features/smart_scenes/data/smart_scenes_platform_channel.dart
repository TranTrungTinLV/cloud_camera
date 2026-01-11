library;

import 'package:flutter/services.dart';

import '../domain/entities/smart_scene.dart';

class SmartScenesPlatformChannel {
  static const MethodChannel _channel = MethodChannel('smart_scenes');

  Future<dynamic> getSimpleSceneList({required int homeId}) =>
      _channel.invokeMethod('getSimpleSceneList', {'homeId': homeId});

  Future<dynamic> fetchSceneDetail({required String sceneId, int? gid, bool? supportHome, String? ruleGenre}) =>
      _channel.invokeMethod('fetchSceneDetail', {
        'sceneId': sceneId,
        'gid': gid,
        'supportHome': supportHome,
        'ruleGenre': ruleGenre,
      });

  Future<List<dynamic>> getConditionList({required bool fahrenheit}) async {
    final res = await _channel.invokeMethod('getConditionList', {'fahrenheit': fahrenheit});
    return (res as List).toList(growable: false);
  }

  Future<List<dynamic>> getActionDeviceList({required int homeId}) async {
    final res = await _channel.invokeMethod('getActionDeviceList', {'homeId': homeId});
    return (res as List).toList(growable: false);
  }

  Future<List<dynamic>> getConditionDeviceList({required int homeId}) async {
    final res = await _channel.invokeMethod('getConditionDeviceList', {'homeId': homeId});
    return (res as List).toList(growable: false);
  }

  Future<List<dynamic>> getNewActionDeviceDPList({required String devId}) async {
    final res = await _channel.invokeMethod('getNewActionDeviceDPList', {'devId': devId});
    return (res as List).toList(growable: false);
  }

  Future<List<dynamic>> getConditionDeviceDPList({required String devId}) async {
    final res = await _channel.invokeMethod('getConditionDeviceDPList', {'devId': devId});
    return (res as List).toList(growable: false);
  }

  Future<List<dynamic>> getSmartSceneBackgroundCover() async {
    final res = await _channel.invokeMethod('getSmartSceneBackgroundCover');
    return (res as List).toList(growable: false);
  }

  Future<dynamic> addNewScene({
    required String name,
    required int homeId,
    String? background,
    bool showFirstPage = true,
    required List<SmartSceneCondition> preConditions,
    required List<SmartSceneCondition> conditions,
    required List<SmartSceneAction> actions,
    required String matchType,
  }) {
    return _channel.invokeMethod('addNewScene', {
      'name': name,
      'homeId': homeId,
      'background': background,
      'showFirstPage': showFirstPage,
      'preConditions': preConditions.map(_conditionToMap).toList(),
      'conditions': conditions.map(_conditionToMap).toList(),
      'actions': actions.map(_actionToMap).toList(),
      'matchType': matchType,
    });
  }

  Future<void> modifyScene({
    required String sceneId,
    required String name,
    String? background,
    bool showFirstPage = true,
    required List<SmartSceneCondition> preConditions,
    required List<SmartSceneCondition> conditions,
    required List<SmartSceneAction> actions,
    required String matchType,
  }) {
    return _channel.invokeMethod('modifyScene', {
      'sceneId': sceneId,
      'name': name,
      'background': background,
      'showFirstPage': showFirstPage,
      'preConditions': preConditions.map(_conditionToMap).toList(),
      'conditions': conditions.map(_conditionToMap).toList(),
      'actions': actions.map(_actionToMap).toList(),
      'matchType': matchType,
    });
  }

  Future<void> deleteScene({required String sceneId, required int homeId}) =>
      _channel.invokeMethod('deleteScene', {'sceneId': sceneId, 'homeId': homeId});

  Future<void> executeScene({required String sceneId}) => _channel.invokeMethod('executeScene', {'sceneId': sceneId});

  Future<void> enableScene({required String sceneId}) => _channel.invokeMethod('enableScene', {'sceneId': sceneId});

  Future<void> disableScene({required String sceneId}) => _channel.invokeMethod('disableScene', {'sceneId': sceneId});

  Future<void> sortScenes({required int homeId, required List<String> sceneIdList}) =>
      _channel.invokeMethod('sortScenes', {'homeId': homeId, 'sceneIdList': sceneIdList});

  Future<List<dynamic>> getSmartSceneLogs({
    required int homeId,
    required int startTime,
    required int endTime,
    required int size,
    String? lastId,
    int? lastRecordTime,
  }) async {
    final res = await _channel.invokeMethod('getSmartSceneLogs', {
      'homeId': homeId,
      'startTime': startTime,
      'endTime': endTime,
      'size': size,
      'lastId': lastId,
      'lastRecordTime': lastRecordTime,
    });
    return (res as List).toList(growable: false);
  }

  Map<String, dynamic> _conditionToMap(SmartSceneCondition c) => {
    'condType': c.condType,
    'entityType': c.entityType,
    'entityId': c.entityId,
    'entitySubIds': c.entitySubIds,
    'expr': c.expr,
    'extraInfo': c.extraInfo,
  };

  Map<String, dynamic> _actionToMap(SmartSceneAction a) => {
    'actionExecutor': a.actionExecutor,
    'entityId': a.entityId,
    'executorProperty': a.executorProperty,
  };
}
