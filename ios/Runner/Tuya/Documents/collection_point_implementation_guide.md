# Collection Point (Vị trí yêu thích) Implementation Guide

## Tổng quan
Chức năng Collection Point cho phép người dùng lưu các vị trí yêu thích của camera PTZ để có thể nhanh chóng di chuyển đến các vị trí này.

## Các chức năng chính

### 1. Kiểm tra hỗ trợ
- `isSupportCollectionPoint()`: Kiểm tra camera có hỗ trợ Collection Point không
- `couldOperateCollectionPoint()`: Kiểm tra có thể thao tác Collection Point không (chỉ khi không trong chế độ cruise)

### 2. Quản lý Collection Point
- `getCollectionPointList()`: Lấy danh sách các vị trí yêu thích
- `addCollectionPoint(name: String)`: Thêm vị trí yêu thích mới
- `deleteCollectionPoints(models: [CollectionPointModel])`: Xóa các vị trí yêu thích
- `renameCollectionPoint(model: CollectionPointModel, newName: String)`: Đổi tên vị trí yêu thích
- `viewCollectionPoint(model: CollectionPointModel)`: Di chuyển camera đến vị trí yêu thích

## Cấu trúc dữ liệu

### CollectionPointModel
```swift
struct CollectionPointModel {
  let devId: String        // ID thiết bị
  let pointId: String      // ID điểm yêu thích
  let mpId: String         // ID duy nhất trong thiết bị
  let name: String         // Tên điểm yêu thích
  let pic: String          // Đường dẫn ảnh
  let pos: String          // Thông tin vị trí
  let encryption: String   // Khóa giải mã ảnh
}
```

## Cách sử dụng từ Flutter

### 1. Khởi tạo PTZ
```dart
final result = await methodChannel.invokeMethod('initializePtz', {
  'deviceId': 'your_device_id'
});
```

### 2. Kiểm tra hỗ trợ
```dart
final isSupported = await methodChannel.invokeMethod('isSupportCollectionPoint');
final canOperate = await methodChannel.invokeMethod('couldOperateCollectionPoint');
```

### 3. Lấy danh sách vị trí yêu thích
```dart
final result = await methodChannel.invokeMethod('getCollectionPointList', {
  'devId': 'your_device_id'
});

if (result['success']) {
  final collectionPoints = result['data'] as List;
  // Xử lý danh sách vị trí yêu thích
}
```

### 4. Thêm vị trí yêu thích
```dart
final result = await methodChannel.invokeMethod('addCollectionPoint', {
  'devId': 'your_device_id',
  'name': 'Vị trí 1'
});
```

### 5. Xóa vị trí yêu thích
```dart
final result = await methodChannel.invokeMethod('deleteCollectionPoints', {
  'devId': 'your_device_id',
  'models': [
    {
      'devId': 'device_id',
      'pointId': 'point_id',
      'mpId': 'mp_id',
      'name': 'Vị trí 1',
      'pic': 'pic_url',
      'pos': 'position_data',
      'encryption': 'encryption_key'
    }
  ]
});
```

### 6. Đổi tên vị trí yêu thích
```dart
final result = await methodChannel.invokeMethod('renameCollectionPoint', {
  'devId': 'your_device_id',
  'model': {
    'devId': 'device_id',
    'pointId': 'point_id',
    'mpId': 'mp_id',
    'name': 'Vị trí 1',
    'pic': 'pic_url',
    'pos': 'position_data',
    'encryption': 'encryption_key'
  },
  'newName': 'Vị trí mới'
});
```

### 7. Di chuyển đến vị trí yêu thích
```dart
final result = await methodChannel.invokeMethod('viewCollectionPoint', {
  'devId': 'your_device_id',
  'model': {
    'devId': 'device_id',
    'pointId': 'point_id',
    'mpId': 'mp_id',
    'name': 'Vị trí 1',
    'pic': 'pic_url',
    'pos': 'position_data',
    'encryption': 'encryption_key'
  }
});
```

## Lưu ý quan trọng

1. **Khởi tạo**: Luôn gọi `initializePtz` trước khi sử dụng các chức năng Collection Point
2. **Điều kiện hoạt động**: Chỉ có thể thao tác Collection Point khi camera không trong chế độ cruise
3. **Xử lý lỗi**: Luôn kiểm tra `success` field trong response để xử lý lỗi
4. **Thread safety**: Tất cả callbacks đều được thực thi trên main thread

## Error Codes

- `PTZ_INIT_ERROR`: Lỗi khởi tạo PTZ
- `COLLECTION_POINT_ERROR`: Lỗi khi lấy danh sách Collection Point
- `ADD_COLLECTION_POINT_ERROR`: Lỗi khi thêm Collection Point
- `DELETE_COLLECTION_POINT_ERROR`: Lỗi khi xóa Collection Point
- `RENAME_COLLECTION_POINT_ERROR`: Lỗi khi đổi tên Collection Point
- `VIEW_COLLECTION_POINT_ERROR`: Lỗi khi di chuyển đến Collection Point
- `INVALID_ARGUMENTS`: Tham số không hợp lệ
- `INVALID_MODEL_DATA`: Dữ liệu model không hợp lệ

## Callbacks và Events

Service implement `ThingSmartPTZManagerDeletate` để nhận các callback:
- `collectionPointAction`: Khi có thao tác Collection Point
- `didUpdateCruiseSwitchState`: Khi trạng thái cruise thay đổi
- `didUpdateCruiseMode`: Khi chế độ cruise thay đổi
- `didUpdateMotionTrackingState`: Khi trạng thái motion tracking thay đổi

## Sửa lỗi đã hoàn thành

✅ **Lỗi "Extra arguments" đã được sửa**:
- Thêm initializer `init(devId:pointId:mpId:name:pic:pos:encryption:)` vào `CollectionPointModel`
- Sửa tất cả các chỗ khởi tạo `CollectionPointModel` trong Handler để sử dụng đúng initializer
- Đảm bảo tính nhất quán giữa Service và Handler layers
