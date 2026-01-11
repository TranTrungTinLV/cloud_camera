import Flutter
import Foundation

@objc class TuyaDeviceInfoHandler: NSObject, FlutterPlugin {

  // MARK: - Helper Methods

  /// Lấy đường dẫn Documents directory hiện tại
  private func getDocumentsDirectory() -> String {
    return NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first!
  }

  /// Tạo đường dẫn đầy đủ cho thumbnail từ device ID
  private func getThumbnailPath(for deviceId: String) -> String {
    let documentsPath = getDocumentsDirectory()
    return "\(documentsPath)/thumbnail_\(deviceId).jpg"
  }

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "tuya_device_camera",
      binaryMessenger: registrar.messenger()
    )
    let instance = TuyaDeviceInfoHandler()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getDeviceById":
      handleGetDeviceById(call, result: result)
    case "setDpValue":
      handleSetDpValue(call, result: result)
    case "getThumbnailPath":
      handleGetThumbnailPath(call, result: result)
    case "updateNameDevice":
      handleUpdateName(call, result: result)
    case "deleteDevice":
      removeDeviceFromHome(call, result: result)
    case "getWifiSignalStrength":
      handleGetWifiSignalStrength(call, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - Method Handlers

  private func handleGetDeviceById(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let devId = args["devId"] as? String
    else {
      result(
        FlutterError(
          code: "INVALID_ARGUMENTS",
          message: "devId is required",
          details: nil
        )
      )
      return
    }

    TuyaDeviceInfoService.shared.getDeviceById(devId: devId) { resultType in
      switch resultType {
      case .success(let deviceInfo):
        result(deviceInfo)
      case .failure(let error):
        let flutterError = error.toFlutterError()
        result(
          FlutterError(
            code: flutterError.code,
            message: flutterError.message,
            details: flutterError.details
          )
        )
      }
    }
  }

  private func handleSetDpValue(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let deviceId = args["deviceId"] as? String,
      let dpCode = args["dpCode"] as? Int,
      let value = args["value"]
    else {
      result(
        FlutterError(
          code: "INVALID_ARGUMENTS",
          message: "deviceId, dpCode, value required",
          details: nil
        )
      )
      return
    }
    TuyaDeviceInfoService.shared.setDpValue(
      deviceId: deviceId,
      dpCode: dpCode,
      value: value as! Bool
    ) { success in
      result(success)
    }
  }
  private func handleUpdateName(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let deviceId = args["deviceId"] as? String,
      let newName = args["newName"] as? String
    else {
      result(
        FlutterError(
          code: "INVALID_ARGUMENTS",
          message: "deviceId, name required",
          details: nil
        )
      )
      return
    }
    TuyaDeviceInfoService.shared.updateDeviceName(
      deviceId: deviceId,
      newName: newName
    ) { success in
      result(success)
    }
  }

  // MARK: - WiFi Signal Strength Handler
  private func handleGetWifiSignalStrength(_ call: FlutterMethodCall,result: @escaping FlutterResult) {
      guard let args = call.arguments as? [String: Any],
        let deviceId = args["deviceId"] as? String
      else {
        result(
          FlutterError(
            code: "INVALID_ARGUMENTS",
            message: "deviceId, name required",
            details: nil
          )
        )
        return
      }
    // print("🔍 [TuyaHomeHandler] Getting WiFi signal strength for device: \(deviceId)")

    TuyaDeviceInfoService.shared.getWifiSignalStrength(deviceId: deviceId) { serviceResult in
      switch serviceResult {
      case .success(let signalStrength):
//            print("kết qủa ::: \(signalStrength)")
        result(["success": true, "signalStrength": signalStrength])
      case .failure(let error):
        result(["success": false, "error": error.localizedDescription])
      }
    }
  }

  //MARK: xoá thiết bị
  private func removeDeviceFromHome(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let deviceId = args["devId"] as? String
    else {
      result(
        FlutterError(
          code: "INVALID_ARGUMENTS",
          message: "deviceId, dpCode, value required",
          details: nil
        )
      )
      return
    }

    TuyaDeviceInfoService.shared.removeDeviceFromHome(deviceId: deviceId) { success in
      result(success)
    }
  }
  // ✅ FIXED: Handler lấy thumbnail path
  private func handleGetThumbnailPath(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let deviceId = args["deviceId"] as? String
    else {
      result(
        FlutterError(
          code: "INVALID_ARGUMENTS",
          message: "Device ID is required",
          details: nil
        )
      )
      return
    }

    // ✅ Kiểm tra xem có đánh dấu là đã có thumbnail không
    let hasThumbnailKey = "has_thumbnail_\(deviceId)"
    let hasThumbnail = UserDefaults.standard.bool(forKey: hasThumbnailKey)

    if !hasThumbnail {

      result(nil)
      return
    }

    // ✅ Tạo đường dẫn mới với container hiện tại
    let thumbnailPath = getThumbnailPath(for: deviceId)
    // ✅ Kiểm tra file có tồn tại không
    if FileManager.default.fileExists(atPath: thumbnailPath) {
      result(thumbnailPath)
    } else {
      // Xóa flag nếu file không tồn tại
      UserDefaults.standard.removeObject(forKey: hasThumbnailKey)
      result(nil)
    }
  }
}
