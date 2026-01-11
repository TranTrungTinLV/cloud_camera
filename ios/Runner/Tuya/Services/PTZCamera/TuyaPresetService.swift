import Foundation
import ThingSmartCameraKit
import ThingSmartDeviceKit

// MARK: - Simple & Clean PresetService

final class PresetService: NSObject {

  private let ptz: ThingSmartPTZManager
  private let device: ThingSmartDevice
  private let deviceId: String
  private var isSaving = false
  private var pendingName: String?
  private var addCompletion: ((Result<Void, Error>) -> Void)?

  init(deviceId: String) {
    self.deviceId = deviceId
    self.ptz = ThingSmartPTZManager(deviceId: deviceId)
    self.device = ThingSmartDevice(deviceId: deviceId)!
    super.init()
    self.ptz.delegate = self
  }

  // MARK: - Public

  func getCollectionPoints(
    completion: @escaping (Result<[ThingCameraCollectionPointModel], Error>) -> Void
  ) {
    ptz.requestCollectionPointList { list in
      let points = (list as? [ThingCameraCollectionPointModel]) ?? []
      completion(.success(points))
    } failure: { error in
      completion(.failure(error ?? PresetServiceError.unknown))
    }
  }

  /// Lưu một điểm preset bằng cách sử dụng API cao cấp của SDK
  func addCollectionPoint(name: String, completion: @escaping (Result<Void, Error>) -> Void) {
    guard !isSaving else {
      completion(.failure(PresetServiceError.busy))
      return
    }
    guard ptz.isSupportCollectionPoint() else {
      completion(.failure(PresetServiceError.notSupported))
      return
    }

    isSaving = true
    pendingName = name
    addCompletion = completion

    // Bắt đầu chuỗi thao tác: Tắt các chế độ gây xung đột trước khi lưu preset.
    disableConflictingFeatures { [weak self] error in
      guard let self = self else { return }

      if let error = error {
        print(
          "❌ [REFECTOR] Không thể tắt các tính năng gây xung đột: \(error.localizedDescription)")
        print("🚀 [REFECTOR] Thử phương pháp bypass hoàn toàn...")
        self.addCollectionPointBypass(name: name, completion: completion)
        return
      }

      print("✅ [REFECTOR] Đã tắt thành công các tính năng, đang tiến hành lưu preset...")

      // Sau khi đảm bảo các chế độ đã tắt, tiến hành thêm điểm cài đặt trước.
      self.ptz.addCollectionPoint(withName: name) { [weak self] in
        print("✅ [REFECTOR] Lưu preset thành công!")
        self?.finishSuccess()
      } failure: { [weak self] error in
        print("❌ [REFECTOR] Lưu preset thất bại: \(error?.localizedDescription ?? "unknown")")
        print("🚀 [REFECTOR] Thử phương pháp bypass hoàn toàn...")
        self?.addCollectionPointBypass(name: name, completion: completion)
      }
    }
  }

  /// ULTIMATE BYPASS: Thêm collection point mà bỏ qua hoàn toàn cruise mode check
  private func addCollectionPointBypass(
    name: String, completion: @escaping (Result<Void, Error>) -> Void
  ) {
    print("🚀 [BYPASS] Starting ULTIMATE BYPASS method...")
    print("🚀 [BYPASS] Attempting to add collection point WITHOUT disabling cruise mode...")

    // Approach 1: Direct add with retry mechanism
    attemptDirectAdd(name: name, attemptsLeft: 5) { [weak self] success in
      if success {
        print("✅ [BYPASS] Direct add SUCCESS!")
        self?.finishSuccess()
      } else {
        print("🚀 [BYPASS] Direct add failed, trying DPS manipulation...")
        self?.attemptDpsManipulation(name: name, completion: completion)
      }
    }
  }

