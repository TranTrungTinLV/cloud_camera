import AVFoundation
import AudioToolbox
import Foundation
import Photos
import ThingSmartCameraKit

class TuyaVideoControlService {

  // MARK: - Properties
  private var recordingStates: [String: Bool] = [:]
  private var recordingPaths: [String: String] = [:]  // Lưu đường dẫn file recording cho mỗi device
  private var recordingStartTimes: [String: TimeInterval] = [:] // Lưu thời gian bắt đầu ghi hình
  private var talkStates: [String: Bool] = [:]
  private var muteStates: [String: Bool] = [:]

  // 🔇 Cache để giảm log spam
  private var missingDpCache: Set<String> = []  // Cache các DP không tồn tại
  private var lastBitrateLog: [String: (bitrate: Double, timestamp: Date)] = [:]  // Cache bitrate logs

  // MARK: - Audio/Mute Control

  /// Bật/tắt âm thanh theo Tuya enableMute API
  func toggleMute(deviceId: String, isMuted: Bool, completion: @escaping (Bool, String?) -> Void) {
    guard let camera = getCameraInstance(for: deviceId) else {
      completion(false, "Camera instance không tồn tại cho device: \(deviceId)")
      return
    }
    // Lưu trạng thái mute
    muteStates[deviceId] = isMuted

    // Gọi API Tuya enableMute với forPlayMode
    let result = camera.enableMute(isMuted, for: .preview)

    if result == 0 {
      completion(true, nil)
    } else {
      completion(false, "Không thể \(isMuted ? "tắt" : "bật") âm thanh. Error code: \(result)")
    }
  }

  // MARK: - Video Quality Control

  /// Đặt chất lượng video theo Tuya setDefinition API
  func setVideoQuality(
    deviceId: String,
    quality: Int,
    completion: @escaping (Bool, Int, String?) -> Void
  ) {
    guard let camera = getCameraInstance(for: deviceId) else {
      completion(false, 0, "Không tìm thấy camera cho deviceId: \(deviceId)")
      return
    }

    print("🎥 setVideoQuality called with quality: \(quality)")

    let definition: ThingSmartCameraDefinition
    switch quality {
    case 2:
      definition = .standard
    case 4:
      definition = .high
    case 8:
      definition = .super
    case 16:
      definition = .sSuper
    default:
      definition = .standard
    }

    let resultCode = camera.setDefinition(definition)

    if resultCode == 0 {
      completion(true, quality, nil)
    } else {
      completion(false, quality, "Đổi chất lượng thất bại (error code: \(resultCode))")
    }
  }  // MARK: set private mode
  func setPrivateMode(
    deviceId: String, isPrivate: Bool, completion: @escaping (Bool, String?) -> Void
  ) {
    guard let device = ThingSmartDevice(deviceId: deviceId) else {
      let errMsg = "Không tìm thấy thiết bị với deviceId: \(deviceId)"
      completion(false, errMsg)
      return
    }
    // 3. Định nghĩa điểm dữ liệu cho chế độ riêng tư
    let dpId = "105"  // DP 105 cho basic_private
    let dpValue: [String: Any] = [dpId: isPrivate]

    device.publishDps(
      dpValue,
      success: {
        completion(true, nil)
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Không thể đặt chế độ riêng tư"
        completion(false, message)
      })
  }
  // MARK: - Screenshot

