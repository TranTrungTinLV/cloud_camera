//
//  TuyaCameraInstance.swift
//  Runner
//
//  Created by Hoang Quoc Huy on 25/10/25.
//

import Flutter
import ThingSmartCameraKit
import UIKit

// MARK: - VideoViewIndexPair for multi-lens binding
/// Implementation of ThingSmartVideoViewIndexPair protocol for registering video views
@objcMembers class CameraDivisionConfig: NSObject, ThingSmartVideoViewIndexPair {
  @objc var videoIndex: ThingSmartVideoIndex = 0
  @objc var videoView: (UIView & ThingSmartVideoViewType)!

  override init() {
    super.init()
  }
}

/// Một camera cụ thể
class CameraInstance: NSObject {
  let deviceId: String
  let orderIndex: Int  // For staggered preview
  var camera: ThingSmartCameraType?

  // 🆕 Multi-lens support
  private var containerViews: [Int: UIView] = [:]  // Map videoIndex -> ContainerView
  private var videoViews: [Int: UIView] = [:]  // Map videoIndex -> VideoView
  private var viewConfigs: [Int: CameraDivisionConfig] = [:]  // Map videoIndex -> Config

  var isConnected = false
  var isConnecting = false
  var isPreviewing = false
  private var hasRegisteredViews = false
  weak var videoView: UIView?
  // 🆕 Track splitting support
  var isSupportedVideoSplitting: Bool {
    return camera?.advancedConfig?.isSupportedVideoSplitting ?? false
  }

  // 🆕 OPTIMIZED: DispatchWorkItem for cancellable retry logic
  private var pendingConnectWorkItem: DispatchWorkItem?
  private var pendingVideoViewWorkItem: DispatchWorkItem?

  // 🆕 Retry Logic
  var retryAttempt = 0
  private let maxRetryAttempts = 5 // Increased to 5 for better resilience

  init(deviceId: String, orderIndex: Int) {
    self.deviceId = deviceId
    self.orderIndex = orderIndex
    super.init()
    initializeCamera()
  }

  private func initializeCamera() {
    // ===== 1. Cleanup nếu camera đang tồn tại =====
    if isConnected || isConnecting {
      disconnect()
    }

    isConnected = false
    isConnecting = false
    isPreviewing = false
    retryAttempt = 0 // Reset retry count on init

    // ===== 2. Kiểm tra connection pool =====

    // ===== 3. ✅ Sử dụng TuyaCameraConnectionService để kết nối =====
    isConnecting = true
    retryAttempt = 0  // 🆕 Reset retry khi khởi tạo mới hoặc manual connect
    TuyaCameraConnectionService.shared.connectCamera(
      deviceId: deviceId,
      delegate: self,
      videoView: videoView
    ) { [weak self] result in
      guard let self = self else { return }

      switch result {
      case .success(let camera):
        self.camera = camera

        // 🆕 CONFIG: Auto Render must be true for SDK to handle rendering
        camera.autoRender = true

        // 🆕 OPTIMIZED: Enable hardware decode
        if camera.responds(to: Selector(("enableHardwareDecode:"))) {
          camera.perform(Selector(("enableHardwareDecode:")), with: true as NSNumber)
          print("🚀 [\(self.deviceId)] Đã bật giải mã phần cứng (Hardware decode enabled)")
        }

        // 🆕 OPTIMIZED: Reduce buffer size
        if camera.responds(to: Selector(("setVideoFrameBufferSize:"))) {
          camera.perform(Selector(("setVideoFrameBufferSize:")), with: 2 as NSNumber)
        }

      case .failure(let error):
        self.isConnecting = false
        print("Lỗi kết nối........")
      }
    }
  }

