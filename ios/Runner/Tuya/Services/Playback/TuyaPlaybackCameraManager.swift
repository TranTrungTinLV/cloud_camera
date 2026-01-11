//
//  TuyaPlaybackCameraManager.swift
//  Runner
//
//  Created by Hoang Quoc Huy on 30/6/25.
//

import Foundation
import ThingSmartCameraKit

/// Quản lý camera instances và connections cho playbacksetPlayBackSpeedWithSpeed
class TuyaPlaybackCameraManager: NSObject {

  // MARK: - Properties
  private var cameraInstances: [String: ThingSmartCameraType] = [:]
  private var cameraTimestamps: [String: Date] = [:]  // Track last activity time
  private var cleanupTimer: Timer?
  private weak var delegate: ThingSmartCameraDelegate?

  // Constants
  private let CONNECTION_TIMEOUT: TimeInterval = 300  // 5 phút timeout

  // MARK: - Initialization
  override init() {
    super.init()
    startCleanupTimer()
  }

  deinit {
    stopCleanupTimer()
    cleanupAllCameras()
  }

  // MARK: - Public Methods

  /// Set delegate cho camera manager
  func setDelegate(_ delegate: ThingSmartCameraDelegate) {
    self.delegate = delegate
  }

  /// Lấy camera instance cho device ID
  func getCameraInstance(deviceId: String) -> ThingSmartCameraType? {
    // Kiểm tra cache trước
    if let cachedCamera = cameraInstances[deviceId] {
      return cachedCamera
    }

    // Tạo mới camera instance
    guard let device = ThingSmartDevice(deviceId: deviceId) else {
      print("❌ [CameraManager] Device not found: \(deviceId)")
      return nil
    }

    let p2pType = (device.deviceModel.skills?["p2pType"] as? NSNumber)?.intValue ?? 0

    let camera = ThingSmartCameraFactory.camera(
      withP2PType: p2pType,
      deviceId: deviceId,
      delegate: delegate
    )

    if let camera = camera {
      // Force set delegate
      camera.delegate = delegate

      // Cache camera instance
      cameraInstances[deviceId] = camera

      // Update timestamp
      cameraTimestamps[deviceId] = Date()

      // Connect camera
      connectCamera(camera)
    } else {
      print("❌ [CameraManager] Failed to create camera instance")
    }

    return camera
  }

  /// Kiểm tra connection status của camera
  func checkCameraConnection(_ camera: ThingSmartCameraType) -> Bool {
    // Method 1: Check if camera responds to basic methods
    do {
      let _ = camera.devId
      print("📊 [CameraManager] Camera ID accessible: true")
    } catch {
      print("📊 [CameraManager] Camera ID not accessible: \(error)")
      return false
    }

    // Method 2: Check delegate
    if camera.delegate == nil {
      print("📊 [CameraManager] Camera delegate is nil!")
      return false
    }

    // Method 3: Assume connected if delegate is set and no errors
    print("📊 [CameraManager] Camera appears to be in working state")
    return true
  }

  /// Update timestamp cho camera activity
  func updateCameraActivity(deviceId: String) {
    cameraTimestamps[deviceId] = Date()
  }

  /// Disconnect và cleanup camera
  func disconnectCamera(deviceId: String) {
    guard let camera = cameraInstances[deviceId] else { return }

    camera.disConnect()
    cameraInstances.removeValue(forKey: deviceId)
    cameraTimestamps.removeValue(forKey: deviceId)
    print("🔌 [CameraManager] Disconnected camera for device: \(deviceId)")
  }

  /// Cleanup tất cả camera instances
  func cleanupAllCameras() {
    stopCleanupTimer()
    for (deviceId, camera) in cameraInstances {
      camera.disConnect()
      print("🔌 [CameraManager] Disconnected camera for device: \(deviceId)")
    }
    cameraInstances.removeAll()
    cameraTimestamps.removeAll()
  }

  // MARK: - Private Methods

  private func connectCamera(_ camera: ThingSmartCameraType) {
      // 5. Configure and connect
      camera.autoRender = true
      // ✅ Enable hardware decode
      if camera.responds(to: Selector(("enableHardwareDecode:"))) {
        camera.perform(Selector(("enableHardwareDecode:")), with: NSNumber(value: true))
        
      }

      // ✅ Connect - support old/new SDK
      if camera.responds(to: Selector(("connectWithMode:"))) {
        // 0 = auto mode
        camera.perform(Selector(("connectWithMode:")), with: NSNumber(value: 0))
      } else {
        camera.connect()
      }

    print("🔌 [CameraManager] Connecting camera...")
  }

  // MARK: - Timer Management

  private func startCleanupTimer() {
    cleanupTimer = Timer.scheduledTimer(withTimeInterval: 60.0, repeats: true) { [weak self] _ in
      self?.performPeriodicCleanup()
    }
  }

  private func stopCleanupTimer() {
    cleanupTimer?.invalidate()
    cleanupTimer = nil
  }

  private func performPeriodicCleanup() {
    let now = Date()
    var devicesToDisconnect: [String] = []

    for (deviceId, timestamp) in cameraTimestamps {
      if now.timeIntervalSince(timestamp) > CONNECTION_TIMEOUT {
        devicesToDisconnect.append(deviceId)
      }
    }

    for deviceId in devicesToDisconnect {
      print("⏰ [CameraManager] Auto-disconnecting inactive camera: \(deviceId)")
      disconnectCamera(deviceId: deviceId)
    }

    if !devicesToDisconnect.isEmpty {
      print("🧹 [CameraManager] Cleaned up \(devicesToDisconnect.count) inactive connections")
    }
  }
}
