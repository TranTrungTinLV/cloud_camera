# Tuya Playback Services

## Tổng quan
Đây là cấu trúc service mới được tách ra từ `TuyaPlaybackHandler.swift` để code dễ đọc và maintain hơn.

## Cấu trúc Files

### 1. TuyaPlaybackService.swift
**Service chính** quản lý tất cả logic playback:
- Singleton pattern với `shared` instance
- Quản lý các method chính: queryRecordDays, queryRecordTimeSliceByDay, startPlayback, pausePlayback, resumePlayback, stopPlayback
- Implement `ThingSmartCameraDelegate` để handle các callback từ camera
- Quản lý event sink cho Flutter communication

### 2. TuyaPlaybackCameraManager.swift
**Quản lý camera instances và connections**:
- Cache camera instances theo deviceId
- Tạo và quản lý camera connections
- Kiểm tra connection status
- Cleanup camera instances

### 3. TuyaPlaybackStateManager.swift
**Quản lý state của playback**:
- Lưu trữ playback state cho từng device
- Quản lý time slices, current index, playback time
- Cung cấp các method để update và query state

## Cách sử dụng

### Trong TuyaPlaybackHandler.swift
```swift
// Thay vì quản lý trực tiếp
private let playbackService = TuyaPlaybackService.shared

// Sử dụng service
playbackService.queryRecordDays(deviceId: deviceId, year: year, month: month, result: result)
playbackService.startPlayback(deviceId: deviceId, startTime: startTime, endTime: endTime, playTime: playTime, result: result)
```

### Event Handling
```swift
// Set event sink cho service
playbackService.setEventSink(events)

// Service sẽ tự động gửi events qua event sink
```

## Lợi ích

1. **Separation of Concerns**: Mỗi service có trách nhiệm riêng biệt
2. **Code Reusability**: Có thể sử dụng lại các service ở nhiều nơi
3. **Easier Testing**: Có thể test từng service riêng biệt
4. **Better Maintainability**: Code dễ đọc và maintain hơn
5. **Single Responsibility**: Mỗi class chỉ làm một việc cụ thể

## Data Flow

```
Flutter → TuyaPlaybackHandler → TuyaPlaybackService → TuyaPlaybackCameraManager → ThingSmartCamera
                ↓
        TuyaPlaybackStateManager (quản lý state)
```

## Migration Notes

- Tất cả logic cũ từ `TuyaPlaybackHandler` đã được chuyển sang các service
- Handler giờ chỉ đóng vai trò bridge giữa Flutter và Service
- Delegate methods được implement trong `TuyaPlaybackService`
- State management được tách riêng trong `TuyaPlaybackStateManager`
