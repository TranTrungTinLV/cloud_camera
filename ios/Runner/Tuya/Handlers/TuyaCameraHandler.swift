import Flutter
import ThingSmartCameraKit
import UIKit
import os.log

class TuyaCameraPlugin {
  static var sharedCamera: ThingSmartCameraType?
  static var deviceId: String?
}

@objc class TuyaCameraHandler: NSObject, FlutterPlugin, ThingSmartCameraDelegate {
  private var eventSink: FlutterEventSink?
  private var isConnected = false
  private var isStreaming = false
  private var currentDeviceId: String?
  private var isVideoViewReady = false
  private var hasNotifiedLiveStarted = false  // ✅ Tránh gửi live_started nhiều lần

  static func register(with registrar: FlutterPluginRegistrar) {
    let eventChannel = FlutterEventChannel(
      name: "tuya_camera_event",
      binaryMessenger: registrar.messenger()
    )

    let instance = TuyaCameraHandler()
    TuyaCameraHandler.setShared(instance)
    eventChannel.setStreamHandler(instance)

    let factory = TuyaCameraViewFactory(messenger: registrar.messenger())
    registrar.register(factory, withId: "tuya_camera_view")
  }

  // MARK: - Helper Methods

  /// Lấy đường dẫn Documents directory hiện tại
  private func getDocumentsDirectory() -> String {
    return NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first!
  }

  /// Tạo đường dẫn đầy đủ cho thumbnail từ tên file
  private func getThumbnailPath(for deviceId: String) -> String {
    let documentsPath = getDocumentsDirectory()
    return "\(documentsPath)/thumbnail_\(deviceId).jpg"
  }

  /// Tạo đường dẫn đầy đủ cho screenshot từ tên file
  private func getScreenshotPath(for deviceId: String) -> String {
    let documentsPath = getDocumentsDirectory()
    return "\(documentsPath)/screenshot_\(deviceId).jpg"
  }

  // MARK: - Camera Control
  private func connectCamera(deviceId: String) {
    // 1. Clean up existing connection
    if isConnected || TuyaCameraPlugin.sharedCamera != nil {
      disconnectCamera()

      // 🔧 CRITICAL: Delay để đảm bảo disconnect hoàn toàn trước khi connect mới
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
        self?.performConnect(deviceId: deviceId)
      }
      return
    }

