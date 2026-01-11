import Foundation
import ThingSmartBaseKit

/// Handler xử lý Flutter method calls cho notifications
/// Tách biệt logic xử lý Flutter channel và business logic
class TuyaNotificationsHandler {
  static let channelName = "notifications_channel"

  private let notificationsService = TuyaNotificationsService.shared

  // MARK: - Flutter Plugin Registration

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: registrar.messenger())
    let handler = TuyaNotificationsHandler()

    channel.setMethodCallHandler { (call, result) in
      handler.handleMethodCall(call, result: result)
    }
  }

  // MARK: - Method Call Handler

  private func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getPushStatus":
      handleGetPushStatus(result: result)
    case "setPushStatus":
      handleSetPushStatus(call: call, result: result)
    case "getDevicePushStatus":
      handleGetDevicePushStatus(result: result)
    case "setDevicePushStatus":
      handleSetDevicePushStatus(call: call, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - Individual Method Handlers

  private func handleGetPushStatus(result: @escaping FlutterResult) {
    notificationsService.getPushStatus { serviceResult in
      switch serviceResult {
      case .success(let isEnabled):
        result(isEnabled)
      case .failure(let error):
        let errorData = TuyaErrorHandler.createFlutterError(
          code: "GET_PUSH_STATUS_ERROR", error: error)
        result(
          FlutterError(
            code: errorData["code"] as! String,
            message: errorData["message"] as? String,
            details: errorData["details"]
          )
        )
      }
    }
  }

  private func handleSetPushStatus(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let enable = args["enable"] as? Bool
    else {
      result(TuyaErrorHandler.invalidArgumentsError("Thiếu tham số: enable"))
      return
    }

    notificationsService.setPushStatus(enable: enable) { serviceResult in
      switch serviceResult {
      case .success:
        result(nil)
      case .failure(let error):
        let errorData = TuyaErrorHandler.createFlutterError(
          code: "SET_PUSH_STATUS_ERROR", error: error)
        result(
          FlutterError(
            code: errorData["code"] as! String,
            message: errorData["message"] as? String,
            details: errorData["details"]
          )
        )
      }
    }
  }

  private func handleGetDevicePushStatus(result: @escaping FlutterResult) {
    notificationsService.getDevicePushStatus { serviceResult in
      switch serviceResult {
      case .success(let isEnabled):
        result(isEnabled)
      case .failure(let error):
        let errorData = TuyaErrorHandler.createFlutterError(
          code: "GET_DEVICE_PUSH_STATUS_ERROR", error: error)
        result(
          FlutterError(
            code: errorData["code"] as! String,
            message: errorData["message"] as? String,
            details: errorData["details"]
          )
        )
      }
    }
  }

  private func handleSetDevicePushStatus(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let enable = args["enable"] as? Bool
    else {
      result(TuyaErrorHandler.invalidArgumentsError("Thiếu tham số: enable"))
      return
    }

    notificationsService.setDevicePushStatus(enable: enable) { serviceResult in
      switch serviceResult {
      case .success:
        result(nil)
      case .failure(let error):
        let errorData = TuyaErrorHandler.createFlutterError(
          code: "SET_DEVICE_PUSH_STATUS_ERROR", error: error)
        result(
          FlutterError(
            code: errorData["code"] as! String,
            message: errorData["message"] as? String,
            details: errorData["details"]
          )
        )
      }
    }
  }

}
