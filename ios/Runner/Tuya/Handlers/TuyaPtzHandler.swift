import Flutter
import ThingSmartCameraKit

@objc class TuyaPtzHandler: NSObject, FlutterPlugin {
  private let ptzService = TuyaPtzService.shared
  private var eventSink: FlutterEventSink?

  // MARK: - Plugin Registration
  static func register(with registrar: FlutterPluginRegistrar) {
    // Method Channel for PTZ control commands
    let methodChannel = FlutterMethodChannel(
      name: "tuya_ptz_control",
      binaryMessenger: registrar.messenger()
    )

    // Event Channel for PTZ status updates
    let eventChannel = FlutterEventChannel(
      name: "ptz_control_event_channel",
      binaryMessenger: registrar.messenger()
    )

    let instance = TuyaPtzHandler()
    registrar.addMethodCallDelegate(instance, channel: methodChannel)
    eventChannel.setStreamHandler(instance)
  }

  override init() {
    super.init()
    setupPtzServiceCallbacks()
  }

  // MARK: - Setup PTZ Service Callbacks
  private func setupPtzServiceCallbacks() {
    // No callbacks needed for basic PTZ control
  }

  // MARK: - Event Helper
  private func sendEvent(_ event: String, data: [String: Any] = [:]) {
    DispatchQueue.main.async {
      var eventData: [String: Any] = ["event": event]
      eventData.merge(data) { (_, new) in new }
      self.eventSink?(eventData)
    }
  }

  // MARK: - FlutterPlugin
  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    // MARK: - Initialization
    case "initializePtz":
      handleInitializePtz(call, result: result)
    // MARK: - PTZ Control
    case "isSupportPtzControl":
      result(ptzService.isSupportPtzControl())
    case "getSupportedDirections":
      result(ptzService.getSupportedDirections())
    case "ptzControl":
      handlePtzControl(call, result: result)
    case "ptzStop":
      handleStopPtzControl(call, result: result)
    case "zoomControl":
      handleZoomControl(call, result: result)
    // MARK: - Collection Point (Vị trí yêu thích)
    case "isSupportCollectionPoint":
      result(ptzService.isSupportCollectionPoint())
    case "couldOperateCollectionPoint":
      result(ptzService.couldOperateCollectionPoint())
    case "getCollectionPointList":
      handleGetCollectionPointList(call, result: result)
    case "addCollectionPoint":
      handleAddCollectionPoint(call, result: result)
    case "deleteCollectionPoints":
      handleDeleteCollectionPoints(call, result: result)
    case "renameCollectionPoint":
      handleRenameCollectionPoint(call, result: result)
    case "viewCollectionPoint":
      handleViewCollectionPoint(call, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}

// MARK: - Method Handlers
extension TuyaPtzHandler {

  private func handleInitializePtz(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let deviceId = args["deviceId"] as? String
    else {
      result(
        FlutterError(code: "INVALID_ARGUMENTS", message: "Device ID is required", details: nil))
      return
    }

    let response = ptzService.initializePtz(deviceId: deviceId)
    result(responseToMap(response))
  }

  private func handlePtzControl(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let devId = args["devId"] as? String,
      let value = args["value"] as? Int
    else {
      result(
        FlutterError(code: "INVALID_ARGUMENTS", message: "Required arguments missing", details: nil)
      )
      return
    }

    // Khởi tạo PTZ nếu chưa có
    let response = ptzService.initializePtz(deviceId: devId)
    if !response.success {
      result(FlutterError(code: "PTZ_INIT_ERROR", message: response.message, details: nil))
      return
    }

    // Gửi lệnh PTZ với direction code từ Flutter
    ptzService.startPtzControl(direction: value) { response in
      DispatchQueue.main.async {
        if response.success {
          result("success")
        } else {
          result(FlutterError(code: "PTZ_ERROR", message: response.message, details: nil))
        }
      }
    }
  }

