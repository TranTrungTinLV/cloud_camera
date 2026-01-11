import Flutter
import ThingSmartCameraKit
import UIKit

/// Custom UIView để observe layout changes
class ContainerView: UIView {
  var onLayoutSubviews: (() -> Void)?

  override func layoutSubviews() {
    super.layoutSubviews()
    onLayoutSubviews?()
  }
}

/// PlatformView đại diện cho 1 camera riêng biệt
class TuyaMultiCameraView: NSObject, FlutterPlatformView {
  private var containerView: ContainerView
  private let deviceId: String
  private var videoIndex: Int = 0 // 🆕 Thêm videoIndex cho multi-lens
  private var cameraInstance: CameraInstance?

  init(frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) {
    containerView = ContainerView(frame: frame)
    containerView.backgroundColor = .clear  // ✅ Clear background to see video
    containerView.clipsToBounds = true

    if let dict = args as? [String: Any] {
      self.deviceId = dict["deviceId"] as? String ?? (dict["devId"] as? String ?? "")

      // 🆕 Parse multi-lens parameters (match Android TuyaMultiCameraView)
      // Support both 'videoIndex' (old iOS) and 'lensIndex' (Android standard)
      let lensIndex = (dict["lensIndex"] as? Int) ?? (dict["channel"] as? Int) ?? 1
      let lensType = dict["lensType"] as? Int ?? -1
      let isMultiLens = dict["isMultiLens"] as? Bool ?? false

      // videoIndex for iOS is same as lensIndex
      self.videoIndex = lensIndex

      print("🎬 [TuyaMultiCameraView] Parsed multi-lens params:")
      print("   ├── deviceId: \(deviceId)")
      print("   ├── lensIndex (videoIndex): \(lensIndex)")
      print("   ├── lensType: \(lensType)")
      print("   └── isMultiLens: \(isMultiLens)")
    } else {
      self.deviceId = ""
      self.videoIndex = 1 // Default to lens 1
    }

    super.init()

    // ✅ Observe layout changes
    containerView.onLayoutSubviews = { [weak self] in
      guard let self = self else { return }
      self.cameraInstance?.updateVideoViewFrame(for: self.videoIndex)
    }

    print("🎬 [TuyaMultiCameraView] Init with deviceId: \(deviceId), videoIndex: \(videoIndex), frame: \(frame)")
    setupCamera()
  }

  func view() -> UIView {
    return containerView
  }

  private func setupCamera() {
    guard !deviceId.isEmpty else {
      print("⚠️ DeviceId is empty")
      return
    }

    print("🎥 Setting up camera for deviceId: \(deviceId), index: \(videoIndex)")
    cameraInstance = TuyaMultiCameraManager.shared.getOrCreateCamera(for: deviceId)
    // 🆕 Gắn video view kèm theo videoIndex
    cameraInstance?.attachVideoView(containerView, videoIndex: videoIndex)
  }

  deinit {
    print("🧩 [\(deviceId)] CameraView deinit")
//    TuyaMultiCameraManager.shared.stopPreview(for: deviceId)
  }
}
