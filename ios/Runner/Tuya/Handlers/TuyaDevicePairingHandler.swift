import Flutter
import ThingSmartActivatorKit
import ThingSmartBaseKit
import ThingSmartDeviceKit
import ThingSmartHomeKit
import UIKit

/// Handler xử lý Flutter method calls cho device pairing operations
/// Sử dụng TuyaDeviceService để xử lý business logic
class TuyaDevicePairingHandler: NSObject, FlutterPlugin {
  static let channelName = "tuya_device_pairing"
  static let eventChannelName = "tuya_pairing_events"

  private let deviceService = TuyaDeviceService.shared
  private var methodChannel: FlutterMethodChannel?
  private var eventChannel: FlutterEventChannel?
  private var eventSink: FlutterEventSink?

  // MARK: - Flutter Plugin Registration

  static func register(with registrar: FlutterPluginRegistrar) {
    let instance = TuyaDevicePairingHandler()

    // 📡 Method Channel cho gọi method
    let methodChannel = FlutterMethodChannel(
      name: channelName, binaryMessenger: registrar.messenger())
    instance.methodChannel = methodChannel
    registrar.addMethodCallDelegate(instance, channel: methodChannel)

    // 📡 Event Channel cho gửi pairing result
    let eventChannel = FlutterEventChannel(
      name: eventChannelName, binaryMessenger: registrar.messenger())
    instance.eventChannel = eventChannel
    eventChannel.setStreamHandler(instance)
  }