  func attachVideoView(_ view: UIView, videoIndex: Int = 0) {
    print("🎥 [\(deviceId)] Attaching video view for index \(videoIndex)...")

    // Store container view reference
    containerViews[videoIndex] = view

    // Check if multi-lens is supported
    if isSupportedVideoSplitting {
      setupMultiLensView(view, videoIndex: videoIndex)
    } else {
      setupSingleLensView(view)
    }

    // If already connected, start preview
    if isConnected {
      if isSupportedVideoSplitting {
        registerViewsAndStartPreview()
      } else {
        startPreview()
      }
    }
  }

  private func setupSingleLensView(_ view: UIView) {
    if let cam = camera, let vv = cam.videoView() {
      print("🎬 [\(deviceId)] Single Lens: VideoView available, attaching...")
      view.subviews.forEach { $0.removeFromSuperview() }
      vv.frame = view.bounds
      vv.autoresizingMask = [.flexibleWidth, .flexibleHeight]
      view.addSubview(vv)
      view.bringSubviewToFront(vv)
      view.setNeedsLayout()
      view.layoutIfNeeded()
    }
  }

  private func setupMultiLensView(_ containerView: UIView, videoIndex: Int) {
    // Create ThingSmartVideoView for this lens
    // 🆕 create distinct view instance for each lens
    var videoView: UIView?

    // 1. Try to create from camera's video view type (most reliable)
    // This handles cases where class name is hidden or namespaced
    if let defaultView = camera?.videoView() {
      let viewType = type(of: defaultView)
      print("🕵️ [\(deviceId)] Detected video view type: \(String(describing: viewType))")

      if let uiViewType = viewType as? UIView.Type {
        videoView = uiViewType.init(frame: containerView.bounds)
        print("✅ [\(deviceId)] Created NEW instance of \(viewType) for index \(videoIndex)")
      }
    }

    // 2. Fallback to string lookup if above fails
    if videoView == nil {
      if let viewClass = NSClassFromString("ThingSmartVideoView") as? UIView.Type {
        videoView = viewClass.init(frame: containerView.bounds)
        print("✅ [\(deviceId)] Created ThingSmartVideoView via name")
      }
    }

    // 3. Last resort fallback (will cause single-view issue but prevents crash)
    if videoView == nil {
      print(
        "⚠️ [\(deviceId)] Could not create new view, using singleton (rendering issues expected)")
      videoView = camera?.videoView()
    }

    guard let videoView = videoView else {
      print("❌ [\(deviceId)] Failed to create video view for index \(videoIndex)")
      return
    }

    videoView.frame = containerView.bounds
    videoView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    if let renderView = videoView as? (any ThingSmartVideoViewType) {
      renderView.scaleToFill = true
    }
    videoViews[videoIndex] = videoView

    // Add video view to container
    DispatchQueue.main.async {
      containerView.subviews.forEach { $0.removeFromSuperview() }
      containerView.addSubview(videoView)
      containerView.setNeedsLayout()
      containerView.layoutIfNeeded()
    }

    // Create config for registration
    let config = CameraDivisionConfig()
    config.videoIndex = ThingSmartVideoIndex(videoIndex)
    config.videoView = videoView as! any UIView & ThingSmartVideoViewType
    viewConfigs[videoIndex] = config

    print("✅ [\(deviceId)] Created ThingSmartVideoView for index \(videoIndex)")
  }

  func updateVideoViewFrame(for videoIndex: Int = 0) {
    if isSupportedVideoSplitting {
      if let vv = videoViews[videoIndex], let container = containerViews[videoIndex] {
        vv.frame = container.bounds
      }
    } else {
      guard let cam = camera, let container = containerViews[0], let vv = cam.videoView() else {
        return
      }
      if vv.superview == container && !container.bounds.isEmpty {
        vv.frame = container.bounds
        print("📐 [\(deviceId)] Single Lens VideoView frame updated: \(container.bounds)")
      }
    }
  }