  private func handleStopPtzControl(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let devId = args["devId"] as? String
    else {
      result(FlutterError(code: "INVALID_ARGUMENTS", message: "devId is required", details: nil))
      return
    }

    ptzService.stopPtzControl { response in
      DispatchQueue.main.async {
        if response.success {
          result("success")
        } else {
          result(FlutterError(code: "PTZ_STOP_ERROR", message: response.message, details: nil))
        }
      }
    }
  }

  private func handleZoomControl(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let direction = args["direction"] as? String
    else {
      result(
        FlutterError(code: "INVALID_ARGUMENTS", message: "Direction is required", details: nil))
      return
    }

    switch direction {
    case "in":
      ptzService.startZoomControl(isEnlarge: true) { response in
        DispatchQueue.main.async {
          if response.success {
            result("zoom_in success")
          } else {
            result(FlutterError(code: "ZOOM_ERROR", message: response.message, details: nil))
          }
        }
      }
    case "out":
      ptzService.startZoomControl(isEnlarge: false) { response in
        DispatchQueue.main.async {
          if response.success {
            result("zoom_out success")
          } else {
            result(FlutterError(code: "ZOOM_ERROR", message: response.message, details: nil))
          }
        }
      }
    case "stop":
      ptzService.stopZoomControl { response in
        DispatchQueue.main.async {
          if response.success {
            result("zoom_stopped")
          } else {
            result(FlutterError(code: "ZOOM_STOP_ERROR", message: response.message, details: nil))
          }
        }
      }
    default:
      result(
        FlutterError(code: "INVALID_DIRECTION", message: "Invalid zoom direction", details: nil))
    }
  }

  // MARK: - Collection Point Handlers
  private func handleGetCollectionPointList(
    _ call: FlutterMethodCall, result: @escaping FlutterResult
  ) {
    guard let args = call.arguments as? [String: Any],
      let devId = args["devId"] as? String
    else {
      result(FlutterError(code: "INVALID_ARGUMENTS", message: "devId is required", details: nil))
      return
    }

    // Khởi tạo PTZ nếu chưa có
    let response = ptzService.initializePtz(deviceId: devId)
    if !response.success {
      result(FlutterError(code: "PTZ_INIT_ERROR", message: response.message, details: nil))
      return
    }

    ptzService.getCollectionPointList { response in
      DispatchQueue.main.async { [self] in
        if response.success {
          result(responseToMap(response))
        } else {
          result(
            FlutterError(code: "COLLECTION_POINT_ERROR", message: response.message, details: nil))
        }
      }
    }
  }

  private func handleAddCollectionPoint(_ call: FlutterMethodCall, result: @escaping FlutterResult)
  {
    guard let args = call.arguments as? [String: Any],
      let devId = args["devId"] as? String,
      let name = args["name"] as? String
    else {
      result(
        FlutterError(
          code: "INVALID_ARGUMENTS", message: "devId and name are required", details: nil))
      return
    }

    print("🔍 Debug: handleAddCollectionPoint - devId: \(devId), name: \(name)")

    // Khởi tạo PTZ nếu chưa có
    let response = ptzService.initializePtz(deviceId: devId)
    print(
      "🔍 Debug: PTZ init response - success: \(response.success), message: \(response.message ?? "nil")"
    )

    if !response.success {
      result(FlutterError(code: "PTZ_INIT_ERROR", message: response.message, details: nil))
      return
    }

    print("🔍 Debug: Gọi addCollectionPoint...")
    ptzService.addCollectionPoint(name: name) { response in
      print(
        "🔍 Debug: addCollectionPoint callback - success: \(response.success), message: \(response.message ?? "nil")"
      )
      DispatchQueue.main.async {
        if response.success {
          print("🎉 [TuyaPtzHandler] ĐANG GỌI result('success') - TRẢ VỀ CHO FLUTTER!")
          result("success")
          print("🎉 [TuyaPtzHandler] ĐÃ GỌI result() XONG!")
        } else {
          print("❌ [TuyaPtzHandler] ĐANG GỌI result(FlutterError)")
          result(
            FlutterError(
              code: "ADD_COLLECTION_POINT_ERROR", message: response.message, details: nil))
          print("❌ [TuyaPtzHandler] ĐÃ GỌI result(error) XONG!")
        }
      }
    }
  }

