import 'package:flutter/services.dart';

/// Flutter service để sử dụng Tuya Smart Scene UI BizBundle
/// Cung cấp interface để mở UI tạo và chỉnh sửa scenes (Tap-to-Run & Automation)
class TuyaSceneService {
  static const MethodChannel _channel = MethodChannel('tuya_scene');
  static const EventChannel _eventChannel = EventChannel('tuya_scene_event');

  /// Stream để lắng nghe các sự kiện từ Scene UI
  static Stream<Map<String, dynamic>>? _eventStream;

  /// Lấy stream sự kiện từ Scene UI (scene created, edited, etc.)
  static Stream<Map<String, dynamic>> get eventStream {
    _eventStream ??= _eventChannel.receiveBroadcastStream().map((event) => Map<String, dynamic>.from(event));
    return _eventStream!;
  }

  /// Cấu hình Scene handler với homeId
  /// [homeId] - ID của home/family hiện tại
  /// [allowNonAdminEdit] - cho phép non-admin edit scenes (default: true)
  static Future<void> configure({required int homeId, bool allowNonAdminEdit = true}) async {
    await _channel.invokeMethod('configure', {'homeId': homeId, 'allowNonAdminEdit': allowNonAdminEdit});
  }

  /// Mở UI tạo Tap-to-Run scene
  /// Yêu cầu: đã gọi configure() trước
  static Future<void> openAddTapToRun() async {
    await _channel.invokeMethod('openAddTapToRun');
  }

  /// Mở UI tạo Automation scene
  /// Yêu cầu: đã gọi configure() và registerGeofence() trước
  static Future<void> openAddAutomation() async {
    await _channel.invokeMethod('openAddAutomation');
  }

  /// Mở UI chỉnh sửa scene theo ID
  /// [sceneId] - ID của scene cần edit
  /// Yêu cầu: đã gọi precacheSceneList() trước để cache danh sách scenes
  static Future<void> openEditScene(String sceneId) async {
    await _channel.invokeMethod('openEditScene', {'sceneId': sceneId});
  }

  /// Cache danh sách scenes cho home hiện tại
  /// Cần gọi trước khi edit scene để Scene UI có thể điều hướng
  /// Trả về danh sách scenes đã cache
  static Future<List<Map<String, dynamic>>> precacheSceneList() async {
    final result = await _channel.invokeMethod('precacheSceneList');
    return List<Map<String, dynamic>>.from(result ?? []);
  }

  /// Đăng ký geofencing service cho automation scenes
  /// Cần gọi trước khi sử dụng automation features
  static Future<void> registerGeofence() async {
    await _channel.invokeMethod('registerGeofence');
  }

  /// Lắng nghe các sự kiện Scene UI
  /// Sử dụng callback để xử lý các sự kiện
  static void listenToEvents(Function(Map<String, dynamic>) onEvent) {
    eventStream.listen(onEvent);
  }
}

/// Scene event types
class SceneEvents {
  static const String sceneCreated = 'scene_created';
  static const String sceneCreateCancelled = 'scene_create_cancelled';
  static const String sceneEditOpened = 'scene_edit_opened';
  static const String sceneListCached = 'scene_list_cached';
  static const String sceneListUpdated = 'scene_list_updated';
  static const String sceneSaved = 'scene_saved';
  static const String sceneRecommendDeleted = 'scene_recommend_deleted';
}

/// Scene types
class SceneTypes {
  static const String tapToRun = 'tap_to_run';
  static const String automation = 'automation';
}