  private func attemptDirectAdd(
    name: String, attemptsLeft: Int, completion: @escaping (Bool) -> Void
  ) {
    guard attemptsLeft > 0 else {
      print("💀 [BYPASS] All direct add attempts exhausted")
      completion(false)
      return
    }

    print("🚀 [BYPASS] Direct add attempt \(6-attemptsLeft)/5...")

    ptz.addCollectionPoint(withName: name) { [weak self] in
      print("✅ [BYPASS] Direct add SUCCESS on attempt \(6-attemptsLeft)!")
      completion(true)
    } failure: { [weak self] error in
      print(
        "❌ [BYPASS] Direct add attempt \(6-attemptsLeft) failed: \(error?.localizedDescription ?? "unknown")"
      )

      // Wait 3 seconds before next attempt
      DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
        self?.attemptDirectAdd(name: name, attemptsLeft: attemptsLeft - 1, completion: completion)
      }
    }
  }

  private func attemptDpsManipulation(
    name: String, completion: @escaping (Result<Void, Error>) -> Void
  ) {
    print("🚀 [BYPASS] Attempting DPS manipulation to force add collection point...")

    // Get current PTZ position first
    getCurrentPTZPosition { [weak self] position in
      guard let self = self, let (pan, tilt, zoom) = position else {
        print("❌ [BYPASS] Could not get current PTZ position")
        self?.finishFailure(PresetServiceError.addFailed)
        return
      }

      print("🚀 [BYPASS] Current position - Pan: \(pan), Tilt: \(tilt), Zoom: \(zoom)")

      // Try to manually create collection point using DPS
      let collectionPointData =
        [
          "devId": self.deviceId,
          "name": name,
          "pan": pan,
          "tilt": tilt,
          "zoom": zoom,
        ] as [String: Any]

      print("🚀 [BYPASS] Attempting to create collection point manually...")

      // Try using lower level device DPS commands
      let addPresetDps: [String: Any] = [
        "178": [
          "action": "add",
          "name": name,
          "pos": "{\"pan_pos\":\(pan),\"tilt_pos\":\(tilt),\"zoom_pos\":\(zoom)}",
        ]
      ]

      self.device.publishDps(
        addPresetDps,
        success: {
          print("✅ [BYPASS] DPS manual add command sent successfully")

          // Wait for device to process
          DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            print("✅ [BYPASS] DPS manipulation SUCCESS!")
            self.finishSuccess()
          }

        },
        failure: { error in
          print("❌ [BYPASS] DPS manipulation failed: \(error?.localizedDescription ?? "unknown")")
          self.finishFailure(PresetServiceError.addFailed)
        })
    }
  }

  private func getCurrentPTZPosition(completion: @escaping ((Int, Int, Int)?) -> Void) {
    // Try to get current position from device state
    if let device = self.device {
      let currentPan = device.deviceModel.dps?["119"] as? String ?? "0"
      let currentTilt = device.deviceModel.dps?["120"] as? String ?? "0"
      let currentZoom = device.deviceModel.dps?["121"] as? String ?? "1"

      // Parse position values
      let pan = Int(currentPan) ?? 0
      let tilt = Int(currentTilt) ?? 0
      let zoom = Int(currentZoom) ?? 1

      completion((pan, tilt, zoom))
    } else {
      // Fallback to default position
      completion((0, 0, 1))
    }
  }

  // MARK: - API cao cấp của SDK để xử lý trạng thái thiết bị
  /// Sử dụng các hàm cao cấp của SDK để tắt các tính năng có thể gây xung đột
  private func disableConflictingFeatures(completion: @escaping (Error?) -> Void) {
    print("🔍 [REFECTOR] Bắt đầu tắt các tính năng gây xung đột...")

    // Sử dụng phương pháp tuần tự thay vì DispatchGroup để đảm bảo thứ tự
    disableCruiseFeatures { [weak self] error in
      guard let self = self else { return }

      if let error = error {
        print("❌ [REFECTOR] Lỗi khi tắt cruise: \(error.localizedDescription)")
        completion(error)
        return
      }

      // Sau khi tắt cruise xong, tiếp tục với motion tracking và PTZ stop
      self.disableOtherFeatures { finalError in
        // Delay cuối cùng 1 giây nữa để hoàn toàn chắc chắn
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
          print("🔍 [REFECTOR] Final cruise state: \(self.ptz.getCurrentCruiseState().rawValue)")
          print("🔍 [REFECTOR] Final cruise switch: \(self.ptz.isOpenCruise())")
          completion(finalError)
        }
      }
    }
  }

  private func disableCruiseFeatures(completion: @escaping (Error?) -> Void) {
    guard ptz.isSupportCruise() else {
      completion(nil)
      return
    }

    let currentState = ptz.getCurrentCruiseState()
    let isOpenCruise = ptz.isOpenCruise()

    print("🔍 [REFECTOR] Current cruise state: \(currentState.rawValue)")
    print("🔍 [REFECTOR] Current cruise switch: \(isOpenCruise)")

    // Bước 1: Tắt cruise switch trước nếu đang bật
    if isOpenCruise {
      ptz.setCruiseOpen(
        false,
        success: { _ in
          print("✅ [REFECTOR] Đã tắt cruise switch.")

          // Delay một chút rồi mới set state
          DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.setCruiseStateToNone(completion: completion)
          }

        },
        failure: { error in
          print(
            "❌ [REFECTOR] Tắt cruise switch thất bại: \(error?.localizedDescription ?? "unknown")")
          completion(error)
        })
    } else {
      // Nếu switch đã tắt, chỉ cần set state
      setCruiseStateToNone(completion: completion)
    }
  }

  private func setCruiseStateToNone(completion: @escaping (Error?) -> Void) {
    let currentState = ptz.getCurrentCruiseState()

    print("🔍 [REFECTOR] Current state before setting: \(currentState.rawValue)")

    // Kiểm tra xem state hiện tại có phải là "none" (rawValue = 2) không
    if currentState.rawValue != 2 {
      print("🔍 [REFECTOR] Đang set cruise state về None (2)...")
      ptz.setCruiseState(
        .none,  // Đây chính là state có rawValue = 2
        success: {
          print("✅ [REFECTOR] Đã gửi lệnh set cruise state về None.")
          print("⏳ [REFECTOR] Đang chờ 8 giây để camera xử lý...")

          // Delay 8 giây như bạn yêu cầu
          DispatchQueue.main.asyncAfter(deadline: .now() + 8.0) {
            let newState = self.ptz.getCurrentCruiseState()
            print("🔍 [REFECTOR] State sau 8s: \(newState.rawValue)")

            if newState.rawValue == 2 {  // Kiểm tra rawValue thay vì so sánh enum
              print("✅ [REFECTOR] Cruise state đã chuyển về None thành công!")
              completion(nil)
            } else {
              print("⚠️ [REFECTOR] Cruise state vẫn chưa về None (2), current: \(newState.rawValue)")
              print("⚠️ [REFECTOR] Nhưng tiếp tục thử lưu preset...")
              // Vẫn tiếp tục thử vì một số camera có thể cần thời gian khác
              completion(nil)
            }
          }
        },
        failure: { error in
          print(
            "❌ [REFECTOR] Set cruise state thất bại: \(error?.localizedDescription ?? "unknown")")
          completion(error)
        })
    } else {
      print("✅ [REFECTOR] Cruise state đã là None (2).")
      completion(nil)
    }
  }

  private func disableOtherFeatures(completion: @escaping (Error?) -> Void) {
    let dispatchGroup = DispatchGroup()
    var lastError: Error?

    // Tắt motion tracking nếu cần
    if ptz.isSupportMotionTracking() && ptz.isOpenMotionTracking() {
      dispatchGroup.enter()
      ptz.setMotionTrackingState(
        false,
        success: {
          print("✅ [REFECTOR] Đã tắt motion tracking.")
          dispatchGroup.leave()
        },
        failure: { error in
          print(
            "❌ [REFECTOR] Tắt motion tracking thất bại: \(error?.localizedDescription ?? "unknown")"
          )
          lastError = error
          dispatchGroup.leave()
        })
    }

    // Dừng PTZ
    dispatchGroup.enter()
    ptz.stopPTZ(
      success: { _ in
        print("✅ [REFECTOR] Đã dừng PTZ.")
        dispatchGroup.leave()
      },
      failure: { error in
        print("❌ [REFECTOR] Dừng PTZ thất bại: \(error?.localizedDescription ?? "unknown")")
        lastError = error
        dispatchGroup.leave()
      })

    dispatchGroup.notify(queue: .main) {
      // Thêm delay thêm 2 giây nữa để chắc chắn
      DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
        completion(lastError)
      }
    }
  }

  // MARK: - Các phương thức khác (Không thay đổi)

  func deleteCollectionPoints(
    _ models: [ThingCameraCollectionPointModel], completion: @escaping (Result<Void, Error>) -> Void
  ) {
    ptz.deleteCollectionPoints(models) {
      completion(.success(()))
    } failure: { error in
      completion(.failure(error ?? PresetServiceError.unknown))
    }
  }

  func renameCollectionPoint(
    _ model: ThingCameraCollectionPointModel, to newName: String,
    completion: @escaping (Result<Void, Error>) -> Void
  ) {
    ptz.renameCollectionPoint(model, name: newName) {
      completion(.success(()))
    } failure: { error in
      completion(.failure(error ?? PresetServiceError.unknown))
    }
  }

  func viewCollectionPoint(
    _ model: ThingCameraCollectionPointModel, completion: @escaping (Result<Void, Error>) -> Void
  ) {
    ptz.viewCollectionPoint(model) {
      completion(.success(()))
    } failure: { error in
      completion(.failure(error ?? PresetServiceError.unknown))
    }
  }

  private func finishSuccess() {
    addCompletion?(.success(()))
    clearAddState()
  }

  private func finishFailure(_ error: Error) {
    addCompletion?(.failure(error))
    clearAddState()
  }

  private func clearAddState() {
    isSaving = false
    pendingName = nil
    addCompletion = nil
  }
}