  private func handleDeleteCollectionPoints(
    _ call: FlutterMethodCall, result: @escaping FlutterResult
  ) {
    print("🗑️ [TuyaPtzHandler] handleDeleteCollectionPoints called")
    guard let args = call.arguments as? [String: Any],
      let devId = args["devId"] as? String,
      let modelsData = args["models"] as? [[String: Any]]
    else {
      print("❌ [TuyaPtzHandler] Invalid arguments")
      result(
        FlutterError(
          code: "INVALID_ARGUMENTS", message: "devId and models are required", details: nil))
      return
    }
    print("🗑️ [TuyaPtzHandler] devId=\(devId), models count=\(modelsData.count)")

    // Khởi tạo PTZ nếu chưa có
    let response = ptzService.initializePtz(deviceId: devId)
    if !response.success {
      result(FlutterError(code: "PTZ_INIT_ERROR", message: response.message, details: nil))
      return
    }

    // Convert data to ThingCameraCollectionPointModel array
    print("🗑️ [TuyaPtzHandler] Converting \(modelsData.count) models...")
    let models = modelsData.compactMap { data -> ThingCameraCollectionPointModel? in
      guard let devId = data["devId"] as? String,
        let pointId = data["pointId"] as? String,
        let mpId = data["mpId"] as? String,
        let name = data["name"] as? String,
        let pic = data["pic"] as? String,
        let pos = data["pos"] as? String,
        let encryption = data["encryption"] as? String
      else {
        print("⚠️ [TuyaPtzHandler] Failed to parse model: \(data)")
        return nil
      }

      let model = ThingCameraCollectionPointModel()
      model.devId = devId
      model.pointId = pointId
      model.mpId = mpId
      model.name = name
      model.pic = pic
      model.pos = pos
      model.encryption = encryption
      print("🗑️ [TuyaPtzHandler] Converted model: pointId=\(pointId), mpId=\(mpId)")
      return model
    }
    print("🗑️ [TuyaPtzHandler] Successfully converted \(models.count) models")
    print("🗑️ [TuyaPtzHandler] Calling ptzService.deleteCollectionPoints...")

    ptzService.deleteCollectionPoints(models: models) { response in
      print("🗑️ [TuyaPtzHandler] Service response: success=\(response.success)")
      DispatchQueue.main.async {
        if response.success {
          print("🎉 [TuyaPtzHandler] ĐANG GỌI result('success') - TRẢ VỀ CHO FLUTTER!")
          result("success")
          print("🎉 [TuyaPtzHandler] ĐÃ GỌI result() XONG!")
        } else {
          print("❌ [TuyaPtzHandler] ĐANG GỌI result(FlutterError)")
          result(
            FlutterError(
              code: "DELETE_COLLECTION_POINT_ERROR", message: response.message, details: nil))
          print("❌ [TuyaPtzHandler] ĐÃ GỌI result(error) XONG!")
        }
      }
    }
  }

