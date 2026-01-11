import Flutter
import Foundation

@objc class TuyaVideoControlHandler: NSObject, FlutterPlugin {
  private var videoControlService: TuyaVideoControlService
  private var methodChannel: FlutterMethodChannel?

  init(videoControlService: TuyaVideoControlService = TuyaVideoControlService()) {
    self.videoControlService = videoControlService
    super.init()
  }

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "tuya_audio_talk_control",
      binaryMessenger: registrar.messenger()
    )

    let instance = TuyaVideoControlHandler()
    instance.methodChannel = channel
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    // Validate arguments
    guard let arguments = call.arguments as? [String: Any] else {
      result(
        FlutterError(
          code: "INVALID_ARGUMENTS",
          message: "Đối số không hợp lệ - phải là Dictionary",
          details: "Expected [String: Any] but got \(type(of: call.arguments))"
        ))
      return
    }

    // Route to appropriate handler
    switch call.method {
    case "toggleMute":
      handleToggleMute(arguments: arguments, result: result)

    case "setVideoQuality":
      handleSetVideoQuality(arguments: arguments, result: result)

    case "takeScreenshot":
      handleTakeScreenshot(arguments: arguments, result: result)

    case "startRecording":
      handleStartRecording(arguments: arguments, result: result)

    case "stopRecording":
      handleStopRecording(arguments: arguments, result: result)

    case "startAudioTalk":
      handleStartAudioTalk(arguments: arguments, result: result)

    case "stopAudioTalk":
      handleStopAudioTalk(arguments: arguments, result: result)

    case "setPrivateMode":
      setPrivateModeHanlder(arguments: arguments, result: result)

    case "getDpJsonValue":
      handleGetDpJsonValue(arguments: arguments, result: result)

    case "setDpJsonValue":
      handleSetDpJsonValue(arguments: arguments, result: result)

    case "getVideoBitRate":
      handleGetVideoBitRate(arguments: arguments, result: result)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - Handler Methods

  /// Xử lý lấy video bitrate
  private func handleGetVideoBitRate(arguments: [String: Any], result: @escaping FlutterResult) {
    guard let deviceId = arguments["devId"] as? String else {
      result(
        FlutterError(
          code: "MISSING_PARAMETER",
          message: "Thiếu tham số 'devId'",
          details: "devId must be a String"
        ))
      return
    }

    videoControlService.getVideoBitRateKBPS(deviceId: deviceId) { bitrate, error in
      DispatchQueue.main.async {
        if let error = error {
          result(
            FlutterError(
              code: "GET_BITRATE_FAILED",
              message: error,
              details: nil
            ))
        } else if let bitrate = bitrate {
          result(["bitRate": bitrate])
        } else {
          result(
            FlutterError(
              code: "GET_BITRATE_FAILED",
              message: "Không thể lấy bitrate",
              details: nil
            ))
        }
      }
    }
  }

  /// Xử lý toggle mute/unmute
  private func handleToggleMute(arguments: [String: Any], result: @escaping FlutterResult) {
    guard let deviceId = arguments["devId"] as? String else {
      result(
        FlutterError(
          code: "MISSING_PARAMETER",
          message: "Thiếu tham số 'devId'",
          details: "devId must be a String"
        ))
      return
    }

    guard let muteValue = arguments["mute"] as? Int else {
      result(
        FlutterError(
          code: "MISSING_PARAMETER",
          message: "Thiếu tham số 'mute'",
          details: "mute must be an Int (0 or 1)"
        ))
      return
    }

    let isMuted = muteValue == 1

    videoControlService.toggleMute(deviceId: deviceId, isMuted: isMuted) {
      [weak self] success, error in
      DispatchQueue.main.async {
        if success {
          result([
            "success": true,
            "isMuted": isMuted,
            "isVoiceOn": !isMuted,
          ])
        } else {
          result(
            FlutterError(
              code: "TOGGLE_MUTE_FAILED",
              message: error ?? "Không thể bật/tắt âm thanh",
              details: "Device: \(deviceId), Mute: \(isMuted)"
            ))
        }
      }
    }
  }

  // MARK:Xử lý set video quality
  /// Xử lý set video quality
  private func handleSetVideoQuality(arguments: [String: Any], result: @escaping FlutterResult) {

    guard
      let deviceId = arguments["deviceId"] as? String,
      let quality = arguments["quality"] as? Int
    else {
      let missing = (arguments["deviceId"] as? String) == nil ? "deviceId" : "quality"
      let details = missing == "quality" ? "quality must be an Int (0-3)" : nil
      result(
        FlutterError(
          code: "MISSING_PARAMETER",
          message: "Thiếu tham số '\(missing)'",
          details: details
        )
      )
      return
    }

    videoControlService.setVideoQuality(deviceId: deviceId, quality: quality) {
      success, actualQuality, errorMsg in
      DispatchQueue.main.async {
        if success {
          result([
            "currentQuality": actualQuality,
            "message": "Đã thay đổi độ phân giải thành công. Đang khôi phục stream...",
          ])
        } else {
          result(
            FlutterError(
              code: "SET_QUALITY_FAILED",
              message: errorMsg ?? "Không thể đặt chất lượng video",
              details: nil
            )
          )
        }
      }
    }
  }
  //MARK: set private mode
  private func setPrivateModeHanlder(arguments: [String: Any], result: @escaping FlutterResult) {

    guard
      let deviceId = arguments["devId"] as? String,
      let isPrivate = arguments["isPrivate"] as? Bool
    else {
      result(
        FlutterError(
          code: "MISSING_PARAMETER",
          message: "Thiếu tham số",
          details: nil
        )
      )
      return
    }

    videoControlService.setPrivateMode(deviceId: deviceId, isPrivate: isPrivate) {
      success, errorMsg in
      DispatchQueue.main.async {
        if success {
          result([
            "success": true,
            "isPrivateMode": isPrivate,
          ])
        } else {
          result(
            FlutterError(
              code: "SET_PRIVATE_MODE_FAILED",
              message: errorMsg ?? "Không thể đặt chế độ riêng tư",
              details: nil
            )
          )
        }
      }
    }
  }
  /// Xử lý take screenshot
  private func handleTakeScreenshot(arguments: [String: Any], result: @escaping FlutterResult) {
    guard let deviceId = arguments["devId"] as? String else {
      result(
        FlutterError(
          code: "MISSING_PARAMETER",
          message: "Thiếu tham số 'devId'",
          details: "devId must be a String"
        ))
      return
    }
    videoControlService.takeScreenshot(deviceId: deviceId) { [weak self] success, filePath, error in
      DispatchQueue.main.async {
        if success, let path = filePath {
          // Trả về String đường dẫn file trực tiếp
          result(path)
        } else {
          result(
            FlutterError(
              code: "SCREENSHOT_FAILED",
              message: error ?? "Không thể chụp ảnh màn hình",
              details: "Device: \(deviceId)"
            ))
        }
      }
    }
  }

  /// Xử lý start recording
  private func handleStartRecording(arguments: [String: Any], result: @escaping FlutterResult) {
    guard let deviceId = arguments["devId"] as? String else {
      result(
        FlutterError(
          code: "MISSING_PARAMETER",
          message: "Thiếu tham số 'devId'",
          details: "devId must be a String"
        ))
      return
    }
    videoControlService.startRecording(deviceId: deviceId) { [weak self] success, error in
      DispatchQueue.main.async {
        if success {
          result([
            "success": true,
            "isRecording": true,
            "message": "Đã bắt đầu ghi hình",
          ])
        } else {
          let msg = error ?? "Không thể bắt đầu ghi hình"
          result(
            FlutterError(
              code: "START_RECORDING_FAILED",
              message: msg,
              details: "Device: \(deviceId)"
            ))
        }
      }
    }
  }

  /// Xử lý stop recording
  private func handleStopRecording(arguments: [String: Any], result: @escaping FlutterResult) {
    guard let deviceId = arguments["devId"] as? String else {
      result(
        FlutterError(
          code: "MISSING_PARAMETER",
          message: "Thiếu tham số 'devId'",
          details: "devId must be a String"
        ))
      return
    }

    videoControlService.stopRecording(deviceId: deviceId) { [weak self] success, filePath, error in
      DispatchQueue.main.async {
        if success {
          // Trả về String đường dẫn file recording trực tiếp
          result(filePath)
        } else {
          result(
            FlutterError(
              code: "STOP_RECORDING_FAILED",
              message: error ?? "Không thể dừng ghi hình",
              details: "Device: \(deviceId)"
            ))
        }
      }
    }
  }

  /// Xử lý start audio talk
  private func handleStartAudioTalk(arguments: [String: Any], result: @escaping FlutterResult) {
    guard let deviceId = arguments["devId"] as? String else {
      result(
        FlutterError(
          code: "MISSING_PARAMETER",
          message: "Thiếu tham số 'devId'",
          details: "devId must be a String"
        ))
      return
    }

    videoControlService.startAudioTalk(deviceId: deviceId) { [weak self] success, error in
      DispatchQueue.main.async {
        if success {
          result([
            "success": true,
            "isTalkOn": true,
            "message": "Đã bắt đầu đàm thoại",
          ])
        } else {
          result(
            FlutterError(
              code: "START_TALK_FAILED",
              message: error ?? "Không thể bắt đầu đàm thoại",
              details: "Device: \(deviceId)"
            ))
        }
      }
    }
  }

  /// Xử lý stop audio talk
  private func handleStopAudioTalk(arguments: [String: Any], result: @escaping FlutterResult) {
    guard let deviceId = arguments["devId"] as? String else {
      result(
        FlutterError(
          code: "MISSING_PARAMETER",
          message: "Thiếu tham số 'devId'",
          details: "devId must be a String"
        ))
      return
    }

    videoControlService.stopAudioTalk(deviceId: deviceId) { [weak self] success, error in
      DispatchQueue.main.async {
        if success {
          result([
            "success": true,
            "isTalkOn": false,
            "message": "Đã dừng đàm thoại",
          ])
        } else {
          result(
            FlutterError(
              code: "STOP_TALK_FAILED",
              message: error ?? "Không thể dừng đàm thoại",
              details: "Device: \(deviceId)"
            ))
        }
      }
    }
  }

  // MARK: - DP Operations

  /// Xử lý get DP JSON value
  /// Xử lý lấy giá trị của một DP từ một thiết bị cụ thể.
  private func handleGetDpJsonValue(arguments: [String: Any], result: @escaping FlutterResult) {

    guard let dpCodeString = arguments["dpCode"] as? String else {
      result(
        FlutterError(
          code: "INVALID_ARGUMENT",
          message: "Thiếu hoặc sai kiểu dữ liệu cho 'dpCode'",
          details: "dpCode must be a String"
        ))
      return
    }

    // Lấy deviceId từ arguments hoặc sử dụng current device
    // Để tương thích với Android, cần deviceId
    guard let deviceId = arguments["deviceId"] as? String else {
      result(
        FlutterError(
          code: "INVALID_ARGUMENT",
          message: "Thiếu hoặc sai kiểu dữ liệu cho 'deviceId'",
          details: "deviceId must be a String"
        ))
      return
    }

    // Gọi service để lấy giá trị DP từ device
    videoControlService.getDpJsonValue(deviceId: deviceId, dpCode: dpCodeString) { dpValue, error in
      DispatchQueue.main.async {
        if let error = error {
          // Nếu có lỗi, trả về FlutterError
          result(
            FlutterError(
              code: "GET_DP_FAILED",
              message: error,
              details: "deviceId: \(deviceId), dpCode: \(dpCodeString)"
            ))
        } else {
          // Trả về giá trị DP tìm thấy (có thể là nil nếu không tìm thấy)
          result(dpValue)
        }
      }
    }
  }

  /// Xử lý set DP JSON value
  private func handleSetDpJsonValue(arguments: [String: Any], result: @escaping FlutterResult) {
    // 1. Kiểm tra và lấy 'deviceId' một cách chính xác (dưới dạng String)
    guard let deviceId = arguments["deviceId"] as? String else {
      result(
        FlutterError(
          code: "INVALID_ARGUMENT",
          message: "Thiếu hoặc sai kiểu dữ liệu cho 'deviceId'",
          details: "deviceId must be a String."
        ))
      return
    }

    // 2. Kiểm tra và lấy 'dps' (dưới dạng Dictionary)
    guard let dps = arguments["dps"] as? [String: Any] else {
      result(
        FlutterError(
          code: "INVALID_ARGUMENT",
          message: "Thiếu hoặc sai kiểu dữ liệu cho 'dps'",
          details: "dps must be a Dictionary [String: Any]."
        ))
      return
    }

    // 3. Gọi đến service để thực thi logic
    // Giả sử bạn đã có hàm setDps trong tuyaDeviceInfoService
    videoControlService.setDpsJson(deviceId: deviceId, dps: dps) { success, errorMessage in
      DispatchQueue.main.async {
        if success {
          result(true)  // Trả về true nếu thành công
        } else {
          result(
            FlutterError(
              code: "SET_DP_FAILED",
              message: errorMessage ?? "Không thể đặt giá trị DP",
              details: "deviceId: \(deviceId), dps: \(dps)"
            ))
        }
      }
    }
  }

}
