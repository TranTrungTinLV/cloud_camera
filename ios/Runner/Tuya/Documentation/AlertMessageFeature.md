# Tuya Alert Message Feature - iOS Implementation

## Tổng quan

Feature này cung cấp các chức năng để quản lý alert messages từ các thiết bị camera Tuya trên iOS, tương tự như implementation trên Android.

## Cấu trúc Files

### 1. TuyaAlertMessageHandler.swift
- **Vị trí**: `ios/Runner/Tuya/Handlers/TuyaAlertMessageHandler.swift`
- **Chức năng**: Xử lý các method calls từ Flutter thông qua channel "tuya_alert_message"
- **Methods được hỗ trợ**:
  - `getAllMessages`: Lấy tất cả messages với pagination
  - `getMessagesByDeviceId`: Lấy messages theo device ID
  - `queryAlertDays`: Query các ngày có alert trong tháng
  - `getAlertListForDay`: Lấy danh sách alert cho một ngày cụ thể
  - `getAlertClassifications`: Lấy danh sách các loại alert classifications

### 2. TuyaAlertMessageService.swift
- **Vị trí**: `ios/Runner/Tuya/Services/AlertMessage/TuyaAlertMessageService.swift`
- **Chức năng**: Implement logic business cho alert messages
- **Tính năng**:
  - Xử lý authentication check
  - Tạo mock data cho testing
  - Hỗ trợ pagination
  - Error handling

## Cách sử dụng từ Flutter

### 1. Lấy tất cả messages
```dart
final result = await platform.invokeMethod('getAllMessages', {
  'offset': 0,
  'limit': 30,
});
```

### 2. Lấy messages theo device ID
```dart
final result = await platform.invokeMethod('getMessagesByDeviceId', {
  'deviceId': 'your_device_id',
  'offset': 0,
  'limit': 30,
});
```

### 3. Query alert days trong tháng
```dart
final result = await platform.invokeMethod('queryAlertDays', {
  'year': 2025,
  'month': 1,
});
```

### 4. Lấy alert list cho một ngày
```dart
final result = await platform.invokeMethod('getAlertListForDay', {
  'startTime': 1640995200, // timestamp
  'endTime': 1641081600,   // timestamp
  'msgCodes': ['ipc_motion', 'ipc_human', 'ipc_bang'],
});
```

### 5. Lấy alert classifications
```dart
final result = await platform.invokeMethod('getAlertClassifications');
```

## Response Format

### Messages Response
```json
{
  "messages": [
    {
      "id": "msg_deviceId_0",
      "deviceId": "device_id",
      "deviceName": "Camera Name",
      "msgCode": "ipc_motion",
      "msgType": "alert",
      "timestamp": 1640995200,
      "content": "Alert message content",
      "isRead": false,
      "imageUrl": "https://example.com/alert.jpg",
      "videoUrl": "https://example.com/alert.mp4"
    }
  ],
  "total": 100,
  "offset": 0,
  "limit": 30
}
```

### Alert Days Response
```json
[1, 5, 10, 15, 20, 25, 30]
```

### Alert List Response
```json
[
  {
    "id": "alert_deviceId_0",
    "deviceId": "device_id",
    "deviceName": "Camera Name",
    "msgCode": "ipc_motion",
    "msgType": "alert",
    "timestamp": 1640995200,
    "content": "Motion detected",
    "isRead": false,
    "imageUrl": "https://example.com/alert.jpg",
    "videoUrl": "https://example.com/alert.mp4",
    "location": {
      "lat": 10.762622,
      "lon": 106.660172
    }
  }
]
```

### Alert Classifications Response
```json
[
  {
    "code": "ipc_motion",
    "name": "Motion Detection",
    "description": "Motion detected in camera view"
  },
  {
    "code": "ipc_human",
    "name": "Human Detection",
    "description": "Human detected in camera view"
  }
]
```

## Error Handling

Tất cả methods đều có error handling với các error codes:
- `INVALID_ARGS`: Arguments không hợp lệ
- `GET_MESSAGES_FAILED`: Lỗi khi lấy messages
- `GET_MESSAGES_BY_DEVICE_FAILED`: Lỗi khi lấy messages theo device
- `QUERY_ALERT_DAYS_FAILED`: Lỗi khi query alert days
- `GET_ALERT_LIST_FAILED`: Lỗi khi lấy alert list
- `GET_ALERT_CLASSIFICATIONS_FAILED`: Lỗi khi lấy classifications

## Mock Data

Hiện tại service sử dụng mock data để testing. Trong production, cần thay thế bằng:
- Tuya SDK APIs thực tế
- Database queries
- Network requests

## Đăng ký Channel

Channel "tuya_alert_message" đã được đăng ký trong `AppDelegate.swift`:

```swift
registerPluginSafely("tuya_alert_message") { registrar in
  let alertHandler = TuyaAlertMessageHandler(messenger: registrar.messenger())
  print("✅ TuyaAlertMessageHandler registered")
}
```

## Logging

Tất cả operations đều có logging chi tiết với prefix:
- `📨 TuyaAlertMessageHandler`: Handler operations
- `🔍 TuyaAlertMessageService`: Service operations
- `📅`: Date-related operations
- `📋`: List operations
- `🏷️`: Classification operations

## Tương thích với Android

Implementation này tương thích hoàn toàn với Android implementation, sử dụng cùng:
- Channel name: "tuya_alert_message"
- Method names
- Parameter names
- Response formats
