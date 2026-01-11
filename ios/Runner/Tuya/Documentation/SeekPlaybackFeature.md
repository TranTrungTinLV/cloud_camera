# Tính Năng Tua Video Playback (Seek Playback)

## Tổng Quan

Tính năng tua video playback cho phép người dùng nhảy đến một thời điểm cụ thể trong video playback mà không cần phải chờ đợi video chạy từ đầu.

## Cách Hoạt Động

### 1. Luồng Dữ Liệu

```
Flutter UI → MethodChannel → TuyaPlaybackHandler → TuyaPlaybackService → ThingSmartCameraKit
```

### 2. Các Bước Thực Hiện

1. **Load Segments**: Khi query record time slices, hệ thống sẽ lưu trữ danh sách segments
2. **Tính Toán Timestamp**: Chuyển đổi timestamp trong ngày thành absolute timestamp
3. **Tìm Segment**: Tìm segment phù hợp chứa timestamp cần seek
4. **Bắt Đầu Playback**: Khởi động playback từ timestamp mới

### 3. Các Method Chính

#### TuyaPlaybackHandler.swift
```swift
case "seekTo":
  guard let timestampInDay = args["timestamp"] as? Int else {
    result(FlutterError(code: "MISSING_PARAMETER", message: "Thiếu timestamp parameter", details: nil))
    return
  }
  playbackService.seekToTimestamp(
    deviceId: devId,
    timestampInDay: timestampInDay,
    result: result)
```

#### TuyaPlaybackService.swift
```swift
func seekToTimestamp(deviceId: String, timestampInDay: Int, result: @escaping FlutterResult)
```

## Cách Sử Dụng

### Từ Flutter

```dart
// Seek đến timestamp 3600 (1 giờ) trong ngày
await MethodChannel('tuya_playback').invokeMethod('seekTo', {
  'devId': deviceId,
  'timestamp': 3600, // seconds from start of day
});
```

### Test Method

```dart
// Test seek với timestamp mặc định (1 giờ)
await MethodChannel('tuya_playback').invokeMethod('testSeek', {
  'devId': deviceId,
  'timestamp': 7200, // 2 giờ
});
```

## Xử Lý Lỗi

### Các Loại Lỗi

1. **CAMERA_NOT_FOUND**: Camera instance không tồn tại
2. **NO_SEGMENTS**: Chưa có segments nào được load
3. **SEGMENT_NOT_FOUND**: Không tìm thấy segment phù hợp với timestamp

### Fallback Logic

- Nếu timestamp < segment.startTime → play từ đầu segment
- Nếu timestamp > segment.endTime → play từ đầu segment
- Nếu timestamp trong khoảng hợp lệ → play tại timestamp đó

## Debug và Logging

### Debug Methods

```swift
private func debugCurrentSegments()
```

### Log Messages

- `⏩ [PlaybackService] Seeking to timestampInDay: X, absolute: Y`
- `✅ [PlaybackService] Found segment: start → end`
- `⚠️ [PlaybackService] Fallback: timestamp < segment.start`
- `✅ [PlaybackService] Seek completed: deviceId → playTime`

## So Sánh Với Android

### Android Implementation
```kotlin
fun seekToTimestamp(timestampInDay: Int, result: MethodChannel.Result) {
    val absoluteTimestamp = zeroClock + timestampInDay
    val segment = findSegmentForTimestamp(absoluteTimestamp)
    // ... logic tương tự
}
```

### iOS Implementation
```swift
func seekToTimestamp(deviceId: String, timestampInDay: Int, result: @escaping FlutterResult) {
    let absoluteTimestamp = playbackZeroClock + timestampInDay
    guard let segment = findSegmentForTimestamp(absoluteTimestamp) else {
        // ... error handling
    }
    // ... logic tương tự
}
```

## Lưu Ý Quan Trọng

1. **Segments Loading**: Phải load segments trước khi seek
2. **Timestamp Format**: Sử dụng seconds từ start of day
3. **State Management**: Cập nhật playback state sau khi seek
4. **Progress Timer**: Restart progress timer sau khi seek
5. **Error Handling**: Xử lý đầy đủ các trường hợp lỗi

## Testing

### Unit Tests
- Test tìm segment với timestamp hợp lệ
- Test fallback logic với timestamp ngoài range
- Test error handling với segments rỗng

### Integration Tests
- Test end-to-end seek functionality
- Test seek với các timestamp khác nhau
- Test seek trong các segment khác nhau
