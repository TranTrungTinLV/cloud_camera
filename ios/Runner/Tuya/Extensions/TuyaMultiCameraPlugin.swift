//
//  TuyaMultiCameraPlugin.swift
//  Runner
//
//  Created by Hoang Quoc Huy on 25/10/25.
//

import Flutter
import ThingSmartCameraKit
import UIKit

public class TuyaMultiCameraPlugin: NSObject, FlutterPlugin, FlutterStreamHandler {
  private var eventSink: FlutterEventSink?
  private static var sharedInstance: TuyaMultiCameraPlugin?

  public static func register(with registrar: FlutterPluginRegistrar) {
    // Register Platform View Factory
    let factory = TuyaMultiCameraFactory(messenger: registrar.messenger())
    registrar.register(factory, withId: "tuya_multi_camera_view")

    // Register Method Channel
    let channel = FlutterMethodChannel(
      name: "tuya_multi_camera", binaryMessenger: registrar.messenger())
    let instance = TuyaMultiCameraPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)

    // Register Event Channel
    let eventChannel = FlutterEventChannel(
      name: "tuya_multi_camera_events", binaryMessenger: registrar.messenger())
    eventChannel.setStreamHandler(instance)

    // Store shared instance for event broadcasting
    sharedInstance = instance

    print("✅ Registered tuya_multi_camera_view platform view, method channel and event channel")
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "initializeMultiCamera":
      if let args = call.arguments as? [String: Any],
        let deviceId = args["deviceId"] as? String
      {
        _ = TuyaMultiCameraManager.shared.getOrCreateCamera(for: deviceId)
        // Return camera info with video splitting support
        result([
          "success": true,
          "deviceId": deviceId,
          "supportsVideoSplitting": true,
          "maxViews": 4,
        ])
      } else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing deviceId", details: nil))
      }
    case "registerVideoViews":
      if let args = call.arguments as? [String: Any],
        let deviceId = args["deviceId"] as? String,
        let viewIndexPairs = args["viewIndexPairs"] as? [[String: Any]]  // Although unused, kept for API compatibility
      {
        print(
          "📹 [\(deviceId)] Registering video views request from Flutter (handled via PlatformView)")
        // Logic handled via attachVideoView in PlatformView, but we can trigger optimization or check here
        let instance = TuyaMultiCameraManager.shared.getOrCreateCamera(for: deviceId)
        if instance.isConnected {
          DispatchQueue.main.async {
            instance.registerViewsAndStartPreview()
          }
        }
        result(["success": true])
      } else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing arguments", details: nil))
      }
    case "connectMultiCamera":
      if let args = call.arguments as? [String: Any],
        let deviceId = args["deviceId"] as? String
      {
        let cameraInstance = TuyaMultiCameraManager.shared.getOrCreateCamera(for: deviceId)
        // 🆕 FIX: Actually reconnect if camera is disconnected
        // Reset retryAttempt when manually triggered from UI
        cameraInstance.retryAttempt = 0

        if !cameraInstance.isConnected {
          print("🔄 [\(deviceId)] Manual reconnection triggered from UI...")
          cameraInstance.reconnect()
        }
        result(["success": true])
      } else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing deviceId", details: nil))
      }
    case "startMultiPreview":
      if let args = call.arguments as? [String: Any],
        let deviceId = args["deviceId"] as? String
      {
        let instance = TuyaMultiCameraManager.shared.getOrCreateCamera(for: deviceId)
        if instance.isConnected {
          DispatchQueue.main.async {
            instance.resumePreview()
            result(["success": true])
          }
        } else {
          result(FlutterError(code: "NOT_CONNECTED", message: "Camera not connected", details: nil))
        }
      } else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing deviceId", details: nil))
      }
    case "stopMultiPreview":
      if let args = call.arguments as? [String: Any],
        let deviceId = args["deviceId"] as? String
      {
        // 🆕 OPTIMIZED: Use public API to avoid accessing private 'cameras'
        if let instance = TuyaMultiCameraManager.shared.getCamera(for: deviceId) {
          DispatchQueue.main.async {
            instance.pausePreview()
            result(["success": true])
          }
        } else {
          result(["success": false, "message": "Camera not found"])
        }
      } else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing deviceId", details: nil))
      }
    case "swapVideoViews":
      if let args = call.arguments as? [String: Any],
        let deviceId = args["deviceId"] as? String,
        let videoIndex1 = args["videoIndex1"] as? Int,
        let videoIndex2 = args["videoIndex2"] as? Int
      {
        print("🔄 [\(deviceId)] Swapping views: \(videoIndex1) <-> \(videoIndex2)")
        let instance = TuyaMultiCameraManager.shared.getOrCreateCamera(for: deviceId)
        var success = false
        if let cam = instance.camera, let swapMethod = cam.swapVideoIndex {
          success = swapMethod(ThingSmartVideoIndex(videoIndex1), ThingSmartVideoIndex(videoIndex2))
        }
        result(["success": success])
      } else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing arguments", details: nil))
      }
    case "unregisterVideoViews":
      print("🗑️ Unregistering video views")
      result(["success": true])
    case "disconnectMultiCamera":
      if let args = call.arguments as? [String: Any],
        let deviceId = args["deviceId"] as? String
      {
        TuyaMultiCameraManager.shared.removeCamera(for: deviceId)
        result(["success": true])
      } else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing deviceId", details: nil))
      }
    case "createCamera":
      if let args = call.arguments as? [String: Any],
        let deviceId = args["deviceId"] as? String
      {
        _ = TuyaMultiCameraManager.shared.getOrCreateCamera(for: deviceId)
        result(["success": true])
      } else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing deviceId", details: nil))
      }
    case "removeCamera":
      if let args = call.arguments as? [String: Any],
        let deviceId = args["deviceId"] as? String
      {
        TuyaMultiCameraManager.shared.removeCamera(for: deviceId)
        result(["success": true])
      } else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing deviceId", details: nil))
      }
    case "disconnectAll":
      TuyaMultiCameraManager.shared.disconnectAll()
      result(["success": true])

    // MARK: - Multi-Lens Detection APIs (same as Android)
    case "checkVideoSplittingSupport":
      if let args = call.arguments as? [String: Any],
        let deviceId = args["deviceId"] as? String
      {
        let isSupported = Self.checkVideoSplittingSupport(deviceId: deviceId)
        print("📊 [iOS] checkVideoSplittingSupport(\(deviceId)): \(isSupported)")
        result([
          "supported": isSupported,
          "deviceId": deviceId,
        ])
      } else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing deviceId", details: nil))
      }

    case "getCameraVideoSegmentationModel":
      if let args = call.arguments as? [String: Any],
        let deviceId = args["deviceId"] as? String
      {
        let segmentationData = Self.getCameraVideoSegmentationModel(deviceId: deviceId)
//        print("📊 [iOS] getCameraVideoSegmentationModel(\(deviceId)): \(segmentationData)")
        result(segmentationData)
      } else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing deviceId", details: nil))
      }

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - FlutterStreamHandler
  @objc public func onListen(
    withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink
  )
    -> FlutterError?
  {
    self.eventSink = events
    print("📡 Event channel listener started")
    return nil
  }

  @objc public func onCancel(withArguments arguments: Any?) -> FlutterError? {
    self.eventSink = nil
    print("📡 Event channel listener cancelled")
    return nil
  }

  // MARK: - Event Sending
  private func sendEvent(_ event: String, data: [String: Any]) {
    guard let sink = eventSink else { return }
    var eventData = data
    eventData["event"] = event
    sink(eventData)
  }
}

