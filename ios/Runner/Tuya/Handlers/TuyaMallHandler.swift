//
//  TuyaMallHandler.swift
//  Runner
//
//  Created by Camera App
//  Flutter Method Channel Handler for H5 Mall
//

import Flutter
import Foundation

/// Handler for mall-related Flutter method channel calls
class TuyaMallHandler: NSObject {

  // MARK: - Constants
  static let channelName = "com.magiwan.camera/mall"

  // MARK: - Registration

  /// Register the mall handler with Flutter
  /// - Parameter registrar: Flutter plugin registrar
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: channelName,
      binaryMessenger: registrar.messenger()
    )

    let instance = TuyaMallHandler()
    channel.setMethodCallHandler(instance.handle)

    print("✅ TuyaMallHandler registered on channel: \(channelName)")
  }

  // MARK: - Method Call Handler

  /// Handle Flutter method calls
  /// - Parameters:
  ///   - call: Flutter method call
  ///   - result: Result callback
  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    print("📱 [TuyaMallHandler] Received method call: \(call.method)")

    // Delegate to ThingMallManager for actual implementation
    ThingMallManager.shared.handleMethodCall(call, result: result)
  }
}