  /// Chụp ảnh màn hình theo Tuya snapShoot API
  func takeScreenshot(deviceId: String, completion: @escaping (Bool, String?, String?) -> Void) {
    guard let camera = getCameraInstance(for: deviceId) else {
      completion(false, nil, "Camera instance không tồn tại cho device: \(deviceId)")
      return
    }

    // Tạo đường dẫn file an toàn
    do {
      let documentsURL = try FileManager.default.url(
        for: .documentDirectory,
        in: .userDomainMask,
        appropriateFor: nil,
        create: true)
      let timestamp = Int(Date().timeIntervalSince1970)
      let fileName = "screenshot_\(timestamp).jpg"
      let fileURL = documentsURL.appendingPathComponent(fileName)

      // Gọi API Tuya snapShoot với error handling
      DispatchQueue.main.async {
        guard let image = camera.snapShoot() else {
          completion(false, nil, "Không thể chụp ảnh từ camera - snapShoot failed")
          return
        }
        // Hiệu ứng flash màn hình
        self.flashScreenEffect()

        // Phát âm thanh chụp ảnh
        AudioServicesPlaySystemSound(1108)
        // Convert và lưu ảnh
        guard let data = image.jpegData(compressionQuality: 0.8) else {
          print("ĐÃ chụp ảnh")
          completion(false, nil, "Không thể chuyển đổi ảnh thành JPEG")
          return
        }
        do {
          try data.write(to: fileURL)
          completion(true, fileURL.path, nil)
        } catch {
          completion(false, nil, "Không thể lưu ảnh: \(error.localizedDescription)")
        }
      }

    } catch {
      completion(false, nil, "Không thể tạo thư mục lưu ảnh: \(error.localizedDescription)")
    }
  }

  // MARK: - Recording Control

  /// Bắt đầu ghi hình theo Tuya startRecord API - cải thiện
  func startRecording(deviceId: String, completion: @escaping (Bool, String?) -> Void) {

    guard let camera = getCameraInstance(for: deviceId) else {
      completion(false, "Camera instance không tồn tại cho device: \(deviceId)")
      return
    }

    // Kiểm tra trạng thái ghi hình
    if recordingStates[deviceId] == true {
      completion(false, "Thiết bị đang ghi hình")
      return
    }

    // Tạo đường dẫn file ghi hình an toàn
    do {
      let documentsURL = try FileManager.default.url(
        for: .documentDirectory,
        in: .userDomainMask,
        appropriateFor: nil,
        create: true)
      let timestamp = Int(Date().timeIntervalSince1970)
      let fileName = "recording_\(timestamp).mp4"
      let fileURL = documentsURL.appendingPathComponent(fileName)
      let filePath = fileURL.path

      // Gọi API Tuya startRecord với filePath
      let result = camera.startRecord!(withFilePath: filePath)

      if result == 0 {
        // Lưu trạng thái và đường dẫn
        recordingStates[deviceId] = true
        recordingPaths[deviceId] = filePath
        recordingStartTimes[deviceId] = Date().timeIntervalSince1970
        completion(true, nil)
      } else {
        completion(false, "Không thể bắt đầu ghi hình. Error code: \(result)")
      }
    } catch {
      completion(false, "Không thể tạo đường dẫn file: \(error.localizedDescription)")
    }
  }
  private func saveVideoToPhotoLibrary(
    _ filePath: String, completion: @escaping (Bool, String?) -> Void
  ) {
    // Kiểm tra quyền truy cập Photos
    let status = PHPhotoLibrary.authorizationStatus()

    if status == .authorized {
      performSaveToPhotoLibrary(filePath, completion: completion)
    } else if status == .notDetermined {
      PHPhotoLibrary.requestAuthorization { newStatus in
        DispatchQueue.main.async {
          if newStatus == .authorized {
            self.performSaveToPhotoLibrary(filePath, completion: completion)
          } else {
            completion(false, "Không có quyền truy cập Photos Library")
          }
        }
      }
    } else {
      completion(false, "Không có quyền truy cập Photos Library")
    }
  }