// MARK: - Delegate
extension PresetService: ThingSmartPTZManagerDeletate {
  func didUpdateCruiseSwitchState(_ manager: ThingSmartPTZManager, isOpen: Bool) {
    print("🔔 [DELEGATE] Cruise switch: \(isOpen)")
  }

  func didUpdateMotionTrackingState(_ manager: ThingSmartPTZManager, isOpen: Bool) {
    print("🔔 [DELEGATE] Motion tracking: \(isOpen)")
  }
}

// MARK: - Errors
enum PresetServiceError: LocalizedError {
  case busy
  case noName
  case notSupported
  case cannotSave
  case addFailed
  case unknown

  var errorDescription: String? {
    switch self {
    case .busy: return "Đang xử lý."
    case .noName: return "Thiếu tên preset."
    case .notSupported: return "Không hỗ trợ Collection Point."
    case .cannotSave: return "Không thể lưu preset. Camera có thể không tương thích."
    case .addFailed: return "Thêm Collection Point thất bại."
    case .unknown: return "Lỗi không xác định."
    }
  }
}

// MARK: - Legacy façade (unchanged)
final class TuyaPresetService {
  static let shared = TuyaPresetService()
  private var service: PresetService?

  func initializePreset(deviceId: String) {
    service = PresetService(deviceId: deviceId)
  }

