# Notifications Feature

## Tổng quan

Feature này cung cấp chức năng quản lý thông báo đẩy (push notifications) sử dụng Tuya SDK theo Clean Architecture.

## Cấu trúc

```
lib/src/features/notifications/
├── data/
│   ├── datasources/
│   │   └── notifications_remote_datasource.dart
│   ├── models/
│   │   └── notification_settings_model.dart
│   └── repositories/
│       └── notifications_repository_impl.dart
├── domain/
│   ├── entities/
│   │   └── notification_settings.dart
│   ├── repositories/
│   │   └── notifications_repository.dart
│   └── usecases/
│       ├── get_push_status.dart
│       └── set_push_status.dart
├── presentation/
│   └── bloc/
│       ├── notifications_bloc.dart
│       ├── notifications_event.dart
│       └── notifications_state.dart
├── di/
│   └── notifications_di.dart
└── notifications.dart
```

## Các chức năng chính

### 1. Kiểm tra trạng thái thông báo
- `getPushStatus()`: Kiểm tra trạng thái bật/tắt thông báo chính
- `getDevicePushStatus()`: Kiểm tra trạng thái thông báo thiết bị
- `getFamilyPushStatus()`: Kiểm tra trạng thái thông báo gia đình
- `getNoticePushStatus()`: Kiểm tra trạng thái thông báo thông báo

### 2. Bật/tắt thông báo
- `setPushStatus(bool enable)`: Bật/tắt thông báo chính
- `setDevicePushStatus(bool enable)`: Bật/tắt thông báo thiết bị
- `setFamilyPushStatus(bool enable)`: Bật/tắt thông báo gia đình
- `setNoticePushStatus(bool enable)`: Bật/tắt thông báo thông báo

## Cách sử dụng

### 1. Khởi tạo DI
```dart
// Trong injection_container.dart
NotificationsDI.init();
```

### 2. Sử dụng trong Bloc
```dart
// Lấy trạng thái
context.read<NotificationsBloc>().add(GetPushStatusRequested());

// Set trạng thái
context.read<NotificationsBloc>().add(SetPushStatusRequested(true));
```

### 3. Lắng nghe state
```dart
BlocListener<NotificationsBloc, NotificationsState>(
  listener: (context, state) {
    if (state is GetPushStatusSuccess) {
      // Xử lý khi lấy thành công
      bool isEnabled = state.isPushEnabled;
    } else if (state is SetPushStatusSuccess) {
      // Xử lý khi set thành công
      bool isEnabled = state.isPushEnabled;
    } else if (state is NotificationsFailure) {
      // Xử lý lỗi
      handleError(context, state.message);
    }
  },
  child: YourWidget(),
)
```

## Native Implementation

### iOS
- File: `ios/Runner/Tuya/Handlers/NotificationsHandler.swift`
- Sử dụng Tuya SDK: `ThingSmartSDK.sharedInstance()`

### Android
- File: `android/app/src/main/kotlin/com/camera_app/data/datasource/NotificationsRemoteDataSourceImpl.kt`
- Sử dụng Tuya SDK: `ThingHomeSdk.getUserInstance()`

## API Reference

### Tuya SDK iOS
```objc
// Kiểm tra trạng thái
[[ThingSmartSDK sharedInstance] getPushStatusWithSuccess:^(BOOL result) {
    // result == YES: bật, result == NO: tắt
} failure:^(NSError *error) {
    // Xử lý lỗi
}];

// Set trạng thái
[[ThingSmartSDK sharedInstance] setPushStatusWithStatus:YES success:^{
    // Thành công
} failure:^(NSError *error) {
    // Xử lý lỗi
}];
```

### Tuya SDK Android
```kotlin
// Kiểm tra trạng thái
ThingHomeSdk.getUserInstance().getPushStatus(object : IResultCallback {
    override fun onSuccess() {
        // Thành công
    }
    override fun onError(code: String, error: String) {
        // Xử lý lỗi
    }
})

// Set trạng thái
ThingHomeSdk.getUserInstance().setPushStatus(true, object : IResultCallback {
    override fun onSuccess() {
        // Thành công
    }
    override fun onError(code: String, error: String) {
        // Xử lý lỗi
    }
})
```

## Tích hợp với Setting Screen

Feature này đã được tích hợp với `setting_user_screen.dart` để hiển thị toggle button cho thông báo đẩy.

### Cách hoạt động:
1. Khi màn hình được load, tự động gọi `GetPushStatusRequested()`
2. Khi user toggle switch, gọi `SetPushStatusRequested(value)`
3. UI tự động cập nhật dựa trên state từ Bloc

## Lưu ý

- Đảm bảo đã khởi tạo Tuya SDK trước khi sử dụng
- Cần xử lý permission cho notifications trên Android
- Một số API của Tuya SDK có thể không trả về giá trị thực tế trong callback success, cần xử lý riêng