  /// Register all video views with camera and start preview
  /// MUST be called AFTER camera is connected and BEFORE startPreview
  func registerViewsAndStartPreview() {
    guard let camera = camera else { return }
    guard !viewConfigs.isEmpty else { return }

    let configs = Array(viewConfigs.values)
    print("🔗 [\(deviceId)] Registering \(configs.count) video view pairs...")

    var success = false
    if camera.responds(to: Selector(("registerVideoViewIndexPairs:"))) {
      let result = camera.perform(Selector(("registerVideoViewIndexPairs:")), with: configs)
      success = result != nil
    } else {
      // Try new API if available
      success = camera.register?(configs) ?? false
    }
    print("🔗 [\(deviceId)] register result: \(success)")

    hasRegisteredViews = true

    if !isPreviewing {
      startPreview()
    }
  }

  private func startPreview() {
    guard let cam = camera else {
      print("⚠️ [\(deviceId)] startPreview: camera is nil")
      return
    }

    // 🆕 OPTIMIZED: Use dynamic quality based on active camera count
    // Note: TuyaMultiCameraManager.shared is available globally
    let optimalQuality = TuyaMultiCameraManager.shared.getOptimalQuality()
    print(
      "▶️ [\(deviceId)] Starting preview with \(optimalQuality == .high ? "HIGH" : "STANDARD") quality..."
    )
    cam.startPreview(with: optimalQuality)

    // Nếu không phải multi-lens, chúng ta cần gắn view thủ công (retry logic)
    if !isSupportedVideoSplitting {
      guard let view = containerViews[0] else {
        print("⚠️ [\(deviceId)] startPreview: single lens container not found")
        return
      }

      pendingVideoViewWorkItem?.cancel()
      pendingVideoViewWorkItem = DispatchWorkItem { [weak self, weak cam, weak view] in
        guard let self = self, let cam = cam, let view = view else { return }
        self.attachVideoViewToContainer(cam: cam, view: view, retryCount: 0)
      }
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.2, execute: pendingVideoViewWorkItem!)
    }
  }

  // 🆕 OPTIMIZED: Separated video view attachment with max retry limit
  private func attachVideoViewToContainer(cam: ThingSmartCameraType, view: UIView, retryCount: Int)
  {
    let maxRetries = 2

    if let vv = cam.videoView() {
      // Remove old video view if exists
      view.subviews.forEach { $0.removeFromSuperview() }

      vv.frame = view.bounds
      vv.autoresizingMask = [.flexibleWidth, .flexibleHeight]
      vv.backgroundColor = .clear
      view.addSubview(vv)
      view.bringSubviewToFront(vv)

      // Force layout update
      view.setNeedsLayout()
      view.layoutIfNeeded()
      print("✅ [\(deviceId)] VideoView attached (retry: \(retryCount))")
    } else if retryCount < maxRetries {
      // Retry with increasing delay
      let delay = 0.5 * Double(retryCount + 1)
      pendingVideoViewWorkItem?.cancel()
      pendingVideoViewWorkItem = DispatchWorkItem { [weak self, weak cam, weak view] in
        guard let self = self, let cam = cam, let view = view else { return }
        self.attachVideoViewToContainer(cam: cam, view: view, retryCount: retryCount + 1)
      }
      DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: pendingVideoViewWorkItem!)
    } else {
      print("❌ [\(deviceId)] VideoView not available after \(maxRetries) retries")
    }
  }

  func pausePreview() {
    guard let cam = camera, isPreviewing else {
      print("⚠️ [\(deviceId)] pausePreview: not previewing")
      return
    }

    // 🆕 Capture thumbnail trước khi stop preview
    captureThumbnail()

    print("⏸️ [\(deviceId)] Pausing preview...")
    cam.stopPreview()
    isPreviewing = false
  }

  // 🆕 Capture thumbnail từ video stream hiện tại
  private func captureThumbnail() {
    guard let cam = camera, isPreviewing else {
      print("⚠️ [\(deviceId)] captureThumbnail: camera not previewing")
      return
    }

    let documentsPath = NSSearchPathForDirectoriesInDomains(
      .documentDirectory, .userDomainMask, true
    ).first!
    let screenshotPath = "\(documentsPath)/screenshot_\(deviceId).jpg"
    let thumbnailPath = "\(documentsPath)/thumbnail_\(deviceId).jpg"

    // Chụp ảnh và lưu vào file
    if cam.snapShootSaved?(atPath: screenshotPath, thumbnilPath: thumbnailPath) != nil {
      // Đánh dấu đã có thumbnail
      UserDefaults.standard.set(true, forKey: "has_thumbnail_\(deviceId)")
      UserDefaults.standard.synchronize()
      print("📸 [\(deviceId)] Thumbnail captured: \(thumbnailPath)")

      // Broadcast event cho Flutter
      TuyaMultiCameraPlugin.broadcastCameraEvent(
        "thumbnail_saved",
        deviceId: deviceId,
        data: [
          "thumbnailPath": thumbnailPath,
          "screenshotPath": screenshotPath,
          "timestamp": Date().timeIntervalSince1970,
        ]
      )
    } else {
      print("⚠️ [\(deviceId)] Failed to capture thumbnail")

      // Broadcast event lỗi
      TuyaMultiCameraPlugin.broadcastCameraEvent(
        "thumbnail_failed",
        deviceId: deviceId,
        data: ["error": "Failed to capture thumbnail"]
      )
    }
  }

  func resumePreview() {
    guard let cam = camera, isConnected, !isPreviewing else {
      print("⚠️ [\(deviceId)] resumePreview: not connected or already previewing")
      return
    }
    // 🆕 OPTIMIZED: Use dynamic quality based on active camera count
    let optimalQuality = TuyaMultiCameraManager.shared.getOptimalQuality()
    print(
      "▶️ [\(deviceId)] Resuming preview with \(optimalQuality == .high ? "HIGH" : "STANDARD") quality..."
    )
    cam.startPreview(with: optimalQuality)
    isPreviewing = true
  }

  func disconnect() {
    // 🆕 OPTIMIZED: Cancel pending work items
    pendingConnectWorkItem?.cancel()
    pendingVideoViewWorkItem?.cancel()
    pendingConnectWorkItem = nil
    pendingVideoViewWorkItem = nil

    // 🆕 Unregister all multi-lens views first
    if hasRegisteredViews, let camera = camera {
      let configs = Array(viewConfigs.values)
      if !configs.isEmpty {
        if camera.responds(to: Selector(("unregisterVideoViewIndexPairs:"))) {
          camera.perform(Selector(("unregisterVideoViewIndexPairs:")), with: configs)
          print("🗑 [\(deviceId)] Unregistered all multi-lens view pairs")
        }
      }
    }

    camera?.stopPreview()
    camera?.disConnect()
    isConnected = false
    isConnecting = false
    isPreviewing = false
    hasRegisteredViews = false
    containerViews.removeAll()
    videoViews.removeAll()
    viewConfigs.removeAll()
    print("[\(deviceId)] Disconnected")
  }

  /// 🆕 Reconnect P2P for retry functionality
  func reconnect() {
    guard let camera = camera else {
      print("⚠️ [\(deviceId)] reconnect: camera is nil, re-initializing...")
      initializeCamera() // 🔄 Re-init instead of just returning nil
      return
    }

    // 🔧 OPTIMIZATION: Removed !isConnecting guard to allow manual retries from UI
    guard !isConnected else {
      print("⚠️ [\(deviceId)] reconnect: already connected, restarting preview to be safe...")
      startPreview()
      return
    }

    print("🔄 [\(deviceId)] Force reconnecting P2P (attempt \(retryAttempt + 1))...")
    isConnecting = true

    // 🔧 OPTIMIZATION: Thorough cleanup before reconnecting
    camera.stopPreview()
    camera.disConnect()
    isConnected = false
    isPreviewing = false
    hasRegisteredViews = false

    // Cancel any pending work
    pendingConnectWorkItem?.cancel()

    // ⏳ Delay a bit (1s) to let the SDK fully release the old session
    let cleanupDelay = 1.0

    pendingConnectWorkItem = DispatchWorkItem { [weak self, weak camera] in
      guard let self = self, let camera = camera else { return }

      print("🔌 [\(deviceId)] Sending connect request after clean disconnect...")
      if camera.responds(to: Selector(("connectWithMode:"))) {
        camera.perform(Selector(("connectWithMode:")), with: NSNumber(value: 0))
      } else {
        camera.connect()
      }
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + cleanupDelay, execute: pendingConnectWorkItem!)
  }

  /// 🆕 Handle connection error with retry
  private func handleConnectionError(errorCode: Int) {
    // Error codes eligible for retry based on Tuya SDK documentation:
    let retryableErrors = [
      -3,     // Connection timeout
      -12, -13, -14, // Connection/Session closed
      -16,    // Listener interrupted
      -19,    // Connection interrupted
      -33,    // Timeout getting token
      -38,    // DTLS handshake timeout
      -39,    // Peer did not respond
      -52, -53, // TCP relay failed
      -58, -60, -62, -63, -64, // MQTT/Command failed
      -100,   // Peer terminated
      -102,   // Privacy mode
      -103,   // Data thread failed
      -105,   // Auth failed (reconnection recommended)
      -1001, -1011, -1031, // API/Call failed
      -41001  // Device not responding
    ]

    guard retryableErrors.contains(errorCode) else {
      print("❌ [\(deviceId)] Error \(errorCode) not retryable. Stopping.")
      isConnected = false
      isConnecting = false
      return
    }

    if retryAttempt < maxRetryAttempts {
      retryAttempt += 1
      let delay = Double(retryAttempt) * 1.5 // Backoff: 1.5s, 3.0s, 4.5s...
      print("⚠️ [\(deviceId)] Connection failed (code: \(errorCode)). Retrying in \(delay)s... (\(retryAttempt)/\(maxRetryAttempts))")

      isConnecting = true // Keep Connecting state

      pendingConnectWorkItem?.cancel()
      pendingConnectWorkItem = DispatchWorkItem { [weak self] in
        self?.reconnect()
      }
      DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: pendingConnectWorkItem!)

      // Also broadcast a retry event so UI can show "Retrying..."
      TuyaMultiCameraPlugin.broadcastCameraEvent(
        "reconnecting",
        deviceId: deviceId,
        data: ["retryAttempt": retryAttempt, "errorCode": errorCode]
      )

    } else {
      print("❌ [\(deviceId)] Connection failed after \(maxRetryAttempts) retries. code: \(errorCode)")
      isConnected = false
      isConnecting = false

      TuyaMultiCameraPlugin.broadcastCameraEvent(
          "error",
          deviceId: deviceId,
          data: [
            "errorCode": errorCode,
            "message": "Connection failed after retries",
            "isFatal": true
          ]
        )
    }
  }
}
extension CameraInstance: ThingSmartCameraDelegate {
  func cameraDidConnected(_ camera: ThingSmartCameraType!) {
    print("✅ [\(deviceId)] Connected")
    isConnected = true
    isConnecting = false  // 🆕 Reset connecting state
    retryAttempt = 0 // 🆕 Reset retry count on success

    // 🆕 OPTIMIZED: Use dynamic quality based on active camera count
    let optimalQuality = TuyaMultiCameraManager.shared.getOptimalQuality()
    let result = camera.setDefinition(optimalQuality)
    print(
      "📊 [\(deviceId)] Set quality to \(optimalQuality == .high ? "HIGH" : "STANDARD"): \(result == 0 ? "✅" : "❌ \(result)")"
    )

    TuyaMultiCameraPlugin.broadcastCameraEvent("connected", deviceId: deviceId)

    // If video views are already attached, start registration/preview
    if !containerViews.isEmpty {
      if isSupportedVideoSplitting {
        registerViewsAndStartPreview()
      } else {
        startPreview()
      }
    }
  }

