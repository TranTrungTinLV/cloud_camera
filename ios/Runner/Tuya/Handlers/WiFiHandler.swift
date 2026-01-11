import Flutter
import UIKit

// MARK: - WiFiMethodChannelHandler (Flutter Plugin)
class WiFiMethodChannelHandler: NSObject, FlutterPlugin {

  private let wifiHandler = WiFiHandler()

  // MARK: - FlutterPlugin

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "wifi_service",
      binaryMessenger: registrar.messenger()
    )

    let instance = WiFiMethodChannelHandler()
    registrar.addMethodCallDelegate(instance, channel: channel)

    print("✅ WiFiMethodChannelHandler registered successfully")
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    print("📱 WiFiMethodChannelHandler: Received method call: \(call.method)")
    wifiHandler.handle(call: call, result: result)
  }
}

// MARK: - WiFiHandler
class WiFiHandler {

  private let wifiService = WiFiService.shared

  // MARK: - Public Methods

  /// Xử lý các method call từ Flutter
  /// - Parameters:
  ///   - call: FlutterMethodCall từ Flutter
  ///   - result: FlutterResult callback để trả kết quả về Flutter
  func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getCurrentWifiSSID":
      handleGetCurrentSSID(result: result)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - Private Methods

  /// Lấy SSID của WiFi hiện tại
  private func handleGetCurrentSSID(result: @escaping FlutterResult) {
    
    wifiService.getCurrentSSID { ssid in
      DispatchQueue.main.async {
        if let ssid = ssid {
          
          result(ssid)
        } else {
          print("⚠️ WiFiHandler: No SSID available")
          result(
            FlutterError(
              code: "NO_SSID",
              message:
                "Unable to get WiFi SSID. Please check location permission and WiFi connection.",
              details: nil
            ))
        }
      }
    }
  }
}
