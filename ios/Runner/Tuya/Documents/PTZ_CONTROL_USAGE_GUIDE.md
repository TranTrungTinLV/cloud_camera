# Hướng dẫn sử dụng PTZ Control

## Tổng quan
PTZ (Pan-Tilt-Zoom) Control là chức năng điều khiển camera xoay, nghiêng và zoom. Chức năng này hỗ trợ:

- **PTZ Control**: Điều khiển di chuyển camera theo 8 hướng
- **Zoom Control**: Phóng to/thu nhỏ
- **Collection Points**: Lưu và di chuyển đến vị trí yêu thích
- **Auto Patrol**: Chế độ tuần tra tự động
- **Motion Tracking**: Theo dõi chuyển động
- **Preset Points**: Điểm đặt trước

## Cấu trúc Files
```
ios/Runner/Tuya/
├── Services/Camera/TuyaPtzService.swift       # Service xử lý logic PTZ
├── Handlers/TuyaPtzHandler.swift              # Handler giao tiếp với Flutter
└── Documents/PTZ_CONTROL_USAGE_GUIDE.md      # File hướng dẫn này
```

## Channel Names cho Flutter
```dart
// Method Channel
static const String methodChannel = "ptz_control_method_channel";

// Event Channel
static const String eventChannel = "ptz_control_event_channel";
```

## Các method có sẵn

### 1. Khởi tạo PTZ
```dart
// Flutter side
final result = await methodChannel.invokeMethod('initializePtz', {
  'deviceId': 'your_device_id'
});
```

### 2. PTZ Control (Di chuyển camera)
```dart
// Kiểm tra hỗ trợ PTZ
bool isSupported = await methodChannel.invokeMethod('isSupportPtzControl');

// Lấy danh sách hướng hỗ trợ
List<String> directions = await methodChannel.invokeMethod('getSupportedDirections');

// Bắt đầu di chuyển (direction: 0-7)
// 0: Up, 1: UpRight, 2: Right, 3: DownRight, 4: Down, 5: DownLeft, 6: Left, 7: UpLeft
await methodChannel.invokeMethod('startPtzControl', {'direction': 2}); // Right

// Dừng di chuyển
await methodChannel.invokeMethod('stopPtzControl');
```

### 3. Zoom Control
```dart
// Kiểm tra hỗ trợ zoom
bool isSupported = await methodChannel.invokeMethod('isSupportZoomAction');

// Bắt đầu zoom in/out
await methodChannel.invokeMethod('startZoom', {'isEnlarge': true}); // Zoom in
await methodChannel.invokeMethod('startZoom', {'isEnlarge': false}); // Zoom out

// Dừng zoom
await methodChannel.invokeMethod('stopZoom');
```

### 4. Collection Points (Vị trí yêu thích)
```dart
// Kiểm tra hỗ trợ
bool isSupported = await methodChannel.invokeMethod('isSupportCollectionPoint');

// Lấy danh sách collection points
List<Map> points = await methodChannel.invokeMethod('getCollectionPoints');

// Thêm collection point
await methodChannel.invokeMethod('addCollectionPoint', {'name': 'Living Room'});

// Xóa collection point
await methodChannel.invokeMethod('removeCollectionPoint', {'pointId': 'point_id'});

// Di chuyển đến collection point
await methodChannel.invokeMethod('gotoCollectionPoint', {'pointId': 'point_id'});
```

### 5. Auto Patrol (Tuần tra tự động)
```dart
// Kiểm tra hỗ trợ
bool isSupported = await methodChannel.invokeMethod('isSupportCruise');

// Lấy trạng thái cruise
bool isEnabled = await methodChannel.invokeMethod('getCruiseState');

// Bật/tắt cruise
await methodChannel.invokeMethod('setCruiseState', {'isEnabled': true});

// Lấy danh sách cruise modes
List<String> modes = await methodChannel.invokeMethod('getSupportedCruiseModes');

// Đặt cruise mode ('panoramic' hoặc 'collectionPoint')
await methodChannel.invokeMethod('setCruiseMode', {'mode': 'panoramic'});

// Đặt thời gian cruise
await methodChannel.invokeMethod('setCruiseTimeMode', {
  'timeMode': 'custom', // 'allDay' hoặc 'custom'
  'startTime': '08:00',
  'endTime': '18:00'
});
```

