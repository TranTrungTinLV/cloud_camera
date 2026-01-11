import Foundation
import ThingSmartCameraKit
import ThingSmartDeviceKit

// MARK: - Collection Point Service
// ✅ Sử dụng trực tiếp ThingCameraCollectionPointModel từ SDK
class TuyaCollectionPointService: NSObject {
  static let shared = TuyaCollectionPointService()

  private override init() {}

  // MARK: - Support Check
  func isSupportCollectionPoint(_ ptzManager: ThingSmartPTZManager?) -> Bool {
    return ptzManager?.isSupportCollectionPoint() ?? false
  }

  func couldOperateCollectionPoint(_ ptzManager: ThingSmartPTZManager?) -> Bool {
    return ptzManager?.couldOperateCollectionPoint() ?? false
  }

  // MARK: - Get Collection Points
  func getCollectionPointList(
    _ ptzManager: ThingSmartPTZManager?,
    completion: @escaping (PtzResponse) -> Void
  ) {
    guard let ptzManager = ptzManager else {
      completion(PtzResponse(success: false, message: "PTZ manager not initialized"))
      return
    }

    ptzManager.requestCollectionPointList { tuyaModels in
      guard let tuyaModels = tuyaModels as? [ThingCameraCollectionPointModel] else {
        completion(PtzResponse(success: false, message: "Invalid response format"))
        return
      }

      print("🔍 [TuyaCollectionPointService] Received \(tuyaModels.count) presets from SDK:")
      let data = tuyaModels.map { model -> [String: Any] in
        let name = model.name ?? ""
        print("   - Name: '\(name)', ID: \(model.pointId ?? "nil")")
        return [
          "devId": model.devId ?? "",
          "pointId": model.pointId ?? "",
          "mpId": model.mpId ?? "",
          "name": name,
          "pic": model.pic ?? "",
          "pos": model.pos ?? "",
          "encryption": model.encryption ?? "",
        ]
      }

      completion(PtzResponse(success: true, message: "Success", data: data))

    } failure: { error in
      let errorMsg = error?.localizedDescription ?? "Unknown error"
      print("❌ Failed to get collection points: \(errorMsg)")
      completion(PtzResponse(success: false, message: errorMsg))
    }
  }

  // MARK: - Add Collection Point
  func addCollectionPoint(
    _ ptzManager: ThingSmartPTZManager?,
    deviceId: String,
    name: String,
    completion: @escaping (PtzResponse) -> Void
  ) {
    guard let ptzManager = ptzManager else {
      completion(PtzResponse(success: false, message: "PTZ manager not initialized"))
      return
    }

    // Kiểm tra trạng thái cruise
    let cruiseState = ptzManager.getCurrentCruiseState()
    // Nếu đang cruise, cần tắt trước
    if cruiseState != .none {
      // ✅ Gọi hàm mới sử dụng SDK methods
      disableCruiseSwitchWithSDK(ptzManager, deviceId: deviceId) { [weak self] success in
        if success {
          self?.performAddCollectionPoint(ptzManager, name: name, completion: completion)
        } else {
          completion(PtzResponse(success: false, message: "Failed to disable cruise switch"))
        }
      }
    } else {
      // Cruise đã tắt, thêm trực tiếp
      performAddCollectionPoint(ptzManager, name: name, completion: completion)
    }
  }

  // MARK: - Private: Disable Cruise Switch (SDK Native)
  /**
   * ✅ Tắt cruise bằng SDK methods
   * Chiến lược mới: Ưu tiên setCruiseOpen(false) trước vì đây là công tắc chính.
   */
  private func disableCruiseSwitchWithSDK(
    _ ptzManager: ThingSmartPTZManager,
    deviceId: String,
    completion: @escaping (Bool) -> Void
  ) {

    var isFinished = false
    func finish(_ result: Bool) {
      if !isFinished {
        isFinished = true
        completion(result)
      }
    }

    // Timeout cho Strategy 1
    DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
      if !isFinished {
        triggerStrategy2()
      }
    }

