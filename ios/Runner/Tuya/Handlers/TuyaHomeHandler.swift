import Flutter
import Foundation
import ThingSmartBaseKit

/// Handler xử lý Flutter method calls cho home management
/// Theo tài liệu: https://developer.tuya.com/en/docs/app-development/iOS_family?id=Kaixeor409hck
@objc class TuyaHomeHandler: NSObject, FlutterPlugin {
  static let channelName = "tuya_home"

  private let homeService = TuyaHomeService.shared

  // MARK: - Flutter Plugin Registration

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: channelName,
      binaryMessenger: registrar.messenger()
    )
    let instance = TuyaHomeHandler()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  // MARK: - Method Call Handler
  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    // Sửa: Thêm guard để define args
    guard let args = call.arguments as? [String: Any] else {
      // Để tạm thời cho các method không cần arguments
      let args: [String: Any] = [:]

      switch call.method {
      case "queryHomeList":
        handleGetHomeList(result: result)
        return
      case "getCurrentHomeId":
        handleGetCurrentHomeId(result: result)
        return
      case "getRoomCurrentHome":
        getRoomCurrentHome(result: result)
        return

      default:
        let errorData = TuyaErrorHandler.invalidArgumentsError("Missing arguments")
        result(
          FlutterError(
            code: errorData["code"] as! String,
            message: errorData["message"] as? String,
            details: errorData["details"]
          ))
        return
      }
    }

    switch call.method {
    case "createHome":
      handleCreateHome(args: args, result: result)
    case "removeRoomFromHome":
      removeRoomFromHome(args: args, result: result)
    case "getDeviceById":
      handleGetDeviceById(args: args, result: result)
    case "addRoomToCurrentHome":
      addRoomToCurrentHome(args: args, result: result)
    case "getDevicesOfRoom":
      handleGetDevicesOfRoom(args: args, result: result)
    case "addDeviceToRoom":
      addDeviceToRoom(args: args, result: result)
    case "removeDeviceFromRoom":
      removeDeviceFromRoom(args: args, result: result)
    case "updateRoomName":
      updateRoomName(args: args, result: result)

    default:
      let errorData = TuyaErrorHandler.methodNotImplementedError(call.method)
      result(
        FlutterError(
          code: errorData["code"] as! String,
          message: errorData["message"] as? String,
          details: errorData["details"]
        ))
    }
  }

  // MARK: - Individual Method Handlers

  private func handleCreateHome(args: [String: Any], result: @escaping FlutterResult) {
    do {
      let homeName = try args.requiredString(for: "homeName")
      let geoName = try args.requiredString(for: "geoName")
      let rooms = args["rooms"] as? [String] ?? []
      let latitude = args["latitude"] as? Double ?? 0.0
      let longitude = args["longitude"] as? Double ?? 0.0

      homeService.createHome(
        homeName: homeName,
        geoName: geoName,
        rooms: rooms,
        latitude: latitude,
        longitude: longitude
      ) { serviceResult in
        switch serviceResult {
        case .success(let homeId):
          result([
            "success": true,
            "homeId": homeId,
          ])
        case .failure(let error):
          let errorData = TuyaErrorHandler.createFlutterError(from: error)
          result(
            FlutterError(
              code: errorData["code"] as! String,
              message: errorData["message"] as? String,
              details: errorData["details"]
            ))
        }
      }
    } catch let error as TuyaError {
      let errorData = TuyaErrorHandler.createFlutterError(from: error)
      result(
        FlutterError(
          code: errorData["code"] as! String,
          message: errorData["message"] as? String,
          details: errorData["details"]
        ))
    } catch {
      let errorData = TuyaErrorHandler.createFlutterError(code: "INVALID_ARGUMENTS", error: error)
      result(
        FlutterError(
          code: errorData["code"] as! String,
          message: errorData["message"] as? String,
          details: errorData["details"]
        ))
    }
  }

  private func handleGetHomeList(result: @escaping FlutterResult) {
    homeService.getHomeListWithDevices { serviceResult in
      switch serviceResult {
      case .success(let homeListWithDevices):
        // LỌC data: chỉ giữ home có thiết bị
        let filteredHomes = homeListWithDevices.filter { home in
          if let deviceList = home["deviceList"] as? [Any] {
            return !deviceList.isEmpty
          }
          return false
        }

        result(filteredHomes)
      case .failure(let error):
        let errorData = TuyaErrorHandler.createFlutterError(from: error)
        result(
          FlutterError(
            code: errorData["code"] as! String,
            message: errorData["message"] as? String,
            details: errorData["details"]
          ))
      }
    }
  }

  private func handleGetDeviceById(args: [String: Any], result: @escaping FlutterResult) {

    do {
      let devId = try args.requiredString(for: "devId")

      homeService.getDeviceById(devId: devId) { serviceResult in
        switch serviceResult {
        case .success(let deviceData):
          result(deviceData)
        case .failure(let error):
          let errorData = TuyaErrorHandler.createFlutterError(from: error)
          result(
            FlutterError(
              code: errorData["code"] as! String,
              message: errorData["message"] as? String,
              details: errorData["details"]
            ))
        }
      }
    } catch let error as TuyaError {
      let errorData = TuyaErrorHandler.createFlutterError(from: error)
      result(
        FlutterError(
          code: errorData["code"] as! String,
          message: errorData["message"] as? String,
          details: errorData["details"]
        ))
    } catch {
      print("❌ [TuyaHomeHandler] Generic error: \(error)")
      let errorData = TuyaErrorHandler.createFlutterError(code: "INVALID_ARGUMENTS", error: error)
      result(
        FlutterError(
          code: errorData["code"] as! String,
          message: errorData["message"] as? String,
          details: errorData["details"]
        ))
    }
  }
  private func getRoomCurrentHome(result: @escaping FlutterResult) {
    homeService.getRoomListInCurrentHome { serviceResult in
      switch serviceResult {
      case .success(let data):
        result(["success": true, "data": data])
      case .failure(let error):
        print("Lỗi:", error)
        result(["success": false, "error": error.localizedDescription])
      }
    }
  }

  //MARK: Add room to current Home
  private func addRoomToCurrentHome(args: [String: Any], result: @escaping FlutterResult) {
    let roomName = args["roomName"] as? String ?? ""
    TuyaHomeService.shared.addRoomToCurrentHome(roomName: roomName) { serviceResult in
      switch serviceResult {
      case .success(let room):
        result(["success": true, "room": room])
      case .failure(let error):
        result(["success": false, "error": error.localizedDescription])
      }
    }
  }

  private func removeRoomFromHome(args: [String: Any], result: @escaping FlutterResult) {
    var roomId: Int64 = 0
    if let id = args["roomId"] as? Int64 {
      roomId = id
    } else if let id = args["roomId"] as? Int {
      roomId = Int64(id)
    } else if let idStr = args["roomId"] as? String, let id = Int64(idStr) {
      roomId = id
    }
    // Kiểm tra roomId hợp lệ
    guard roomId > 0 else {
      result(["success": false, "error": "roomId không hợp lệ"])
      return
    }
    TuyaHomeService.shared.removeRoomFromHome(roomId: roomId) { serviceResult in
      switch serviceResult {
      case .success(let room):
        result(["success": true, "room": room])
      case .failure(let error):
        result(["success": false, "error": error.localizedDescription])
      }
    }
  }

  private func handleGetCurrentHomeId(result: @escaping FlutterResult) {
    homeService.getOrCreateFirstHomeId { serviceResult in
      switch serviceResult {
      case .success(let homeId):
        result(["success": true, "homeId": homeId])
      case .failure(let error):
        let errorData = TuyaErrorHandler.createFlutterError(from: error)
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
  private func handleGetDevicesOfRoom(args: [String: Any], result: @escaping FlutterResult) {
    var homeId: Int64 = 0
    var roomId: Int64 = 0
    if let id = args["homeId"] as? Int64 {
      homeId = id
    } else if let id = args["homeId"] as? Int {
      homeId = Int64(id)
    } else if let idStr = args["homeId"] as? String, let id = Int64(idStr) {
      homeId = id
    }
    if let id = args["roomId"] as? Int64 {
      roomId = id
    } else if let id = args["roomId"] as? Int {
      roomId = Int64(id)
    } else if let idStr = args["roomId"] as? String, let id = Int64(idStr) {
      roomId = id
    }
    TuyaHomeService.shared.getDevicesOfRoom(homeId: homeId, roomId: roomId) { serviceResult in
      switch serviceResult {
      case .success(let data):
        result([
          "success": true, "devicesInRoom": data.devicesInRoom,
          "devicesNotInRoom": data.devicesNotInRoom,
        ])
      case .failure(let error):
        result(["success": false, "error": error.localizedDescription])
      }
    }
  }

  private func addDeviceToRoom(args: [String: Any], result: @escaping FlutterResult) {
    var roomId: Int64 = 0
    if let id = args["roomId"] as? Int64 {
      roomId = id
    } else if let id = args["roomId"] as? Int {
      roomId = Int64(id)
    } else if let idStr = args["roomId"] as? String, let id = Int64(idStr) {
      roomId = id
    }

    guard roomId > 0 else {
      result(["success": false, "error": "roomId không hợp lệ"])
      return
    }

    guard let devId = args["devId"] as? String,
      let homeId = args["homeId"] as? String
    else {
      result(["success": false, "error": "devId hoặc homeId không hợp lệ"])
      return
    }

    print("🚀 [TuyaHomeHandler] Calling addDeviceToRoom: roomId=\(roomId), devId=\(devId), homeId=\(homeId)")

    homeService.addDeviceToRoom(roomId: roomId, devId: devId, homeId: homeId) { serviceResult in
      switch serviceResult {
      case .success(let message):
        result(["success": true, "message": message])
      case .failure(let error):
        result(["success": false, "error": error.localizedDescription])
      }
    }
  }

  private func removeDeviceFromRoom(args: [String: Any], result: @escaping FlutterResult) {
    let roomId = (args["roomId"] as? Int64) ?? Int64(args["roomId"] as? Int ?? 0)
    guard let devId = args["devId"] as? String,
      let homeId = args["homeId"] as? String
    else {
      result(["success": false, "error": "devId không hợp lệ"])
      return
    }
    print("🔄 [TuyaHomeHanlder] Removing device \(devId) from room \(roomId)")
    homeService.removeDeviceFromRoom(roomId: roomId, devId: devId, homeId: homeId) {
      serviceResult in
      switch serviceResult {
      case .success(let message):
        result(["success": true, "message": message])
      case .failure(let error):
        result(["success": false, "error": error.localizedDescription])
      }
    }
  }
  private func updateRoomName(args: [String: Any], result: @escaping FlutterResult) {
    guard let roomId = args["roomId"] as? Int64,
      let homeId = args["homeId"] as? String,
      let roomName = args["roomName"] as? String
    else {
      result(["success": false, "error": "Missing required parameters"])
      return
    }

    homeService.updateRoomName(homeId: homeId, roomId: roomId, roomName: roomName) {
      serviceResult in
      switch serviceResult {
      case .success(let message):
        result(["success": true, "message": message])
      case .failure(let error):
        result(["success": false, "error": error.localizedDescription])
      }
    }
  }
}
