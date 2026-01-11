//
//  PushManagementHandler.swift
//  Runner
//
//  Created by Hoang Quoc Huy on 1/10/25.
//

import Flutter
import Foundation
import ThingSmartBaseKit

@objc class TuyaPushMessageHandler: NSObject, FlutterPlugin {
  static let channelName = "tuya_push_message"

  private let pushService: TuyaPushMessageService

  // MARK: - Registration
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: channelName,
      binaryMessenger: registrar.messenger()
    )
    let instance = TuyaPushMessageHandler()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  override init() {
    self.pushService = TuyaPushMessageService()
    super.init()
  }

  // MARK: - Handling method calls from Flutter
  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getPushStatus":
      pushService.getPushStatus { status, error in
        if let error = error {
          result(FlutterError(code: "GET_PUSH_STATUS_FAILED", message: error.localizedDescription, details: nil))
        } else {
          result(status)
        }
      }

    case "setPushStatus":
      guard let args = call.arguments as? [String: Any],
            let enable = args["enable"] as? Bool else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing enable parameter", details: nil))
        return
      }
      pushService.setPushStatus(enable: enable) { error in
        if let error = error {
          result(FlutterError(code: "SET_PUSH_STATUS_FAILED", message: error.localizedDescription, details: nil))
        } else {
          result(nil)
        }
      }

    case "getDevicePushStatus":
      pushService.getDevicePushStatus { status, error in
        if let error = error {
          result(FlutterError(code: "GET_DEVICE_PUSH_FAILED", message: error.localizedDescription, details: nil))
        } else {
          result(status)
        }
      }

    case "setDevicePushStatus":
      guard let args = call.arguments as? [String: Any],
            let enable = args["enable"] as? Bool else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing enable parameter", details: nil))
        return
      }
      pushService.setDevicePushStatus(enable: enable) { error in
        if let error = error {
          result(FlutterError(code: "SET_DEVICE_PUSH_FAILED", message: error.localizedDescription, details: nil))
        } else {
          result(nil)
        }
      }

    case "getFamilyPushStatus":
      pushService.getFamilyPushStatus { status, error in
        if let error = error {
          result(FlutterError(code: "GET_FAMILY_PUSH_FAILED", message: error.localizedDescription, details: nil))
        } else {
          result(status)
        }
      }

    case "setFamilyPushStatus":
      guard let args = call.arguments as? [String: Any],
            let enable = args["enable"] as? Bool else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing enable parameter", details: nil))
        return
      }
      pushService.setFamilyPushStatus(enable: enable) { error in
        if let error = error {
          result(FlutterError(code: "SET_FAMILY_PUSH_FAILED", message: error.localizedDescription, details: nil))
        } else {
          result(nil)
        }
      }

    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
