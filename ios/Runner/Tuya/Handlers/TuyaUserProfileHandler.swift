import Flutter
import Foundation
import ThingSmartDeviceKit

/// Handler xử lý Flutter method calls cho user profile operations
/// Sử dụng TuyaUserService để xử lý business logic
@objc class TuyaUserProfileHandler: NSObject, FlutterPlugin {
  static let channelName = "tuya_user_profile"

  private let userService = TuyaUserService.shared

  // MARK: - Flutter Plugin Registration

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: channelName,
      binaryMessenger: registrar.messenger()
    )
    let instance = TuyaUserProfileHandler()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  // MARK: - Method Call Handler

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "updateNickname":
      handleUpdateNickname(call, result: result)
    case "getUserInfo":
      handleGetUserInfo(call, result: result)
    default:
      result(TuyaErrorHandler.methodNotImplementedError(call.method))
    }
  }

  /// Xử lý cập nhật nickname người dùng
  /// - Parameters:
  ///   - call: FlutterMethodCall chứa nickname
  ///   - result: Callback để trả kết quả về Flutter
  private func handleUpdateNickname(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let arguments = call.arguments as? [String: Any],
      let nickname = arguments["nickname"] as? String
    else {
      result(TuyaErrorHandler.invalidArgumentsError("Nickname is required"))
      return
    }

    userService.updateNickname(nickname) { serviceResult in
      switch serviceResult {
      case .success:
        result(nil)  // Success
      case .failure(let error):
        result(TuyaErrorHandler.createFlutterError(from: error))
      }
    }
  }

  /// Xử lý lấy thông tin người dùng
  /// - Parameters:
  ///   - call: FlutterMethodCall
  ///   - result: Callback để trả kết quả về Flutter
  private func handleGetUserInfo(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    userService.getUserInfo { serviceResult in
      switch serviceResult {
      case .success(let userInfo):
        result(userInfo)  // Trả về thông tin người dùng
      case .failure(let error):
        result(TuyaErrorHandler.createFlutterError(from: error))
      }
    }
  }
}