### 6. Motion Tracking (Theo dõi chuyển động)
```dart
// Kiểm tra hỗ trợ
bool isSupported = await methodChannel.invokeMethod('isSupportMotionTracking');

// Lấy trạng thái
bool isEnabled = await methodChannel.invokeMethod('getMotionTrackingState');

// Bật/tắt motion tracking
await methodChannel.invokeMethod('setMotionTrackingState', {'isEnabled': true});
```

### 7. Preset Points (Điểm đặt trước)
```dart
// Kiểm tra hỗ trợ
bool isSupported = await methodChannel.invokeMethod('isSupportPresetPoint');

// Lấy danh sách preset points
List<String> points = await methodChannel.invokeMethod('getSupportedPresetPoints');

// Di chuyển đến preset point
await methodChannel.invokeMethod('gotoPresetPoint', {'index': 1});

// Đặt preset point tại vị trí hiện tại
await methodChannel.invokeMethod('setPresetPoint', {'index': 1});
```

## Event Listening
```dart
// Lắng nghe events từ PTZ
StreamSubscription? _ptzEventSubscription;

void startListening() {
  _ptzEventSubscription = eventChannel.receiveBroadcastStream().listen(
    (dynamic event) {
      final Map<String, dynamic> eventData = Map<String, dynamic>.from(event);
      final String eventType = eventData['event'];

      switch (eventType) {
        case 'collection_point_action':
          int actionType = eventData['actionType']; // 1: added, 2: deleted, 3: navigated
          break;

        case 'cruise_switch_state_updated':
          bool isEnabled = eventData['isEnabled'];
          break;

        case 'cruise_mode_updated':
          String mode = eventData['mode'];
          break;

        case 'motion_tracking_state_updated':
          bool isEnabled = eventData['isEnabled'];
          break;
      }
    },
    onError: (error) {
      print('PTZ Event Error: $error');
    },
  );
}

void stopListening() {
  _ptzEventSubscription?.cancel();
  _ptzEventSubscription = null;
}
```

## Response Format
Tất cả các method sẽ trả về response theo format:
```dart
Map<String, dynamic> response = {
  'success': true/false,
  'message': 'Success/Error message',
  'data': {...} // Optional additional data
};
```

## Error Codes
- `-2001`: Không thể thêm collection point trong chế độ auto-patrol
- `-2002`: Cần ít nhất 2 collection points để bật auto-patrol

## Lưu ý quan trọng
1. **Khởi tạo**: Phải gọi `initializePtz` với deviceId trước khi sử dụng các chức năng khác
2. **Camera Connection**: Đảm bảo camera đã kết nối trước khi sử dụng PTZ
3. **Resource Management**: Nhớ dừng các hoạt động PTZ khi không sử dụng để tiết kiệm pin
4. **Thread Safety**: Tất cả callbacks sẽ được gọi trên main thread

## Example Complete Usage
```dart
class PtzController {
  static const MethodChannel _methodChannel = MethodChannel('ptz_control_method_channel');
  static const EventChannel _eventChannel = EventChannel('ptz_control_event_channel');

  // Initialize PTZ
  static Future<bool> initialize(String deviceId) async {
    try {
      final result = await _methodChannel.invokeMethod('initializePtz', {
        'deviceId': deviceId
      });
      return result['success'] == true;
    } catch (e) {
      print('PTZ initialization error: $e');
      return false;
    }
  }

  // Move camera
  static Future<bool> moveCamera(PtzDirection direction) async {
    try {
      final result = await _methodChannel.invokeMethod('startPtzControl', {
        'direction': direction.index
      });
      return result['success'] == true;
    } catch (e) {
      print('PTZ move error: $e');
      return false;
    }
  }

  // Stop camera movement
  static Future<bool> stopCamera() async {
    try {
      final result = await _methodChannel.invokeMethod('stopPtzControl');
      return result['success'] == true;
    } catch (e) {
      print('PTZ stop error: $e');
      return false;
    }
  }
}

enum PtzDirection {
  up, upRight, right, downRight, down, downLeft, left, upLeft
}
