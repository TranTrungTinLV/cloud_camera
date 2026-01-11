# 🎬 Picture-in-Picture (PiP) Feature Guide

## 📋 Tổng quan

Tính năng Picture-in-Picture (PiP) cho phép người dùng xem video camera Tuya trong một cửa sổ nhỏ floating trên màn hình, ngay cả khi đang sử dụng các ứng dụng khác.

## ✅ Yêu cầu

### iOS Requirements
- **iOS Version**: iOS 15.0+ (cho System PiP), iOS 13.0+ (cho In-app PiP)
- **Background Modes**: Audio, AirPlay, and Picture in Picture
- **Permissions**: Microphone (cho audio stream)

### Cấu hình đã thực hiện

#### 1. Info.plist
```xml
<key>UIBackgroundModes</key>
<array>
    <string>audio</string>
</array>
```

#### 2. thing_custom_config.json
```json
{
  "config": {
    "need_backgroud_audio": true
  }
}
```

## 🏗️ Kiến trúc

### 1. Native Layer (iOS)

**File**: `ios/Runner/Tuya/Handlers/TuyaPipHandler.swift`

**Chức năng chính**:
- ✅ Kiểm tra hỗ trợ PiP trên thiết bị
- ✅ Quản lý System PiP (iOS 15.0+)
- ✅ Fallback sang In-app PiP nếu không hỗ trợ
- ✅ Xử lý lifecycle events của PiP
- ✅ Thông báo state changes về Flutter

**Method Channels**:
```
tuya_pip
├── checkPipSupport() -> {isSupported, iosVersion, isSystemPip}
├── startPip(deviceId) -> {success, type, message}
├── stopPip() -> {success, message}
└── isPipActive() -> bool

Events (từ Native -> Flutter):
├── onPipStateChanged(isActive, event)
├── onPipError(error)
├── onPipRestoreUI()
└── onPipPlaybackStateChanged(isPlaying)
```

### 2. Flutter Layer

**File**: `lib/src/features/videos/utils/pip_service.dart`

**Class**: `PipService` (Singleton)

**Chức năng**:
- ✅ Bridge giữa Flutter và Native
- ✅ Quản lý event listeners
- ✅ Cung cấp API đơn giản cho UI

**API**:
```dart
// Kiểm tra hỗ trợ
final result = await PipService().checkPipSupport();

// Bắt đầu PiP
final startResult = await PipService().startPip(deviceId);

// Dừng PiP
final success = await PipService().stopPip();

// Kiểm tra trạng thái
final isActive = await PipService().isPipActive();

// Listeners
PipService().addStateChangeListener((isActive, event) {
  print('PiP state: $isActive, event: $event');
});
```

### 3. UI Integration

**File**: `lib/src/features/videos/presentation/views/live_view_screen.dart`

**Integration**:
```dart
// 1. Initialize PiP trong initState()
_initializePip();

// 2. Handle PiP tap
Future<void> _handlePipTap() async {
  if (_isPipActive) {
    await _pipService.stopPip();
  } else {
    await _pipService.startPip(deviceId);
  }
}

// 3. Pass callback to MainControlBarWidget
MainControlBarWidget(
  onPipTap: _isPipSupported ? _handlePipTap : null,
  ...
)
```

## 📱 User Flow

### Bật PiP

```
1. User mở Live View screen
2. Video stream đang chạy
3. User tap vào nút PiP
   ├── iOS 15.0+: System PiP được kích hoạt
   │   ├── Video hiển thị trong floating window của hệ thống
   │   ├── User có thể drag, resize PiP window
   │   └── PiP vẫn hoạt động khi app ở background
   └── iOS < 15.0: In-app PiP được kích hoạt
       ├── Video hiển thị trong custom floating view
       ├── User có thể drag PiP view
       └── PiP tự động tắt khi app vào background
```

### Tắt PiP

```
1. User tap lại nút PiP
   └── PiP window đóng, video quay lại full view

2. User tap "X" trên PiP window (System PiP)
   └── PiP đóng, trigger restore UI event

3. App vào background (In-app PiP only)
   └── PiP tự động tắt
```

## 🔧 Cấu hình Tuya Panel

### Trên Tuya Developer Platform:

1. Đăng nhập vào [Tuya Developer Platform](https://developer.tuya.com/)
2. Vào **Product** > **Development**
3. Chọn sản phẩm camera của bạn
4. Vào **Device Interaction** > **Panel Control**
5. Chọn panel và click **Edit Panel**
6. Vào **Configure Functions**
7. ✅ Enable **FloatingWindow**
8. Click **Save**

## 🎨 UI Elements

### Icon Asset

**Required**: Thêm icon PiP vào assets

```
assets/images/live/pip_icon.png
```

**Gợi ý**: Sử dụng icon "picture in picture" từ SF Symbols hoặc Material Icons

### Button trong Main Control Bar

```dart
// Button sẽ hiện nếu PiP được hỗ trợ
if (widget.onPipTap != null)
  _buildControlBarItem(
    imagePath: 'assets/images/live/pip_icon.png',
    onTap: widget.onPipTap!,
    isActive: false,
  ),
```

## 🐛 Debug & Troubleshooting

### Check PiP Support

```dart
final result = await PipService().checkPipSupport();
print('PiP Supported: ${result.isSupported}');
print('PiP Type: ${result.pipType}');
print('iOS Version: ${result.iosVersion}');
```

### Common Issues

#### 1. PiP không hoạt động trên iOS 15+

**Nguyên nhân**:
- Background Modes chưa được enable
- `need_backgroud_audio` chưa được set trong config

**Giải pháp**:
```
1. Xcode > Project Settings > Signing & Capabilities
2. + Capability > Background Modes
3. ✅ Enable "Audio, AirPlay, and Picture in Picture"
```

#### 2. PiP window màn hình đen

**Nguyên nhân**:
- Video view chưa sẵn sàng
- Stream chưa được khởi động

**Giải pháp**:
```dart
// Kiểm tra stream trước khi start PiP
if (!_videoControlsBloc.state.hasActiveStream) {
  ToastMessage.showErrorToast('Vui lòng khởi động video trước');
  return;
}
```

#### 3. In-app PiP không thể drag

**Nguyên nhân**: Gesture recognizer conflict

**Giải pháp**: Đã được xử lý trong `TuyaPipHandler.swift` với `UIPanGestureRecognizer`

### Logs để debug

```bash
# iOS Native logs
🎬 PiP Support: YES/NO
🎬 PiP Type: system/inapp
🎬 Starting PiP for device: xxx
✅ PiP started successfully
⏹️ PiP will stop
✅ PiP did stop

# Flutter logs
🎬 PiP Support: true
🎬 Starting PiP for device: xxx
✅ PiP started successfully with type: PipType.system
🎬 PiP State Changed: isActive=true, event=didStart
```

## 📝 Testing Checklist

### Manual Testing

- [ ] Test PiP trên iOS 15.0+
- [ ] Test PiP trên iOS < 15.0
- [ ] Drag PiP window
- [ ] Resize PiP window (System PiP)
- [ ] Double tap để close (In-app PiP)
- [ ] App vào background với PiP active
- [ ] App quay lại foreground
- [ ] Rotate device khi PiP active
- [ ] Stop PiP bằng button
- [ ] Video quality khi ở PiP mode

### Edge Cases

- [ ] Start PiP khi video chưa load
- [ ] Start PiP khi ở private mode
- [ ] Multiple PiP instances (shouldn't happen)
- [ ] PiP khi low memory
- [ ] PiP khi battery thấp

## 🚀 Future Enhancements

### Planned Features

1. **PiP Controls**
   - Play/Pause trong PiP window
   - Volume control
   - Quality selector

2. **Multi-camera PiP**
   - Hỗ trợ nhiều camera cùng lúc
   - Grid view trong PiP

3. **Smart PiP**
   - Auto-enable PiP khi minimize app
   - Position memory (nhớ vị trí PiP)
   - Size presets

## 📚 References

- [Tuya PiP Documentation](https://developer.tuya.com/en/docs/app-development/ipc-pip?id=Ke0b2snvrf2ae)
- [Apple PiP Documentation](https://developer.apple.com/documentation/avkit/adopting_picture_in_picture_in_a_standard_player)
- [Flutter Method Channels](https://docs.flutter.dev/platform-integration/platform-channels)

## 📞 Support

Nếu gặp vấn đề, vui lòng:
1. Check logs trong Xcode và Flutter console
2. Verify configuration (Info.plist, thing_custom_config.json)
3. Test trên thiết bị thật (không phải simulator)
4. Contact: hoangquochuy@magiwan.com

---

**Last Updated**: January 2025
**Version**: 1.0.0
**Author**: Hoang Quoc Huy