  // ✅ Handle disconnect with error code (covers both normal and error cases)
  func cameraDisconnected(_ camera: ThingSmartCameraType!, specificErrorCode errorCode: Int) {
    let errorMsg = errorCode == 0 ? "Disconnected" : "Disconnected with error code: \(errorCode)"
    print("❌ [\(deviceId)] \(errorMsg)")

    // 🆕 Check if we should retry
    if errorCode != 0 {
        handleConnectionError(errorCode: errorCode)
        // If handling error, we might be reconnecting.
        // handleConnectionError manages isConnecting if it retries.
        // We only clear state if NOT retrying or if fatal.
        // However, strictly speaking, we are disconnected right now.
        // But let's let handleConnectionError drive the state.

        // If handleConnectionError decided to retry, it set isConnecting=true.
        // If it didn't, it set isConnecting=false.
        // So we should only set isConnected=false here.
    }

    isConnected = false
    isPreviewing = false

    // Only clear isConnecting if NOT retrying (managed by handleConnectionError logic somewhat, but simpler to just clear unless retrying)
    // Actually, simple approach:
    if errorCode != 0 {
       handleConnectionError(errorCode: errorCode)
       // If retry triggered, handleConnectionError calls reconnect -> sets isConnecting=true.
       // So valid flow.
    } else {
       isConnecting = false
    }

    var eventData: [String: Any] = [:]
    if errorCode != 0 {
      eventData["errorCode"] = errorCode
    }
    TuyaMultiCameraPlugin.broadcastCameraEvent("disconnected", deviceId: deviceId, data: eventData)
  }