    performConnect(deviceId: deviceId)
  }

  private func performConnect(deviceId: String) {
    // 2. Reset states for new connection
    isConnected = false
    isStreaming = false
    // ✅ KHÔNG reset isVideoViewReady - video view vẫn còn đó!
    // isVideoViewReady giữ nguyên để tracking được khi stream bắt đầu
    hasNotifiedLiveStarted = false

    // 3. Save device ID
    TuyaCameraPlugin.deviceId = deviceId
    currentDeviceId = deviceId

    // 4. ✅ Sử dụng TuyaCameraConnectionService để kết nối
    logInfo("🔌 Starting new connection for: \(deviceId)")
    TuyaCameraConnectionService.shared.connectCamera(
      deviceId: deviceId,
      delegate: self,
      videoView: nil  // Video view sẽ được attach sau từ TuyaCameraView
    ) { [weak self] result in
      guard let self = self else { return }

      switch result {
      case .success(let camera):
        TuyaCameraPlugin.sharedCamera = camera
        self.logInfo("✅ Camera instance created successfully")
      // Connection callback sẽ được nhận qua delegate cameraDidConnected

      case .failure(let error):
        self.sendEvent("error", message: error.localizedDescription)
        self.logError("❌ Camera connection failed: \(error.localizedDescription)")
      }
    }
  }

  private func disconnectCamera() {
    if isStreaming {
      // Chụp ảnh cuối cùng trước khi dừng preview để làm thumbnail
      captureThumbnail()
      TuyaCameraPlugin.sharedCamera?.stopPreview()
    }

    TuyaCameraPlugin.sharedCamera?.disConnect()
    TuyaCameraPlugin.sharedCamera = nil
    TuyaCameraPlugin.deviceId = nil
    // ✅ Reset tất cả state để tránh race condition
    isConnected = false
    isStreaming = false
    isVideoViewReady = false
    hasNotifiedLiveStarted = false
    currentDeviceId = nil

    sendEvent("live_stopped")
  }

  private func sendEvent(_ event: String, message: String? = nil, code: Int? = nil, data: [String: Any]? = nil) {
    DispatchQueue.main.async {
      var eventData: [String: Any] = ["event": event]
      if let message = message {
        eventData["message"] = message
      }
      if let code = code {
        eventData["code"] = code
        eventData["errorCode"] = code  // ✅ Thêm cả errorCode để Flutter có thể lấy được
      }
      if let data = data {
        eventData.merge(data) { _, new in new }
      }
      self.eventSink?(eventData)
    }
  }

  // MARK: - Save Thumbnails (UPDATED with Event)
  private func captureThumbnail() {
    guard let camera = TuyaCameraPlugin.sharedCamera,
      let deviceId = currentDeviceId
    else {
      logError("Camera hoặc deviceId không tồn tại")
      return
    }

    // Sử dụng helper methods để tạo đường dẫn
    let screenshotPath = getScreenshotPath(for: deviceId)
    let thumbnailPath = getThumbnailPath(for: deviceId)

    // Chụp ảnh và lưu
    let screenshot = (camera.snapShootSaved!)(atPath: screenshotPath, thumbnilPath: thumbnailPath)

    if screenshot != nil {
      // ✅ CHỈ LÀM DẤU là có thumbnail, KHÔNG lưu đường dẫn tuyệt đối
      UserDefaults.standard.set(true, forKey: "has_thumbnail_\(deviceId)")
      UserDefaults.standard.synchronize()  // Đảm bảo ghi ngay lập tức

      // 🔥 BẮN EVENT CHO FLUTTER
      sendEvent(
        "thumbnail_saved",
        data: [
          "deviceId": deviceId,
          "thumbnailPath": thumbnailPath,
          "screenshotPath": screenshotPath,
          "timestamp": Date().timeIntervalSince1970,
        ])

    } else {
      logError("❌ Không thể chụp thumbnail cho device \(deviceId)")

      // Bắn event lỗi
      sendEvent(
        "thumbnail_failed",
        data: [
          "deviceId": deviceId,
          "error": "Failed to capture thumbnail",
        ])
    }
  }

  // MARK: - ThingSmartCameraDelegate
  func cameraDidConnected(_ camera: any ThingSmartCameraType) {
    isConnected = true
    NotificationCenter.default.post(name: .cameraConnected, object: nil)

    // ✅ Wireless_awake đã được check trong TuyaCameraConnectionService.connectCamera()
    // Chỉ cần delay để camera ổn định rồi start preview
    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
      camera.startPreview(with: .standard)
    }
  }

  func cameraDisconnected(_ camera: ThingSmartCameraType, specificErrorCode errorCode: Int) {
    // ✅ Reset tất cả state khi disconnect
    isConnected = false
    isStreaming = false
    isVideoViewReady = false
    hasNotifiedLiveStarted = false

    sendEvent("live_stopped")
    sendEvent("error", message: "Disconnected", code: errorCode)
  }

  func cameraDidBeginPreview(_ camera: any ThingSmartCameraType) {
    isStreaming = true

    // ✅ KHÔNG gửi live_started ngay lập tức, đợi video view sẵn sàng
    checkAndSendLiveStarted()

    NotificationCenter.default.post(
      name: NSNotification.Name("StreamStartedNotification"),
      object: nil
    )
  }

  func cameraDidStopPreview(_ camera: ThingSmartCameraType) {
    isStreaming = false
    sendEvent("live_stopped")
  }

  func camera(
    _ camera: ThingSmartCameraType,
    didOccurredErrorAtStep errStepCode: ThingCameraErrorCode,
    specificErrorCode errorCode: Int
  ) {
    let errorMessage = "Error at step \(errStepCode.rawValue)"
    sendEvent("error", message: errorMessage, code: errorCode)
  }
  func notifyVideoViewReady() {
    isVideoViewReady = true
    logInfo("🎥 Video view is ready")

    // ✅ Kiểm tra và gửi live_started nếu cả 2 điều kiện đều OK
    checkAndSendLiveStarted()
  }

  // ✅ Hàm trung tâm để kiểm tra và gửi live_started
  private func checkAndSendLiveStarted() {
    print("🔍 [checkAndSendLiveStarted] isStreaming=\(isStreaming), isVideoViewReady=\(isVideoViewReady), hasNotified=\(hasNotifiedLiveStarted)")

    if isStreaming && !hasNotifiedLiveStarted {
      hasNotifiedLiveStarted = true
      sendEvent("live_started")
      logInfo("✅ Stream sẵn sàng - gửi live_started")
    } else {
      logInfo("⏳ Đang đợi: isStreaming=\(isStreaming), isVideoViewReady=\(isVideoViewReady)")
    }
  }

  func camera(
    _ camera: any ThingSmartCameraType,
    didReceiveVideoFrame frameInfo: [AnyHashable: Any]
  ) {
    // Handle video frame if needed
  }

  func camera(
    _ camera: any ThingSmartCameraType,
    didRenderVideoFrame frameInfo: [AnyHashable: Any]
  ) {
    // Handle rendered frame if needed
  }

  func cameraInitFailed(_ errorCode: ThingCameraErrorCode) {
      sendEvent("error", message: "Camera initialization failed", code: Int(errorCode.rawValue))
  }

  func camera(
    _ camera: any ThingSmartCameraType,
    didOccurredErrorAtStep errStepCode: ThingCameraErrorCode,
    specificErrorCode errorCode: Int,
    extErrorCodeInfo: any ThingSmartCameraExtErrorCodeInfo
  ) {
    let errorMessage = "Extended error at step \(errStepCode.rawValue)"
    sendEvent("error", message: errorMessage, code: errorCode)
  }
}

// MARK: - FlutterStreamHandler
extension TuyaCameraHandler: FlutterStreamHandler {
  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    self.eventSink = events

    if let deviceId = arguments as? String, !deviceId.isEmpty {
      connectCamera(deviceId: deviceId)
    } else {
      events(
        FlutterError(
          code: "NO_DEVICE_ID",
          message: "Device ID is required",
          details: nil
        )
      )
    }
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    disconnectCamera()
    self.eventSink = nil
    return nil
  }
}

// MARK: - Notification Extensions
extension Notification.Name {
  static let cameraConnected = Notification.Name("CameraConnected")
  static let cameraStreamStarted = Notification.Name("CameraStreamStarted")
  static let deviceIdAvailable = Notification.Name("DeviceIdAvailable")
}

// MARK: - Logging Helper
extension TuyaCameraHandler {
  private static let logger = OSLog(subsystem: "com.yourapp.camera", category: "TuyaCamera")

  private func logInfo(_ message: String) {
    os_log("%@", log: TuyaCameraHandler.logger, type: .info, message)
    print("[TuyaCamera] \(message)")
  }

  private func logError(_ message: String) {
    os_log("%@", log: TuyaCameraHandler.logger, type: .error, message)
    print("[TuyaCamera ERROR] \(message)")
  }
}
