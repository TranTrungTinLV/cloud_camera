library;

/// Domain entity representing a Smart Scene
class SmartScene {
  final String sceneId;
  final String name;
  final bool enabled;
  final List<SmartSceneCondition> conditions;
  final List<SmartSceneAction> actions;
  final List<SmartSceneCondition> preConditions;
  final String matchType; // ANY/ALL
  final String ruleGenre; // Manual/Auto
  final String linkageType; // Cloud/Local/LAN

  const SmartScene({
    required this.sceneId,
    required this.name,
    required this.enabled,
    required this.conditions,
    required this.actions,
    required this.preConditions,
    required this.matchType,
    required this.ruleGenre,
    required this.linkageType,
  });
}

/// Condition entity (weather/device/schedule/...)
class SmartSceneCondition {
  final int condType; // 1: expr; 2: match
  final String entityType; // device/weather/schedule/...
  final String entityId; // devId or cityId
  final List<String>? entitySubIds; // e.g. dpId or weather keys
  final List<dynamic>? expr; // expression matrix
  final Map<String, dynamic>? extraInfo; // units, cityName, geofence, etc.

  const SmartSceneCondition({
    required this.condType,
    required this.entityType,
    required this.entityId,
    this.entitySubIds,
    this.expr,
    this.extraInfo,
  });
}

/// Action entity
class SmartSceneAction {
  final String actionExecutor; // dpIssue, delay, ruleTrigger, ruleEnable, ruleDisable, ...
  final String entityId; // devId or groupId or sceneId or "delay"
  final Map<String, dynamic>? executorProperty; // e.g. {"1": true}

  const SmartSceneAction({required this.actionExecutor, required this.entityId, this.executorProperty});
}