  func cameraDidBeginPreview(_ camera: ThingSmartCameraType!) {
    print("▶️ [\(deviceId)] Preview started")
    isPreviewing = true

    // ✅ Optimize playback for multi-camera: reduce latency
    if camera.responds(to: Selector(("enableMute:for:"))) {
      // Enable audio for first camera only to save bandwidth
      let shouldMute = orderIndex > 0
      camera.perform(
        Selector(("enableMute:for:")), with: shouldMute as NSNumber, with: 0 as NSNumber)
      print("🔊 [\(deviceId)] Audio \(shouldMute ? "muted" : "enabled") (order: \(orderIndex))")
    }

    TuyaMultiCameraPlugin.broadcastCameraEvent("previewStarted", deviceId: deviceId)
  }

  func cameraDidStopPreview(_ camera: ThingSmartCameraType!) {
    print("⏹ [\(deviceId)] Preview stopped")
    isPreviewing = false
    TuyaMultiCameraPlugin.broadcastCameraEvent("previewStopped", deviceId: deviceId)
  }

  func camera(
    _ camera: ThingSmartCameraType!,
    didOccurredErrorAtStep errStepCode: ThingCameraErrorCode,
    specificErrorCode errorCode: Int
  ) {
    print("⚠️ [\(deviceId)] Error at step \(errStepCode.rawValue), code: \(errorCode)")

    // 🆕 Check for connect-time errors
    handleConnectionError(errorCode: errorCode) // Will retry if applicable

    TuyaMultiCameraPlugin.broadcastCameraEvent(
      "error",
      deviceId: deviceId,
      data: [
        "stepCode": errStepCode.rawValue,
        "errorCode": errorCode,
        "message": "Camera error at step \(errStepCode.rawValue)",
      ]
    )
  }

  func cameraInitFailed(_ errorCode: ThingCameraErrorCode) {
    print("⚠️ [\(deviceId)] Init failed with code: \(errorCode.rawValue)")
    TuyaMultiCameraPlugin.broadcastCameraEvent(
      "error",
      deviceId: deviceId,
      data: [
        "errorCode": errorCode.rawValue,
        "message": "Camera init failed",
      ]
    )
  }

  func camera(_ camera: ThingSmartCameraType!, didReceiveAudioFrame audioFrame: Data!) {}
}