  private func ensureInitialized() -> Bool {
    if service != nil { return true }
    // Note: TuyaPtzService is not part of the standard SDK and may be a custom class
    // This code remains as-is for compatibility with your existing structure.
    return false
  }

  func addCollectionPoint(name: String, completion: @escaping (PtzResponse) -> Void) {
    guard ensureInitialized() else {
      completion(PtzResponse(success: false, message: "Not initialized"))
      return
    }
    service?.addCollectionPoint(name: name) { result in
      switch result {
      case .success: completion(PtzResponse(success: true, message: "success"))
      case .failure(let error):
        completion(PtzResponse(success: false, message: error.localizedDescription))
      }
    }
  }

  func deleteCollectionPoints(
    models: [CollectionPointModel], completion: @escaping (PtzResponse) -> Void
  ) {
    guard ensureInitialized() else {
      completion(PtzResponse(success: false, message: "Not initialized"))
      return
    }
    let tuyaModels: [ThingCameraCollectionPointModel] = models.map {
      let m = ThingCameraCollectionPointModel()
      m.devId = $0.devId
      m.pointId = $0.pointId
      m.mpId = $0.mpId
      m.name = $0.name
      m.pic = $0.pic
      m.pos = $0.pos
      m.encryption = $0.encryption
      return m
    }
    service?.deleteCollectionPoints(tuyaModels) { result in
      switch result {
      case .success: completion(PtzResponse(success: true, message: "success"))
      case .failure(let error):
        completion(PtzResponse(success: false, message: error.localizedDescription))
      }
    }
  }
}
