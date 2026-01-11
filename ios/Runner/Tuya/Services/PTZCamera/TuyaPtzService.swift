import Foundation
import ThingSmartCameraKit
import os.log

// MARK: - Enums
enum PtzDirection: Int, CaseIterable {
  case up = 0
  case upRight = 1
  case right = 2
  case downRight = 3
  case down = 4
  case downLeft = 5
  case left = 6
  case upLeft = 7

  var tuyaDirection: ThingSmartPTZControlDirection {
    switch self {
    case .up: return .up
    case .upRight: return .rightUp
    case .right: return .right
    case .downRight: return .rightDown
    case .down: return .down
    case .downLeft: return .leftDown
    case .left: return .left
    case .upLeft: return .leftUp
    }
  }
}

// MARK: - Models
struct PtzResponse {
  let success: Bool
  let message: String?
  let data: Any?

  init(success: Bool, message: String? = nil, data: Any? = nil) {
    self.success = success
    self.message = message
    self.data = data
  }
}

// MARK: - PTZ Service
class TuyaPtzService: NSObject, ThingSmartPTZManagerDeletate {
  static let shared = TuyaPtzService()

  private var ptzManager: ThingSmartPTZManager?
  private var deviceId: String?
  private let collectionPointService = TuyaCollectionPointService.shared

  override init() {
    super.init()
  }

  // MARK: - Setup
  func initializePtz(deviceId: String) -> PtzResponse {
    self.deviceId = deviceId
    self.ptzManager = ThingSmartPTZManager(deviceId: deviceId)
    self.ptzManager?.delegate = self

    return PtzResponse(success: true, message: "PTZ initialized successfully")
  }

  // MARK: - PTZ Control
  func isSupportPtzControl() -> Bool {
    return ptzManager?.isSupportPTZControl() ?? false
  }

  func getSupportedDirections() -> [String] {
    guard let directions = ptzManager?.requestSupportedPTZControlDirections() else {
      return []
    }
    return directions.compactMap { $0 as? String }
  }

  func startPtzControl(direction: Int, completion: @escaping (PtzResponse) -> Void) {
    guard let ptzManager = ptzManager,
      let ptzDirection = PtzDirection(rawValue: direction)
    else {
      completion(
        PtzResponse(success: false, message: "Invalid direction or PTZ manager not initialized"))
      return
    }

    ptzManager.startPTZ(with: ptzDirection.tuyaDirection) { result in
      completion(PtzResponse(success: true, message: "PTZ control started"))
    } failure: { error in
      completion(PtzResponse(success: false, message: error?.localizedDescription))
    }
  }

  func stopPtzControl(completion: @escaping (PtzResponse) -> Void) {
    guard let ptzManager = ptzManager else {
      completion(PtzResponse(success: false, message: "PTZ manager not initialized"))
      return
    }

    ptzManager.stopPTZ { result in
      completion(PtzResponse(success: true, message: "PTZ control stopped"))
    } failure: { error in
      completion(PtzResponse(success: false, message: error?.localizedDescription))
    }
  }

  // MARK: - Zoom Control
  func isSupportZoomAction() -> Bool {
    return ptzManager?.isSupportZoomAction() ?? false
  }

  func startZoomControl(isEnlarge: Bool, completion: @escaping (PtzResponse) -> Void) {
    guard let ptzManager = ptzManager else {
      completion(PtzResponse(success: false, message: "PTZ manager not initialized"))
      return
    }

    ptzManager.startPTZZoom(withIsEnlarge: isEnlarge) { result in
      completion(PtzResponse(success: true, message: "Zoom control started"))
    } failure: { error in
      completion(PtzResponse(success: false, message: error?.localizedDescription))
    }
  }

  func stopZoomControl(completion: @escaping (PtzResponse) -> Void) {
    guard let ptzManager = ptzManager else {
      completion(PtzResponse(success: false, message: "PTZ manager not initialized"))
      return
    }

    ptzManager.stopZoomAction { result in
      completion(PtzResponse(success: true, message: "Zoom control stopped"))
    } failure: { error in
      completion(PtzResponse(success: false, message: error?.localizedDescription))
    }
  }

  // MARK: - Collection Point (Wrapper methods)
  func isSupportCollectionPoint() -> Bool {
    return collectionPointService.isSupportCollectionPoint(ptzManager)
  }

  func couldOperateCollectionPoint() -> Bool {
    return collectionPointService.couldOperateCollectionPoint(ptzManager)
  }

  func getCollectionPointList(completion: @escaping (PtzResponse) -> Void) {
    collectionPointService.getCollectionPointList(ptzManager, completion: completion)
  }

  func addCollectionPoint(name: String, completion: @escaping (PtzResponse) -> Void) {
    guard let deviceId = deviceId else {
      completion(PtzResponse(success: false, message: "Device ID not initialized"))
      return
    }
    collectionPointService.addCollectionPoint(
      ptzManager, deviceId: deviceId, name: name, completion: completion)
  }

  func deleteCollectionPoints(
    models: [ThingCameraCollectionPointModel], completion: @escaping (PtzResponse) -> Void
  ) {
    print("🗑️ [TuyaPtzService] deleteCollectionPoints called with \(models.count) models")
    collectionPointService.deleteCollectionPoints(
      ptzManager, models: models, completion: completion)
  }

  func renameCollectionPoint(
    model: ThingCameraCollectionPointModel, newName: String,
    completion: @escaping (PtzResponse) -> Void
  ) {
    collectionPointService.renameCollectionPoint(
      ptzManager, model: model, newName: newName, completion: completion)
  }

  func viewCollectionPoint(
    model: ThingCameraCollectionPointModel, completion: @escaping (PtzResponse) -> Void
  ) {
    collectionPointService.viewCollectionPoint(ptzManager, model: model, completion: completion)
  }
}

// MARK: - ThingSmartPTZManagerDeletate
extension TuyaPtzService {
  func collectionPointAction(_ manager: ThingSmartPTZManager, actionType: Int) {
    print("Collection point action: \(actionType)")
  }

  func didUpdateCruiseSwitchState(_ manager: ThingSmartPTZManager, isOpen: Bool) {
    print("Cruise switch state: \(isOpen)")
  }

  func didUpdateCruiseMode(
    _ manager: ThingSmartPTZManager, currentCruiseMode: ThingSmartPTZControlCruiseMode
  ) {
    print("Cruise mode: \(currentCruiseMode)")
  }

  func didUpdateCruiseTimeMode(
    _ manager: ThingSmartPTZManager, currentTimeMode: ThingSmartPTZControlCruiseTimeMode
  ) {
    print("Cruise time mode: \(currentTimeMode)")
  }

  func didUpdateCruiseTimeModeTime(
    _ manager: ThingSmartPTZManager, startTime: String, endTime: String
  ) {
    print("Cruise time: \(startTime) - \(endTime)")
  }

  func didUpdateMotionTrackingState(_ manager: ThingSmartPTZManager, isOpen: Bool) {
    print("Motion tracking state: \(isOpen)")
  }
}
