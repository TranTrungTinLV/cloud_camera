//
//  TuyaMultiCameraManager.swift
//  Runner
//
//  Created by Hoang Quoc Huy on 25/10/25.
//

import Foundation
import ThingSmartCameraKit

/// Singleton quản lý tất cả camera instance
class TuyaMultiCameraManager {
  static let shared = TuyaMultiCameraManager()

  fileprivate var cameras: [String: CameraInstance] = [:]
  private var cameraOrder: [String] = []  // Track order for staggered preview
  let syncQueue = DispatchQueue(
    label: "com.tuya.multiCameraManager.queue", attributes: .concurrent)

  // 🆕 OPTIMIZED: Connection pool limit
  let maxConcurrentConnections = 4

  private init() {}

  // 🆕 OPTIMIZED: Check if can add more connections
  func canConnect() -> Bool {
    var connectedCount = 0
    syncQueue.sync {
      connectedCount = cameras.values.filter { $0.isConnected || $0.isConnecting }.count
    }
    return connectedCount < maxConcurrentConnections
  }

  // 🆕 OPTIMIZED: Get active preview count for quality optimization
  func getActivePreviewCount() -> Int {
    var count = 0
    syncQueue.sync {
      count = cameras.values.filter { $0.isPreviewing }.count
    }
    return count
  }

  // 🆕 OPTIMIZED: Get optimal quality based on active cameras
  func getOptimalQuality() -> ThingSmartCameraDefinition {
    let activeCount = getActivePreviewCount()
    switch activeCount {
    case 0...1:
      return .standard
    case 2:
      return .standard
    default:
      return .standard
    }
  }

  func getOrCreateCamera(for deviceId: String) -> CameraInstance {
    var instance: CameraInstance?
    syncQueue.sync {
      instance = cameras[deviceId]
    }
    if let existing = instance {
      return existing
    } else {
      // Calculate order index for staggered preview
      let orderIndex = cameraOrder.count
      let new = CameraInstance(deviceId: deviceId, orderIndex: orderIndex)
      syncQueue.async(flags: .barrier) {
        self.cameras[deviceId] = new
        self.cameraOrder.append(deviceId)
      }
      return new
    }
  }

  func getCamera(for deviceId: String) -> CameraInstance? {
    var instance: CameraInstance?
    syncQueue.sync {
      instance = cameras[deviceId]
    }
    return instance
  }

  func removeCamera(for deviceId: String) {
    syncQueue.async(flags: .barrier) {
      if let instance = self.cameras[deviceId] {
        instance.disconnect()
        self.cameras.removeValue(forKey: deviceId)
        print("Removed camera \(deviceId)")
      }
    }
  }

  func disconnectAll() {
    syncQueue.async(flags: .barrier) {
      for (_, instance) in self.cameras {
        instance.disconnect()
      }
      self.cameras.removeAll()
      self.cameraOrder.removeAll()
      print("Disconnected all cameras")
    }
  }
}