// MARK: - Camera Event Broadcasting
extension TuyaMultiCameraPlugin {
  static func broadcastCameraEvent(_ event: String, deviceId: String, data: [String: Any] = [:]) {
    guard let instance = sharedInstance else {
      print("⚠️ TuyaMultiCameraPlugin shared instance not available")
      return
    }

    var eventData = data
    eventData["deviceId"] = deviceId
    eventData["event"] = event

    instance.sendEvent(event, data: eventData)
  }

  // MARK: - Multi-Lens Detection Helpers

  /// Check if camera supports video splitting (multi-lens)
  /// Uses ThingSmartCameraKit's advancedConfig.isSupportedVideoSplitting API
  static func checkVideoSplittingSupport(deviceId: String) -> Bool {
    guard let device = ThingSmartDevice(deviceId: deviceId) else {
      print("⚠️ [iOS] checkVideoSplittingSupport: Device not found")
      return false
    }

    // 🔧 ALIGN WITH ANDROID: Rely strictly on SDK's advancedConfig for video splitting support
    let p2pType = (device.deviceModel.skills?["p2pType"] as? NSNumber)?.intValue ?? 0
    if let camera = ThingSmartCameraFactory.camera(
      withP2PType: p2pType, deviceId: deviceId, delegate: nil)
    {
      if let advancedConfig = camera.advancedConfig {
        let supported = advancedConfig.isSupportedVideoSplitting
        print("📊 [iOS] advancedConfig.isSupportedVideoSplitting: \(supported)")
        return supported
      }
    }

    print("📊 [iOS] checkVideoSplittingSupport: false (No advancedConfig found)")
    return false
  }

  /// Get camera video segmentation model (split info for each lens)
  /// Uses camera.advancedConfig.cameraSplitVideoInfoJson (official Tuya API)
  static func getCameraVideoSegmentationModel(deviceId: String) -> [String: Any] {
    guard let device = ThingSmartDevice(deviceId: deviceId) else {
      return [
        "supported": false,
        "deviceId": deviceId,
        "splitInfo": NSNull(),
        "totalSplitNum": 0,
      ]
    }

    // Try to get split info from camera's advancedConfig (official Tuya API)
    let p2pType = (device.deviceModel.skills?["p2pType"] as? NSNumber)?.intValue ?? 0
    if let camera = ThingSmartCameraFactory.camera(
      withP2PType: p2pType, deviceId: deviceId, delegate: nil)
    {
      if let advancedConfig = camera.advancedConfig,
        advancedConfig.isSupportedVideoSplitting
      {
        let jsonString = advancedConfig.cameraSplitVideoInfoJson ?? ""
        if !jsonString.isEmpty,
          let jsonData = jsonString.data(using: .utf8),
          let splitData = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any]
        {

          print("📊 [iOS] cameraSplitVideoInfoJson: \(jsonString)")

          // Parse split info from JSON
          var result: [String: Any] = [
            "supported": true,
            "deviceId": deviceId,
          ]

          if let totalSplitNum = splitData["total_split_num"] as? Int {
            result["totalSplitNum"] = totalSplitNum
          }
          if let splitInfo = splitData["split_info"] as? [[String: Any]] {
            result["splitInfo"] = splitInfo
          }
          if let alignInfo = splitData["align_info"] as? [String: Any] {
            result["alignInfo"] = alignInfo
          }
          //
          return result
        }
      }
    }

    // 🔧 ALIGN WITH ANDROID: Remove blind fallbacks.
    // If we reach here, it means we don't have explicit split info from the SDK.
    // In Android, this returns null/nil for splitInfo.
//    print("📊 [iOS] getCameraVideoSegmentationModel: No explicit split info found from SDK. Returning unsupported.")
    return [
      "supported": false,
      "deviceId": deviceId,
      "splitInfo": NSNull(),
      "totalSplitNum": 0,
    ]
  }
}