    ptzManager.setCruiseOpen(
      false,
      success: { _ in
        if isFinished { return }

        // Đợi thiết bị ổn định
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
          if isFinished { return }
          let state = ptzManager.getCurrentCruiseState()
          if state == .none {
            finish(true)
          } else {

            triggerStrategy2()
          }
        }
      },
      failure: { error in
        if isFinished { return }
        let errorMsg = error?.localizedDescription ?? "Unknown"
        triggerStrategy2()
      })

    func triggerStrategy2() {
      if isFinished { return }

      // Timeout cho Strategy 2
      DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
        if !isFinished {
          triggerStrategy3()
        }
      }

      ptzManager.setCruiseState(
        .none,
        success: {
          if isFinished { return }
          DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { finish(true) }
        },
        failure: { err in
          if isFinished { return }
          let errorMsg = err?.localizedDescription ?? "Unknown"

          triggerStrategy3()
        })
    }

    func triggerStrategy3() {
      if isFinished { return }
      ptzManager.stopPTZ(
        success: { _ in
          finish(true)
        },
        failure: { _ in
          finish(true)
        })
    }
  }

  // MARK: - Private: Perform Add Collection Point
  private func performAddCollectionPoint(
    _ ptzManager: ThingSmartPTZManager,
    name: String,
    completion: @escaping (PtzResponse) -> Void
  ) {

    guard ptzManager.couldOperateCollectionPoint() else {
      print("❌ Cannot operate collection point at this time")
      completion(PtzResponse(success: false, message: "Cannot operate collection point"))
      return
    }

    // add collection point
    ptzManager.addCollectionPoint(withName: name) {
      print("✅ Successfully added collection point: '\(name)'")
      completion(PtzResponse(success: true, message: "Collection point added successfully"))

    } failure: { error in
      let errorMsg = error?.localizedDescription ?? "Unknown error"
      print("❌ Failed to add collection point: \(errorMsg)")
      completion(PtzResponse(success: false, message: errorMsg))
    }
  }

  // MARK: - Delete Collection Points
  func deleteCollectionPoints(
    _ ptzManager: ThingSmartPTZManager?,
    models: [ThingCameraCollectionPointModel],
    completion: @escaping (PtzResponse) -> Void
  ) {

    for (index, model) in models.enumerated() {
      print("   [\(index)] pointId: \(model.pointId), mpId: \(model.mpId), name: \(model.name)")
    }

    guard let ptzManager = ptzManager else {
      completion(PtzResponse(success: false, message: "PTZ manager not initialized"))
      return
    }

    ptzManager.deleteCollectionPoints(models) {
      completion(PtzResponse(success: true, message: "Collection points deleted successfully"))

    } failure: { error in
      let errorMsg = error?.localizedDescription ?? "Unknown error"
      print("❌ [TuyaCollectionPointService] SDK delete failed: \(errorMsg)")
      completion(PtzResponse(success: false, message: errorMsg))
    }
  }

  // MARK: - Rename Collection Point
  func renameCollectionPoint(
    _ ptzManager: ThingSmartPTZManager?,
    model: ThingCameraCollectionPointModel,
    newName: String,
    completion: @escaping (PtzResponse) -> Void
  ) {
    guard let ptzManager = ptzManager else {
      completion(PtzResponse(success: false, message: "PTZ manager not initialized"))
      return
    }

    ptzManager.renameCollectionPoint(model, name: newName) {
      completion(PtzResponse(success: true, message: "Collection point renamed successfully"))

    } failure: { error in
      let errorMsg = error?.localizedDescription ?? "Unknown error"
      completion(PtzResponse(success: false, message: errorMsg))
    }
  }

  // MARK: - View Collection Point
  func viewCollectionPoint(
    _ ptzManager: ThingSmartPTZManager?,
    model: ThingCameraCollectionPointModel,
    completion: @escaping (PtzResponse) -> Void
  ) {
    guard let ptzManager = ptzManager else {
      completion(PtzResponse(success: false, message: "PTZ manager not initialized"))
      return
    }

    // Kiểm tra trạng thái cruise
    let cruiseState = ptzManager.getCurrentCruiseState()

    if cruiseState != .none {
      disableCruiseSwitchWithSDK(ptzManager, deviceId: model.devId) { [weak self] success in
        if success {
          self?.performViewCollectionPoint(ptzManager, model: model, completion: completion)
        } else {
          completion(PtzResponse(success: false, message: "Failed to disable cruise switch"))
        }
      }
    } else {
      performViewCollectionPoint(ptzManager, model: model, completion: completion)
    }
  }

  private func performViewCollectionPoint(
    _ ptzManager: ThingSmartPTZManager,
    model: ThingCameraCollectionPointModel,
    completion: @escaping (PtzResponse) -> Void
  ) {
    ptzManager.viewCollectionPoint(model) {
      completion(PtzResponse(success: true, message: "Viewing collection point"))

    } failure: { error in
      let errorMsg = error?.localizedDescription ?? "Unknown error"
      print("❌ [TuyaCollectionPointService] SDK view failed: \(errorMsg)")
      completion(PtzResponse(success: false, message: errorMsg))
    }
  }
}