  private func performSaveToPhotoLibrary(
    _ filePath: String, completion: @escaping (Bool, String?) -> Void
  ) {
    let fileURL = URL(fileURLWithPath: filePath)

    // Kiểm tra file tồn tại
    guard FileManager.default.fileExists(atPath: filePath) else {
      completion(false, "File không tồn tại")
      return
    }

    PHPhotoLibrary.shared().performChanges({
      PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: fileURL)
    }) { success, error in
      DispatchQueue.main.async {
        if success {
          completion(true, nil)
        } else {

          completion(false, error?.localizedDescription ?? "Không thể lưu video vào Photos Library")
        }
      }
    }
  }

  // Cập nhật function stopRecording
  func stopRecording(deviceId: String, completion: @escaping (Bool, String?, String?) -> Void) {
    guard let camera = getCameraInstance(for: deviceId) else {
      completion(false, nil, "Camera instance không tồn tại cho device: \(deviceId)")
      return
    }
    // Kiểm tra trạng thái ghi hình
    guard recordingStates[deviceId] == true else {
      completion(false, nil, "Thiết bị không đang ghi hình")
      return
    }
    // Gọi API Tuya để dừng ghi hình
    let result = camera.stopRecord()
    // Reset trạng thái
    recordingStates[deviceId] = false

    if result == 0 {
      // Lấy đường dẫn file đã lưu trước đó
      let recordingPath = recordingPaths[deviceId]
      recordingPaths.removeValue(forKey: deviceId)
      recordingStartTimes.removeValue(forKey: deviceId)

      if let filePath = recordingPath {
        // Kiểm tra file có tồn tại thực tế không
        let fileManager = FileManager.default
        if fileManager.fileExists(atPath: filePath) {
          do {
            let attributes = try fileManager.attributesOfItem(atPath: filePath)
            let fileSize = attributes[FileAttributeKey.size] as? Int64 ?? 0
            if fileSize > 0 {
              // ✨ THÊM PHẦN LƯU VÀO PHOTOS LIBRARY
              saveVideoToPhotoLibrary(filePath) { [weak self] saveSuccess, saveError in
                if saveSuccess {

                  completion(
                    true, filePath,
                    "Video đã ghi xong nhưng không lưu được vào Photos Library: \(saveError ?? "Unknown error")"
                  )
                }
              }
            } else {
              completion(true, filePath, "File recording có kích thước 0 bytes")
            }
          } catch {
            completion(true, filePath, "Không thể kiểm tra thông tin file")
          }
        } else {
          completion(false, nil, "File recording không được tạo")
        }
      } else {
        completion(false, nil, "Không có đường dẫn file recording")
      }
    } else {
      recordingPaths.removeValue(forKey: deviceId)
      completion(false, nil, "Không thể dừng ghi hình. Error code: \(result)")
    }
  }

  // MARK: - Audio Talk Control

  /// Bắt đầu đàm thoại âm thanh
  func startAudioTalk(deviceId: String, completion: @escaping (Bool, String?) -> Void) {
    guard let camera = getCameraInstance(for: deviceId) else {
      completion(false, "Camera instance không tồn tại cho device: \(deviceId)")
      return
    }

    // Kiểm tra trạng thái talk
    if talkStates[deviceId] == true {
      completion(false, "Đàm thoại đã được bật")
      return
    }

    // Kiểm tra quyền microphone
    checkMicrophonePermission { [weak self] hasPermission in
      if hasPermission {
        // Gọi API Tuya để bắt đầu audio talk
        let result = camera.startAudioTalk()
        print("Vào đâyyyyy:::")
          print("result::: \(result)")
        if result == 0 {
          self?.talkStates[deviceId] = true
          completion(true, nil)
        } else {
          completion(false, "Không thể bắt đầu đàm thoại. Error code: \(result)")
        }
      } else {
        completion(false, "Không có quyền truy cập microphone")
      }
    }
  }

  /// Gửi một hoặc nhiều lệnh DP đến thiết bị.
  /// - Parameters:
  ///   - deviceId: ID của thiết bị.
  ///   - dps: Một dictionary chứa các DP và giá trị tương ứng, ví dụ: ["1": true, "102": "auto"].
  ///   - completion: Closure được gọi khi hoàn tất.
  ///     - Bool: `true` nếu thành công.
  ///     - String?: Thông báo lỗi nếu thất bại.
  func setDpsJson(
    deviceId: String, dps: [String: Any], completion: @escaping (Bool, String?) -> Void
  ) {
    // 1. Khởi tạo thiết bị
    guard let device = ThingSmartDevice(deviceId: deviceId) else {
      completion(false, "Không tìm thấy thiết bị với deviceId: \(deviceId)")
      return
    }

    // 2. send
    device.publishDps(
      dps,
      success: {
        print("✅ set dps success: \(dps)")
        completion(true, nil)
      },
      failure: { error in
        let errorMessage = error?.localizedDescription ?? "Lỗi không xác định"
        print("❌ Gửi lệnh thất bại: \(errorMessage)")
        completion(false, errorMessage)
      })
  }
  // MARK: getDpJsonValue - Get current DP value from device
  /// Lấy giá trị hiện tại của một DP từ thiết bị Tuya
  /// - Parameters:
  ///   - deviceId: ID của thiết bị
  ///   - dpCode: Mã DP cần lấy giá trị
  ///   - completion: Closure được gọi khi hoàn tất.
  ///     - String?: Giá trị DP dưới dạng chuỗi nếu thành công, `nil` nếu không tìm thấy
  ///     - String?: Thông báo lỗi nếu có lỗi
  func getDpJsonValue(
    deviceId: String, dpCode: String, completion: @escaping (String?, String?) -> Void
  ) {
    // 1. Tạo device instance từ deviceId
    guard let device = ThingSmartDevice(deviceId: deviceId) else {
      print("Lỗi: Không thể tạo ThingSmartDevice cho deviceId: \(deviceId)")
      completion(nil, "Không thể tạo device instance cho deviceId: \(deviceId)")
      return
    }

    // 2. Lấy dps hiện tại từ device
    guard let dps = device.deviceModel.dps else {
      print("Lỗi: Device không có dps data")
      completion(nil, "Device không có dps data")
      return
    }

    // 3. Tìm giá trị DP theo dpCode
    if let dpValue = dps[dpCode] {
      // 4. Chuyển đổi giá trị thành String để trả về
      let stringValue: String
      if let stringVal = dpValue as? String {
        stringValue = stringVal
      } else if let boolVal = dpValue as? Bool {
        stringValue = boolVal ? "true" : "false"
      } else if let intVal = dpValue as? Int {
        stringValue = String(intVal)
      } else if let doubleVal = dpValue as? Double {
        stringValue = String(doubleVal)
      } else {
        // Cho các kiểu dữ liệu khác, sử dụng description
        stringValue = String(describing: dpValue)
      }

      print("✅ get DP \(dpCode) with value: \(stringValue)")
      completion(stringValue, nil)
    } else {
      // ✅ CHỈ log lần đầu tiên, sau đó cache để tránh spam
      let cacheKey = "\(deviceId)_\(dpCode)"
      if !missingDpCache.contains(cacheKey) {
        print("⚠️ Không tìm thấy DP \(dpCode) trong device dps")
        missingDpCache.insert(cacheKey)
      }
      completion(nil, "Không tìm thấy DP \(dpCode)")
    }
  }
  /// Dừng đàm thoại âm thanh
  func stopAudioTalk(deviceId: String, completion: @escaping (Bool, String?) -> Void) {
    guard let camera = getCameraInstance(for: deviceId) else {
      completion(false, "Camera instance không tồn tại cho device: \(deviceId)")
      return
    }

    // Kiểm tra trạng thái talk
    if talkStates[deviceId] != true {
      completion(false, "Đàm thoại chưa được bật")
      return
    }

    // Gọi API Tuya để dừng audio talk
    let result = camera.stopAudioTalk()

    if result == 0 {
      talkStates[deviceId] = false
      completion(true, nil)
    } else {
      completion(false, "Không thể dừng đàm thoại. Error code: \(result)")
    }
  }

  // MARK: - Video Bitrate

  /// Lấy bitrate hiện tại của video stream
  func getVideoBitRateKBPS(deviceId: String, completion: @escaping (Double?, String?) -> Void) {
    guard let camera = getCameraInstance(for: deviceId) else {
      completion(nil, "Camera instance không tồn tại cho device: \(deviceId)")
      return
    }

    // Gọi API Tuya để lấy bitrate
    if let bitrate = camera.getVideoBitRateKBPS?() {
      // ✅ CHỈ log nếu bitrate thay đổi > 5 Kbps HOẶC đã qua 30 giây
      let shouldLog: Bool
      if let last = lastBitrateLog[deviceId] {
        let bitrateChanged = abs(bitrate - last.bitrate) > 5.0
        let timePassed = Date().timeIntervalSince(last.timestamp) > 30
        shouldLog = bitrateChanged || timePassed
      } else {
        shouldLog = true
      }

      if shouldLog {
//        print("📊 Video bitrate cho device \(deviceId): \(bitrate) Kbps")
        lastBitrateLog[deviceId] = (bitrate, Date())
      }

      completion(bitrate, nil)
    } else {
      completion(nil, "Không thể lấy bitrate từ camera")
    }
  }

  // MARK: - Private Helper Methods

  /// Lấy camera instance cho device ID
  private func getCameraInstance(for deviceId: String) -> ThingSmartCameraType? {
    // Sử dụng camera instance từ TuyaCameraPlugin nếu có (Single View)
    if let sharedCamera = TuyaCameraPlugin.sharedCamera,
      let currentDeviceId = TuyaCameraPlugin.deviceId,
      currentDeviceId == deviceId
    {
      return sharedCamera
    }

    // ✅ Check Multi-Camera Manager (Multi View)
//    if let multiCameraInstance = TuyaMultiCameraService.shared.getCamera(for: deviceId),
//       let camera = multiCameraInstance.camera {
//        return camera
//    }

    // Nếu không có shared camera, tạo mới
    guard let device = ThingSmartDevice(deviceId: deviceId) else {
      return nil
    }

    let p2pType = (device.deviceModel.skills?["p2pType"] as? NSNumber)?.intValue ?? 0

    return ThingSmartCameraFactory.camera(
      withP2PType: p2pType,
      deviceId: deviceId,
      delegate: nil
    )
  }
  //MARK: Hàm bổ sung: hiệu ứng flash màn hình
  private func flashScreenEffect() {
    guard let window = UIApplication.shared.keyWindow else { return }
    let flashView = UIView(frame: window.bounds)
    flashView.backgroundColor = UIColor.white
    flashView.alpha = 0.0
    window.addSubview(flashView)

    UIView.animate(
      withDuration: 0.1,
      animations: {
        flashView.alpha = 1.0
      }
    ) { _ in
      UIView.animate(
        withDuration: 0.2,
        animations: {
          flashView.alpha = 0.0
        },
        completion: { _ in
          flashView.removeFromSuperview()
        })
    }
  }
  /// Kiểm tra quyền microphone
  private func checkMicrophonePermission(completion: @escaping (Bool) -> Void) {
    switch AVAudioSession.sharedInstance().recordPermission {
    case .granted:
      completion(true)
    case .denied:
      completion(false)
    case .undetermined:
      AVAudioSession.sharedInstance().requestRecordPermission { granted in
        DispatchQueue.main.async {
          completion(granted)
        }
      }
    @unknown default:
      completion(false)
    }
  }

  // MARK: - State Management

  /// Lấy trạng thái hiện tại của thiết bị
  func getCurrentState(for deviceId: String) -> [String: Any] {
    return [
      "isVoiceOn": !(muteStates[deviceId] ?? false),
      "isRecording": recordingStates[deviceId] ?? false,
      "isTalkOn": talkStates[deviceId] ?? false,
      "recordingStartTime": recordingStartTimes[deviceId] ?? 0,
    ]
  }

  /// Reset trạng thái cho thiết bị
  func resetStates(for deviceId: String) {
    recordingStates.removeValue(forKey: deviceId)
    recordingPaths.removeValue(forKey: deviceId)
    recordingStartTimes.removeValue(forKey: deviceId)
    talkStates.removeValue(forKey: deviceId)
    muteStates.removeValue(forKey: deviceId)
  }
}