  // MARK: - Method Call Handler

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getToken":
      handleGetToken(call: call, result: result)
    case "startPairingQRCode":
      handleStartPairingQRCode(call: call, result: result)
    case "startPairingEZ":
      handleStartPairingEZ(call: call, result: result)
    case "startPairingAP":
      handleStartPairingAP(call: call, result: result)
    case "stopPairing":
      handleStopPairing(result: result)
    case "generateQRCode":
      handleGenerateQRCode(call: call, result: result)
    case "parseNBDeviceQRCode":
      handleParseNBDeviceQRCode(call: call, result: result)
    case "bindNBDevice":
      handleBindNBDevice(call: call, result: result)
    default:
      result(TuyaErrorHandler.methodNotImplementedError(call.method))
    }
  }

  // MARK: - Individual Method Handlers

  private func handleGetToken(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let homeId = args["homeId"] as? Int64
    else {
      result(TuyaErrorHandler.invalidArgumentsError("homeId is required"))
      return
    }

    deviceService.getToken(homeId: homeId) { serviceResult in
      switch serviceResult {
      case .success(let token):
        result(token)
      case .failure(let error):
        result(TuyaErrorHandler.createFlutterError(from: error))
      }
    }
  }

    private func handleGenerateQRCode(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any] else {
            result(TuyaErrorHandler.invalidArgumentsError("Arguments are required"))
            return
        }

        // Nếu không có thì fallback về ""
        let ssid = args["ssid"] as? String ?? ""
        let password = args["password"] as? String ?? ""
        let token = args["token"] as? String ?? ""

        deviceService.generateQRCode(ssid: ssid, password: password, token: token) { serviceResult in
          switch serviceResult {
          case .success(let qrString):
            result(qrString)
          case .failure(let error):
            result(TuyaErrorHandler.createFlutterError(from: error))
          }
        }
    }

  private func handleStartPairingQRCode(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let ssid = args["ssid"] as? String,
      let password = args["password"] as? String,
      let token = args["token"] as? String
    else {
      result(TuyaErrorHandler.invalidArgumentsError("ssid, password, token are required"))
      return
    }
    let timeout = args["timeout"] as? TimeInterval ?? 1000.0

    deviceService.startPairingQRCode(
      ssid: ssid,
      password: password,
      token: token,
      timeout: timeout,
      delegate: self
    ) { serviceResult in
      switch serviceResult {
      case .success:
        print("✅ Started pairing process for SSID: \(ssid)")
        result(true)
      case .failure(let error):
        print("❌ Failed to start pairing: \(error)")
        result(TuyaErrorHandler.createFlutterError(from: error))
      }
    }
  }

  private func handleStartPairingEZ(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let ssid = args["ssid"] as? String,
      let password = args["password"] as? String,
      let token = args["token"] as? String
    else {
      result(TuyaErrorHandler.invalidArgumentsError("ssid, password, token are required"))
      return
    }

    let timeout = args["timeout"] as? TimeInterval ?? 100.0

    deviceService.startPairingEZ(
      ssid: ssid,
      password: password,
      token: token,
      timeout: timeout,
      delegate: self
    ) { serviceResult in
      switch serviceResult {
      case .success:
        result(true)
      case .failure(let error):
        result(TuyaErrorHandler.createFlutterError(from: error))
      }
    }
  }

  private func handleStartPairingAP(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let ssid = args["ssid"] as? String,
      let password = args["password"] as? String,
      let token = args["token"] as? String
    else {
      result(TuyaErrorHandler.invalidArgumentsError("ssid, password, token are required"))
      return
    }

    let timeout = args["timeout"] as? TimeInterval ?? 100.0

    deviceService.startPairingAP(
      ssid: ssid,
      password: password,
      token: token,
      timeout: timeout,
      delegate: self
    ) { serviceResult in
      switch serviceResult {
      case .success:
        result(true)
      case .failure(let error):
        result(TuyaErrorHandler.createFlutterError(from: error))
      }
    }
  }

  private func handleStopPairing(result: @escaping FlutterResult) {
    deviceService.stopPairing { serviceResult in
      switch serviceResult {
      case .success:
        print("🛑 Stopped pairing process")
        result(true)
      case .failure(let error):
        print("❌ Failed to stop pairing: \(error)")
        result(TuyaErrorHandler.createFlutterError(from: error))
      }
    }
  }
  private func handleParseNBDeviceQRCode(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let qrContent = args["qrContent"] as? String
    else {
      print("[NB QRCode] Invalid arguments: qrContent is missing")  // Log lỗi argument
      result(TuyaErrorHandler.invalidArgumentsError("qrContent is required"))
      return
    }

    print("[NB QRCode] Start parsing QR content: \(qrContent)")  // Log input QR content

    deviceService.parseNBDeviceQRCode(qrContent: qrContent) { serviceResult in
      switch serviceResult {
      case .success(let qrData):
        print("[NB QRCode] Parsing success: \(qrData)")  // Log success
        result(qrData)
      case .failure(let error):
        print("[NB QRCode] Parsing failed: \(error.localizedDescription)")  // Log failure
        result(TuyaErrorHandler.createFlutterError(from: error))
      }
    }
  }

  private func handleBindNBDevice(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let deviceToken = args["deviceToken"] as? String,
      let timeZone = args["timeZone"] as? String,
      let spaceId = args["spaceId"] as? Int64
    else {
      result(TuyaErrorHandler.invalidArgumentsError("deviceToken, timeZone, spaceId are required"))
      return
    }

    deviceService.bindNBDevice(
      deviceToken: deviceToken,
      timeZone: timeZone,
      spaceId: spaceId
    ) { serviceResult in
      switch serviceResult {
      case .success(let bindResult):
        print("✅ NB-IoT device bound successfully: \(bindResult)")
        result(bindResult)
      case .failure(let error):
        print("❌ Failed to bind NB-IoT device: \(error)")
        result(TuyaErrorHandler.createFlutterError(from: error))
      }
    }
  }

  // MARK: - Private Helper Methods

  /// Gửi pairing result qua EventChannel
  private func sendPairingResult(_ data: [String: Any]) {
    DispatchQueue.main.async { [weak self] in
      self?.eventSink?(data)
      print("📡 Sent pairing result to Flutter: \(data)")
    }
  }
}

// MARK: - ThingSmartActivatorDelegate
extension TuyaDevicePairingHandler: ThingSmartActivatorDelegate {
  func activator(
    _ activator: ThingSmartActivator!,
    didReceiveDevice deviceModel: ThingSmartDeviceModel?,
    error: Error?
  ) {
    if let error = error {
      // ❌ Pairing failed
      print("❌ Pairing failed: \(error.localizedDescription)")
      let errorData = TuyaDeviceService.createErrorData(from: error)
      sendPairingResult(errorData)
    } else if let deviceModel = deviceModel {
      let deviceData = TuyaDeviceService.deviceModelToDictionary(deviceModel)
      sendPairingResult(deviceData)
    } else {
      // 🚫 Unknown state
      print("🚫 Pairing completed with unknown state")
      let unknownData =
        [
          "success": false,
          "error": "Unknown pairing state",
        ] as [String: Any]
      sendPairingResult(unknownData)
    }
  }
}

// MARK: - FlutterStreamHandler
extension TuyaDevicePairingHandler: FlutterStreamHandler {
  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    self.eventSink = events
    print("📡 EventChannel listener registered")
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    self.eventSink = nil
    print("📡 EventChannel listener cancelled")
    return nil
  }
}
