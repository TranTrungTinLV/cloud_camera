# 📷 Camera Device Pairing - Luồng cải thiện

## 🎯 Mục tiêu
Tài liệu này mô tả luồng pairing camera device đã được cải thiện theo [Tuya QR Code Pairing Documentation](https://developer.tuya.com/en/docs/app-development/iOS-network-scan?id=Kaixwdrrq3e3p).

## 📋 So sánh với Tuya Docs

### ✅ Tuân thủ theo Tuya:
1. **Token Generation**: Sử dụng `getTokenWithHomeId` để lấy token từ cloud
2. **QR Format**: JSON format `{"s": ssid, "p": password, "t": token}`
3. **Event Stream**: Sử dụng EventChannel để listen pairing result (hỗ trợ iOS & Android)
4. **Timeout**: Có mechanism timeout cho pairing process

### 🚀 Cải thiện bổ sung:
1. **Chi tiết trạng thái**: Thêm các status trung gian để user biết quá trình đang diễn ra
2. **Error Handling**: Cải thiện error messages và debugging
3. **UI/UX**: Hiển thị progress rõ ràng với icons và colors phù hợp

## 🔄 Luồng Pairing Process

### 1. **Initial** → **Getting Token**
```dart
// User scan QR or start pairing
_devicePairingBloc.add(ProcessQrDataEvent(rawQrData: qrData));
```

### 2. **Getting Token** → **Token Ready**
```dart
// Lấy token từ Tuya cloud
final token = await GetTokenHomeIdUseCase()(homeId);
// QR code được tạo với format: {"s": ssid, "p": password, "t": token}
```

### 3. **Token Ready** → **Waiting**
```dart
// Hiển thị QR code cho camera quét
// Bắt đầu listen pairing events
_listenPairingResult(emit, qrConfig);
```

### 4. **Waiting** → **Scanned**
```dart
// Camera quét QR thành công
status: PairingStatus.scanned
message: "✅ Thiết bị đã quét QR code thành công!"
```

### 5. **Scanned** → **Connecting**
```dart
// Camera bắt đầu kết nối WiFi
status: PairingStatus.connecting
message: "📡 Thiết bị đang kết nối WiFi..."
```

### 6. **Connecting** → **Connected** ⭐
```dart
// Camera đã kết nối WiFi thành công
status: PairingStatus.connected
message: "🌐 Thiết bị đã kết nối WiFi thành công!"
```

### 7. **Connected** → **Registering**
```dart
// Đăng ký device với Tuya cloud
status: PairingStatus.registering
message: "📝 Đang đăng ký thiết bị với Tuya cloud..."
```

### 8. **Registering** → **Device Ready**
```dart
// Device sẵn sàng sử dụng
status: PairingStatus.deviceReady
message: "🎉 Thiết bị đã sẵn sàng sử dụng!"
```

### 9. **Device Ready** → **Success**
```dart
// Hoàn tất toàn bộ process
status: PairingStatus.success
// Navigate to SetupCompleteView
```

## 🛠️ Native Implementation Required

### iOS (Swift/Objective-C)
```swift
// File: TuyaDevicePairingPlugin.swift
class TuyaDevicePairingPlugin: NSObject, FlutterPlugin {

    func getTokenWithHomeId(homeId: String) -> String {
        // Implement Tuya SDK: ThingSmartActivator.getTokenWithHomeId
    }

    func startPairingQRCode(ssid: String, password: String, token: String) {
        // Implement: ThingSmartActivator.startConfigWiFi(QRCode mode)
    }

    func listenPairingCallback() {
        // Implement: ThingSmartActivatorDelegate callback
        // Send events to Flutter via EventChannel
    }
}
```

### Android (Kotlin/Java)
```kotlin
// File: TuyaDevicePairingPlugin.kt
class TuyaDevicePairingPlugin: FlutterPlugin, MethodCallHandler {

    fun getTokenWithHomeId(homeId: String): String {
        // Implement Tuya SDK equivalent
    }

    fun startPairingQRCode(ssid: String, password: String, token: String) {
        // Implement Android Tuya SDK QR pairing
    }

    fun listenPairingCallback() {
        // Send status updates to Flutter EventChannel
    }
}
```

## 📱 UI States

### 🎨 Status Colors & Icons:
- `gettingToken`: 🔵 Indigo + 🔄 Loading
- `tokenReady`: 🔵 Blue + 📱 QR Code
- `waiting`: 🔵 Blue + 🔄 Loading
- `scanned`: 🟢 Green + ✅ QR Scanner
- `connecting`: 🟠 Orange + 🔄 Loading
- `connected`: 🟢 Green + 📶 WiFi
- `registering`: 🟣 Purple + 🔄 Loading
- `deviceReady`: 🟢 Dark Green + 🎯 Device Hub
- `success`: 🟢 Green + ✅ Check Circle

## 🔧 Configuration

### Method Channel: `tuya_device_pairing`
```dart
- getTokenWithHomeId(homeId: String) -> String
- startPairingQRCode(ssid, password, token, timeout) -> bool
- stopPairing() -> void
```

### Event Channel: `tuya_pairing_events`
```dart
Stream<Map<String, dynamic>> {
  "status": "connected", // one of: scanned, connecting, connected, registering, deviceReady, success, failed
  "deviceId": "device123",
  "deviceName": "Camera Device",
  "error": null
}
```

## 🚨 Lưu ý quan trọng

1. **Hàm `_listenPairingResult` hoạt động cho cả iOS & Android** vì sử dụng Flutter EventChannel
2. **Trạng thái `connected`** bây giờ được bắt rõ ràng để user biết camera đã kết nối WiFi
3. **Native implementation** cần tuân thủ Tuya SDK docs để gửi đúng events
4. **Error handling** đã được cải thiện với timeout và proper cleanup

## 🔄 Testing

### Test Cases:
1. ✅ QR scan successful → scanned status
2. ✅ WiFi connection → connected status
3. ✅ Device registration → deviceReady status
4. ❌ WiFi connection failed → failed status
5. ⏰ Timeout scenarios → timeout status

---
*Cập nhật: Luồng đã được cải thiện theo Tuya documentation với các trạng thái chi tiết hơn.*



Video_Live_Flow
1. Flutter: OpenVideoStreamEvent(devId)
    ↓
2. Flutter: MockVideoDataSource.openStream(devId)
    ↓
3. Flutter → iOS: openLiveView(devId)
    ↓
4. iOS: TuyaCameraHandler.handleConnectCamera()
    ↓
5. iOS: Tự động lấy p2pType từ device.skills
    ↓
6. iOS: TuyaCameraService.connectCamera(deviceId, p2pType)
    ↓
7. iOS: ThingSmartCameraFactory.camera() + camera.connect()
    ↓
8. iOS: Delegate callback: cameraDidConnected()
    ↓
9. Flutter → iOS: startLiveStream()
    ↓
10. iOS: TuyaCameraService.startLiveStream()
    ↓
11. iOS: camera.startPreview()
    ↓
12. iOS: Delegate callback: cameraDidBeginPreview()
    ↓
13. iOS: Post "CameraVideoViewReady" notification
    ↓
14. Flutter: VideoStreamWidget tạo UiKitView với viewType: "camera_video_view"
    ↓
15. iOS: CameraVideoViewFactory.create() được gọi
    ↓
16. iOS: CameraVideoView.init() được gọi
    ↓
17. iOS: CameraVideoView.setupVideoView()
    ↓
18. iOS: TuyaCameraService.getVideoView() trả về video view
    ↓
19. iOS: addVideoViewToContainer() - Video hiển thị thành công! 🎉