  private func handleRenameCollectionPoint(
    _ call: FlutterMethodCall, result: @escaping FlutterResult
  ) {
    guard let args = call.arguments as? [String: Any],
      let devId = args["devId"] as? String,
      let modelData = args["model"] as? [String: Any],
      let newName = args["newName"] as? String
    else {
      result(
        FlutterError(
          code: "INVALID_ARGUMENTS", message: "devId, model, and newName are required", details: nil
        ))
      return
    }

    // Khởi tạo PTZ nếu chưa có
    let response = ptzService.initializePtz(deviceId: devId)
    if !response.success {
      result(FlutterError(code: "PTZ_INIT_ERROR", message: response.message, details: nil))
      return
    }

    // Convert data to ThingCameraCollectionPointModel
    guard let pointId = modelData["pointId"] as? String,
      let mpId = modelData["mpId"] as? String,
      let name = modelData["name"] as? String,
      let pic = modelData["pic"] as? String,
      let pos = modelData["pos"] as? String,
      let encryption = modelData["encryption"] as? String
    else {
      result(FlutterError(code: "INVALID_MODEL_DATA", message: "Invalid model data", details: nil))
      return
    }

    let model = ThingCameraCollectionPointModel()
    model.devId = devId
    model.pointId = pointId
    model.mpId = mpId
    model.name = name
    model.pic = pic
    model.pos = pos
    model.encryption = encryption

    ptzService.renameCollectionPoint(model: model, newName: newName) { response in
      DispatchQueue.main.async {
        if response.success {
          result("success")
        } else {
          result(
            FlutterError(
              code: "RENAME_COLLECTION_POINT_ERROR", message: response.message, details: nil))
        }
      }
    }
  }

  private func handleViewCollectionPoint(_ call: FlutterMethodCall, result: @escaping FlutterResult)
  {
    print("📍 [TuyaPtzHandler] handleViewCollectionPoint called")
    guard let args = call.arguments as? [String: Any],
      let devId = args["devId"] as? String,
      let modelData = args["model"] as? [String: Any]
    else {
      print("❌ [TuyaPtzHandler] Invalid arguments")
      result(
        FlutterError(
          code: "INVALID_ARGUMENTS", message: "devId and model are required", details: nil))
      return
    }
    print("📍 [TuyaPtzHandler] devId=\(devId)")
    print("📍 [TuyaPtzHandler] modelData=\(modelData)")

    // Khởi tạo PTZ nếu chưa có
    let response = ptzService.initializePtz(deviceId: devId)
    if !response.success {
      result(FlutterError(code: "PTZ_INIT_ERROR", message: response.message, details: nil))
      return
    }

    // Convert data to ThingCameraCollectionPointModel
    print("📍 [TuyaPtzHandler] Converting mo del data...")
    guard let pointId = modelData["pointId"] as? String,
      let mpId = modelData["mpId"] as? String,
      let name = modelData["name"] as? String,
      let pic = modelData["pic"] as? String,
      let pos = modelData["pos"] as? String,
      let encryption = modelData["encryption"] as? String
    else {
      print("❌ [TuyaPtzHandler] Invalid model data structure")
      result(FlutterError(code: "INVALID_MODEL_DATA", message: "Invalid model data", details: nil))
      return
    }

    let model = ThingCameraCollectionPointModel()
    model.devId = devId
    model.pointId = pointId
    model.mpId = mpId
    model.name = name
    model.pic = pic
    model.pos = pos
    model.encryption = encryption

    print("📍 [TuyaPtzHandler] Model created: pointId=\(pointId), mpId=\(mpId), name=\(name)")
    print("📍 [TuyaPtzHandler] Calling ptzService.viewCollectionPoint...")

    ptzService.viewCollectionPoint(model: model) { response in
      print("📍 [TuyaPtzHandler] Service response: success=\(response.success)")
      DispatchQueue.main.async {
        if response.success {
          result("success")
        } else {
          result(
            FlutterError(
              code: "VIEW_COLLECTION_POINT_ERROR", message: response.message, details: nil))
        }
      }
    }
  }

  // MARK: - Helper Methods
  private func responseToMap(_ response: PtzResponse) -> [String: Any] {
    var map: [String: Any] = [
      "success": response.success
    ]

    if let message = response.message {
      map["message"] = message
    }

    if let data = response.data {
      map["data"] = data
    }

    return map
  }

}

// MARK: - FlutterStreamHandler
extension TuyaPtzHandler: FlutterStreamHandler {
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
