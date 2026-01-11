# Tuya Home Management - Hướng dẫn sử dụng

## Tổng quan

Home Management là chức năng quan trọng trong Tuya SDK, cho phép bạn tạo và quản lý các "home" (ngôi nhà) để nhóm các thiết bị IoT. **Theo tài liệu chính thức của Tuya, bạn cần có `homeId` để lấy token cho việc pairing device.**

Tài liệu tham khảo: [Tuya iOS Home Management](https://developer.tuya.com/en/docs/app-development/iOS_family?id=Kaixeor409hck)

## Luồng sử dụng cơ bản

```
1. User Login → 2. Create Home → 3. Get HomeId → 4. Get Token → 5. Pair Device
```

## API Methods

### 1. Tạo Home mới

**Channel**: `tuya_home`
**Method**: `createHome`

**Parameters**:
```dart
{
  "homeName": "My Home",           // Tên của home
  "geoName": "Ho Chi Minh City",   // Địa chỉ
  "rooms": ["Living Room", "Bedroom"], // Danh sách phòng (optional)
  "latitude": 10.8231,             // Vĩ độ (optional)
  "longitude": 106.6297            // Kinh độ (optional)
}
```

**Response**:
```dart
{
  "success": true,
  "homeId": 123456789              // ID của home vừa tạo
}
```

**Example Flutter**:
```dart
final result = await methodChannel.invokeMethod('createHome', {
  'homeName': 'My Smart Home',
  'geoName': 'Ho Chi Minh City',
  'rooms': ['Living Room', 'Kitchen', 'Bedroom'],
  'latitude': 10.8231,
  'longitude': 106.6297,
});

if (result['success']) {
  final homeId = result['homeId'];
  print('Home created with ID: $homeId');
  // Lưu homeId để sử dụng cho device pairing
}
```

### 2. Lấy danh sách Homes

**Method**: `getHomeList`

**Parameters**: Không cần

**Response**:
```dart
{
  "success": true,
  "homes": [
    {
      "homeId": 123456789,
      "name": "My Home",
      "geoName": "Ho Chi Minh City",
      "latitude": 10.8231,
      "longitude": 106.6297,
      "roomList": [
        {
          "roomId": 1,
          "name": "Living Room"
        }
      ]
    }
  ]
}
```

**Example Flutter**:
```dart
final result = await methodChannel.invokeMethod('getHomeList');

if (result['success']) {
  final homes = result['homes'] as List;
  for (var home in homes) {
    print('Home: ${home['name']} (ID: ${home['homeId']})');
  }
}
```

### 3. Lấy chi tiết Home

**Method**: `getHomeDetail`

**Parameters**:
```dart
{
  "homeId": 123456789
}
```

**Response**:
```dart
{
  "success": true,
  "homeDetail": {
    "homeId": 123456789,
    "name": "My Home",
    "geoName": "Ho Chi Minh City",
    "latitude": 10.8231,
    "longitude": 106.6297,
    "admin": true,
    "roomList": [...],
    "deviceList": [...],
    "groupList": [...]
  }
}
```

### 4. Cập nhật thông tin Home

**Method**: `updateHomeInfo`

**Parameters**:
```dart
{
  "homeId": 123456789,
  "homeName": "Updated Home Name",
  "geoName": "New Address",
  "latitude": 10.8231,
  "longitude": 106.6297
}
```

### 5. Xóa Home

**Method**: `deleteHome`

**Parameters**:
```dart
{
  "homeId": 123456789
}
```

### 6. Lấy thông tin thời tiết

**Method**: `getHomeWeather`

**Parameters**:
```dart
{
  "homeId": 123456789
}
```

**Response**:
```dart
{
  "success": true,
  "weather": {
    "condition": "sunny",
    "iconUrl": "https://...",
    "inIconUrl": "https://...",
    "temp": 28
  }
}
```

## Tích hợp với Device Pairing

Sau khi có `homeId`, bạn có thể sử dụng nó để lấy token cho device pairing:

```dart
// 1. Tạo hoặc lấy homeId
final homeResult = await methodChannel.invokeMethod('getHomeList');
final homeId = homeResult['homes'][0]['homeId'];

// 2. Lấy token để pairing device
final tokenResult = await devicePairingChannel.invokeMethod('getToken', {
  'homeId': homeId,
});

final token = tokenResult; // Token để pairing

// 3. Bắt đầu pairing device
await devicePairingChannel.invokeMethod('startPairingQRCode', {
  'ssid': 'WiFi_Name',
  'password': 'wifi_password',
  'token': token,
});
```

## Error Handling

```dart
try {
  final result = await methodChannel.invokeMethod('createHome', params);

  if (result['success']) {
    // Xử lý thành công
  }
} on PlatformException catch (e) {
  switch (e.code) {
    case 'CREATE_HOME_FAILED':
      print('Tạo home thất bại: ${e.message}');
      break;
    case 'INVALID_ARGUMENTS':
      print('Tham số không hợp lệ: ${e.message}');
      break;
    default:
      print('Lỗi không xác định: ${e.message}');
  }
}
```

## Best Practices

### 1. Lưu trữ HomeId
```dart
class HomeManager {
  static int? _currentHomeId;

  static Future<void> setCurrentHome(int homeId) async {
    _currentHomeId = homeId;
    // Lưu vào SharedPreferences hoặc secure storage
  }

  static int? getCurrentHomeId() => _currentHomeId;
}
```

### 2. Kiểm tra Home trước khi pairing
```dart
Future<bool> ensureHomeExists() async {
  final homes = await getHomeList();

  if (homes.isEmpty) {
    // Tạo home mặc định
    final homeId = await createDefaultHome();
    HomeManager.setCurrentHome(homeId);
    return true;
  } else {
    HomeManager.setCurrentHome(homes.first['homeId']);
    return true;
  }
}
```

### 3. Handle App State
```dart
class TuyaHomeService {
  static Future<void> initializeHome() async {
    // Kiểm tra user đã login chưa
    final isLoggedIn = await checkUserSession();
    if (!isLoggedIn) {
      throw Exception('User not logged in');
    }

    // Lấy hoặc tạo home
    await ensureHomeExists();
  }
}
```

## Troubleshooting

### 1. "Invalid homeId" Error
- Kiểm tra homeId có đúng kiểu Int64 không
- Đảm bảo homeId tồn tại trong danh sách homes
- Kiểm tra user có quyền truy cập home không

### 2. "Home creation failed"
- Kiểm tra user đã login chưa
- Xác minh tham số latitude/longitude hợp lệ
- Đảm bảo homeName không rỗng

### 3. "Cannot get token"
- Đảm bảo homeId đã được tạo thành công
- Kiểm tra quyền admin của user trong home
- Verify network connection

## iOS Implementation Notes

Các file liên quan:
- `TuyaHomeService.swift`: Business logic cho home management
- `TuyaHomeHandler.swift`: Flutter channel handler
- `TuyaError.swift`: Error definitions cho home operations

## Flow Diagram

```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│   App Start │───▶│ User Login  │───▶│ Get/Create  │───▶│ Device      │
│             │    │             │    │    Home     │    │  Pairing    │
└─────────────┘    └─────────────┘    └─────────────┘    └─────────────┘
                                             │
                                             ▼
                                      ┌─────────────┐
                                      │ Store       │
                                      │ HomeId      │
                                      └─────────────┘
```

Theo tài liệu chính thức của Tuya, việc có homeId là **bắt buộc** để thực hiện device pairing. Đây là lý do tại sao chức năng Home Management rất quan trọng trong workflow của ứng dụng IoT.
