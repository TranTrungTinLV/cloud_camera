import Flutter
import ThingModuleManager
import ThingSmartCameraKit
import UIKit
import os.log

@objc class TuyaCloudStorageHandler: NSObject, FlutterPlugin {
  private var eventSink: FlutterEventSink?

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "tuya_cloud_storage", binaryMessenger: registrar.messenger())
    let instance = TuyaCloudStorageHandler()
    registrar.addMethodCallDelegate(instance, channel: channel)

    let eventChannel = FlutterEventChannel(
      name: "tuya_cloud_storage_event", binaryMessenger: registrar.messenger())
    eventChannel.setStreamHandler(instance)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "openPurchasePage":
      guard
        let args = call.arguments as? [String: Any],
        let deviceId = args["deviceId"] as? String,
        let homeId = args["homeId"] as? Int64,
        let language = args["language"] as? String,
        let categoryCode = args["categoryCode"] as? String
      else {
        result(
          FlutterError(
            code: "INVALID_ARGS", message: "deviceId, homeId, language, categoryCode required",
            details: nil))
        return
      }

      openCloudStoragePurchaseFlow(
        deviceId: deviceId, homeId: homeId, language: language, categoryCode: categoryCode)
      result(nil)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func openCloudStoragePurchaseFlow(
    deviceId: String, homeId: Int64, language: String, categoryCode: String
  ) {
    // 1. check support cloud storage
    let supported = ThingSmartCloudManager.isSupportCloudStorage(deviceId)
    logInfo("isSupportCloudStorage::(\(deviceId)) = \(supported)")
    if !supported {
      sendEvent("not_supported", data: ["deviceId": deviceId])
      return
    }

    // 2. Nếu hỗ trợ, tiếp tục fetch URL dịch vụ
    logInfo("deviceId pre get url:::\(deviceId)")

    // Convert categoryCode string to appropriate enum value
    let categoryCodeEnum: ThingCameraVASCategoryCode
    switch categoryCode.lowercased() {
    case "cloud":
      categoryCodeEnum = ThingCameraVASCategoryCode.cloud
    case "inspection":
        categoryCodeEnum = ThingCameraVASCategoryCode.inspection
    default:
        categoryCodeEnum = ThingCameraVASCategoryCode.cloud
    }

    let cameraVASParams = ThingSmartCameraVASParams(
      spaceId: homeId,
      languageCode: language,
      hybridType: .miniApp,
      categoryCode: categoryCodeEnum,
      devId: deviceId,
      extInfo: nil
    )

    let vas = ThingSmartCameraVAS()
      print("vasvas:::: \(vas)")
   //  logCameraVASParams(cameraVASParams)  // logs params
    vas.fetchValueAddedServiceUrl(with: cameraVASParams) { [weak self] response in
      if let url = response?.url {
        self?.openRoute(url: url, deviceId: deviceId)
      } else {
        self?.sendEvent("error", data: ["deviceId": deviceId, "message": "URL is nil"])
      }
    } failure: { [weak self] error in
      let errMsg = error?.localizedDescription ?? "Unknown"
      self?.sendEvent("error", data: ["deviceId": deviceId, "message": errMsg])
    }
  }

  private func openRoute(url: String, deviceId: String) {
    if let routeService = ThingModule.routeService() {
        print("url11::: \(url)")
      routeService.openRoute(url, withParams: nil)
      sendEvent("purchase_page_opened", data: ["deviceId": deviceId, "url": url])
    } else {
      logError("routeService là nil — không mở được route")
      sendEvent("error", data: ["deviceId": deviceId, "message": "routeService is nil"])
    }
  }

  // MARK: - Event Handling
  private func sendEvent(_ event: String, data: [String: Any]? = nil) {
    DispatchQueue.main.async {
      var payload: [String: Any] = ["event": event]
      if let d = data {
        payload.merge(d) { _, new in new }
      }
      self.eventSink?(payload)
    }
  }

  // MARK: - Logging
  private static let logger = OSLog(subsystem: "com.yourapp.cloudstorage", category: "TuyaCloud")

  private func logInfo(_ message: String) {
    os_log("%@", log: TuyaCloudStorageHandler.logger, type: .info, message)
    print("[TuyaCloudStorage] \(message)")
  }
  private func logError(_ message: String) {
    os_log("%@", log: TuyaCloudStorageHandler.logger, type: .error, message)
    print("[TuyaCloudStorage ERROR] \(message)")
  }
}

extension TuyaCloudStorageHandler: FlutterStreamHandler {
  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    self.eventSink = events
    return nil
  }
  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    self.eventSink = nil
    return nil
  }
}
