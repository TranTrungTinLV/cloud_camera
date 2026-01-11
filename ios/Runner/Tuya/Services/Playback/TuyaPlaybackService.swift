//
//  TuyaPlaybackService.swift
//  Runner
//
//  Created by Hoang Quoc Huy on 30/6/25.
//

import Foundation
import Photos
import ThingSmartCameraKit

/// Service chính quản lý tất cả logic playback
///
/// ## Timeline Synchronization Fix (2024)
/// Timeline được đồng bộ với video thông qua:
/// 1. Progress timer tính toán elapsed time chính xác từ systemStartTime
/// 2. Event "onPlaybackTick" được gửi mỗi giây với current timestamp
/// 3. Flutter nhận event và update timeline position bằng handleSetCurrentTime()
///
/// **Critical Issues Fixed:**
/// - seekToTimestamp() giờ dừng timer cũ trước khi start lại (tránh race condition)
/// - cameraDidBeginPlayback() không reset systemStartTime nếu timer đã chạy
/// - isProgressTimerRunning flag ngăn chặn double-start timer
/// - systemStartTime được set chính xác tại thời điểm start/resume/seek
///
/// **Flow:** startPlayback/seekToTimestamp → stopProgressTimer() → set systemStartTime = Date()
/// → startProgressTimer() → timer gửi events 1x/giây → Flutter update timeline
class TuyaPlaybackService: NSObject {

  // MARK: - Properties
  static let shared = TuyaPlaybackService()
  private var cameraInstances: [String: ThingSmartCameraType] = [:]
  private let cameraManager = TuyaPlaybackCameraManager()
  private let stateManager = TuyaPlaybackStateManager()
  // Callback management
  private var tempResultCallback: FlutterResult?
  private var eventSink: FlutterEventSink?
  // Progress tracking
  private var progressTimer: Timer?
  private var playbackStartTime: Int = 0  // Timestamp khi bắt đầu segment
  private var playbackZeroClock: Int = 0  // 0:00 của ngày được chọn
  private var systemStartTime: Date?  // Thời điểm hệ thống bắt đầu phát
  private var currentDeviceId: String?
  private var currentPlaybackSegments: [[String: Any]] = []  // Lưu segments hiện tại
  private var selectedDate: (year: Int, month: Int, day: Int)?  // Ngày được chọn
  private var isProgressTimerRunning: Bool = false  // Flag để tracking timer state
  private var hasReceivedFirstFrame: Bool = false  // Track first frame for loading state

  // 🆕 Retry Logic for Playback
  private var playbackRetryAttempt: Int = 0
  private let maxPlaybackRetryAttempts: Int = 3
  private var pendingPlaybackRetryWorkItem: DispatchWorkItem?

  // MARK: - Initialization
  private override init() {
    super.init()
    setupDelegates()
  }
  /// Cho phép view “giao” camera instance này vào service
  func registerCameraInstance(_ camera: ThingSmartCameraType, forDeviceId deviceId: String) {
    // nếu đã có rồi thì không thêm nữa
    if cameraInstances[deviceId] == nil {
      cameraInstances[deviceId] = camera
      camera.delegate = self
    }
  }

  /// Lấy camera đã register
  func getCameraInstance(deviceId: String) -> ThingSmartCameraType? {
    // 1) Ưu tiên lấy từ map đã được TuyaPlaybackView đăng ký
    if let cam = cameraInstances[deviceId] {
      return cam
    }

    // 2) Fallback: tạo/lấy từ CameraManager để đảm bảo luôn điều khiển đúng instance đang hiển thị
    if let cam = cameraManager.getCameraInstance(deviceId: deviceId) {
      cam.delegate = self
      cameraInstances[deviceId] = cam
      return cam
    }

    return nil
  }
  // MARK: - Public Methods

  /// Query record days for a specific month
  func queryRecordDays(deviceId: String, year: Int, month: Int, result: @escaping FlutterResult) {
    print("📅 [PlaybackService] queryRecordDays called: \(year)-\(month) for \(deviceId)")

    guard let camera = getCameraInstance(deviceId: deviceId) else {
      print("❌ [PlaybackService] Camera not found for: \(deviceId)")
      result(
        FlutterError(
          code: "CAMERA_NOT_FOUND",
          message: "Không tìm thấy camera instance cho device: \(deviceId)",
          details: nil
        ))
      return
    }

    camera.delegate = self
    tempResultCallback = result
    cameraManager.updateCameraActivity(deviceId: deviceId)

    // Add timeout protection - if delegate not called in 8 seconds, return empty list
    DispatchQueue.main.asyncAfter(deadline: .now() + 8.0) { [weak self] in
      guard let self = self else { return }
      if self.tempResultCallback != nil {
        print("⚠️ [PlaybackService] queryRecordDays timeout - returning empty list")
        self.tempResultCallback?(["dataDays": []])
        self.tempResultCallback = nil
      }
    }

    print("🔄 [PlaybackService] Calling SDK queryRecordDays...")
    camera.queryRecordDays(withYear: UInt(year), month: UInt(month))
  }

  /// Query time slices for a specific day
  func queryRecordTimeSliceByDay(
    deviceId: String, year: Int, month: Int, day: Int, result: @escaping FlutterResult
  ) {
    print("📅 [PlaybackService] queryRecordTimeSliceByDay called: \(year)-\(month)-\(day) for device: \(deviceId)")

    guard let camera = getCameraInstance(deviceId: deviceId) else {
      print("❌ [PlaybackService] Camera not found for deviceId: \(deviceId)")
      result(
        FlutterError(
          code: "CAMERA_NOT_FOUND",
          message: "Không tìm thấy camera instance cho device: \(deviceId)",
          details: nil
        ))
      return
    }

    // Lưu thông tin ngày được chọn để hỗ trợ seek
    selectedDate = (year: year, month: month, day: day)
    print("✅ [PlaybackService] selectedDate set to: \(year)-\(month)-\(day)")

    // ⭐ CRITICAL: Set callback BEFORE any query
    tempResultCallback = result
    print("✅ [PlaybackService] tempResultCallback registered (hashValue: \(ObjectIdentifier(result as AnyObject).hashValue))")

    cameraManager.updateCameraActivity(deviceId: deviceId)

    // Timeout handling với auto retry
    setupTimeoutWithRetry(camera: camera, year: year, month: month, day: day, result: result)

    // Kiểm tra connection và query
    handleTimeSliceQuery(camera: camera, year: year, month: month, day: day)
  }

  /// Start playback
  func startPlayback(
    deviceId: String, startTime: Int, endTime: Int, playTime: Int, result: @escaping FlutterResult
  ) {
    guard let camera = getCameraInstance(deviceId: deviceId) else {
      result(
        FlutterError(
          code: "CAMERA_NOT_FOUND",
          message: "Không tìm thấy camera instance cho device: \(deviceId)",
          details: nil
        ))
      return
    }

    // Reset first frame flag for new playback
    hasReceivedFirstFrame = false

    // Setup progress tracking
    currentDeviceId = deviceId
    playbackStartTime = playTime
    // 🔧 Quan trọng: zeroClock phải là mốc 0:00 của ngày đang phát (local time), không phải startTime của segment
    if let dateInfo = selectedDate {
      var calendar = Calendar.current
      calendar.timeZone = TimeZone.current
      var components = DateComponents()
      components.year = dateInfo.year
      components.month = dateInfo.month
      components.day = dateInfo.day
      components.hour = 0
      components.minute = 0
      components.second = 0
      if let dayStart = calendar.date(from: components) {
        playbackZeroClock = Int(dayStart.timeIntervalSince1970)
      } else {
        playbackZeroClock = startTime  // Fallback (giữ hành vi cũ nếu có lỗi)
      }
    } else {
      playbackZeroClock = startTime  // Fallback nếu chưa có selectedDate
    }

    cameraManager.updateCameraActivity(deviceId: deviceId)
    camera.startPlayback(playTime, startTime: startTime, stopTime: endTime)
    stateManager.updatePlaybackState(deviceId: deviceId, isPlaying: true, isPaused: false)

    // Start progress timer
    startProgressTimer()

    print(
      "🎬 [PlaybackService] Started playback: \(deviceId) from \(playTime) to \(endTime), zeroClock=\(playbackZeroClock)"
    )

    result("started")
  }

  /// Pause playback
  func pausePlayback(deviceId: String, result: @escaping FlutterResult) {
    guard let camera = getCameraInstance(deviceId: deviceId) else {
      result(
        FlutterError(
          code: "CAMERA_NOT_FOUND",
          message: "Không tìm thấy camera instance cho device: \(deviceId)",
          details: nil
        ))
      return
    }

    cameraManager.updateCameraActivity(deviceId: deviceId)
    camera.pausePlayback()
    stateManager.updatePlaybackState(deviceId: deviceId, isPaused: true)

    // Stop progress timer when paused
    stopProgressTimer()

    result("paused")
  }

  /// Resume playback
  func resumePlayback(deviceId: String, result: @escaping FlutterResult) {
    guard let camera = getCameraInstance(deviceId: deviceId) else {
      result(
        FlutterError(
          code: "CAMERA_NOT_FOUND",
          message: "Không tìm thấy camera instance cho device: \(deviceId)",
          details: nil
        ))
      return
    }

    cameraManager.updateCameraActivity(deviceId: deviceId)
    camera.resumePlayback()
    stateManager.updatePlaybackState(deviceId: deviceId, isPaused: false)

    // Restart progress timer when resumed
    startProgressTimer()

    result("resumed")
  }
  func toggleMute(deviceId: String, shouldMute: Bool, result: @escaping FlutterResult) {
    guard let camera = getCameraInstance(deviceId: deviceId) else {
      result(
        FlutterError(
          code: "CAMERA_NOT_FOUND",
          message: "Không tìm thấy camera instance cho device: \(deviceId)",
          details: nil
        ))
      return
    }

    cameraManager.updateCameraActivity(deviceId: deviceId)

    // Sử dụng enableMute:forPlayMode: theo Tuya SDK API
    // playMode: .playback cho playback video
      let resultCode = camera.enableMute(shouldMute, for: .playback)

    if resultCode == 0 {
      // Gửi event về Flutter để cập nhật UI
      sendEventToFlutter(
        "playback_mute_toggled",
        data: [
          "deviceId": deviceId,
          "isMuted": shouldMute,
        ])

      result("success")
    } else {
      result(
        FlutterError(
          code: "MUTE_FAILED",
          message: "Không thể \(shouldMute ? "tắt" : "bật") âm thanh. Error code: \(resultCode)",
          details: nil
        ))
    }
  }

  /// Stop playback
  func stopPlayback(deviceId: String, result: @escaping FlutterResult) {
    guard let camera = getCameraInstance(deviceId: deviceId) else {
      result(
        FlutterError(
          code: "CAMERA_NOT_FOUND",
          message: "Không tìm thấy camera instance cho device: \(deviceId)",
          details: nil
        ))
      return
    }

    camera.stopPlayback()
    stateManager.updatePlaybackState(deviceId: deviceId, isPlaying: false, isPaused: false)

    // Stop progress timer when stopped
    stopProgressTimer()
    currentDeviceId = nil
    hasReceivedFirstFrame = false

    // IMPORTANT: Disconnect camera sau khi stop để tránh connection leak
    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
      self.cameraManager.disconnectCamera(deviceId: deviceId)
    }

    result("stopped")
  }

  /// Set event sink for Flutter communication
  func setEventSink(_ eventSink: FlutterEventSink?) {
    self.eventSink = eventSink
    if eventSink != nil {
      // Test gửi một event để kiểm tra
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
        self.sendEvent("test_connection", data: ["status": "connected"])
      }
    } else {
      print("❌ [PlaybackService] EventSink cleared (nil)")
    }
  }

  /// Force disconnect camera và cleanup
  func forceDisconnectCamera(deviceId: String, result: @escaping FlutterResult) {

    // Stop playback trước
    stopPlayback(deviceId: deviceId) { _ in }

    // Disconnect camera
    cameraManager.disconnectCamera(deviceId: deviceId)

    // Clear current device if match
    if currentDeviceId == deviceId {
      currentDeviceId = nil
    }

    result("disconnected")
  }

  /// Cleanup tất cả connections khi cần thiết
  func cleanupAllConnections() {

    // Stop timer
    stopProgressTimer()

    // Clear current device
    currentDeviceId = nil
    hasReceivedFirstFrame = false

    // Cleanup all cameras
    cameraManager.cleanupAllCameras()

    // Clear callbacks
    tempResultCallback = nil
  }

  /// Cleanup connections khi app vào background
  func handleAppBackground() {
    // Stop all active playbacks
    if let deviceId = currentDeviceId {
      stopPlayback(deviceId: deviceId) { _ in }
    }

    // Auto cleanup sau 30 giây
    DispatchQueue.main.asyncAfter(deadline: .now() + 30.0) {
      self.cleanupAllConnections()
    }
  }

  // MARK: - Public Helper Methods for TuyaPlaybackView
  /// Thay đổi tốc độ playback (hỗ trợ x2 và x4)
  func changePlaybackSpeed(
    deviceId: String,
    speed: Int,
    result: @escaping FlutterResult
  ) {
    // 1) Lấy instance camera
    guard let camera = cameraInstances[deviceId] else {
      return result(
        FlutterError(
          code: "CAMERA_NOT_FOUND",
          message: nil,
          details: nil))
    }

    // 2) Map “2×” → rawValue 3, “4×” → rawValue 7
    let rawValue: UInt = {
      switch speed {
      case 3: return ThingSmartCameraPlayBackSpeed._20TIMES.rawValue
      case 4: return ThingSmartCameraPlayBackSpeed._40TIMES.rawValue
      default: return ThingSmartCameraPlayBackSpeed._10TIMES.rawValue
      }
    }()
    // 3) Khởi tạo enum từ rawValue
    guard let speedEnum = ThingSmartCameraPlayBackSpeed(rawValue: rawValue) else {
      return result(
        FlutterError(
          code: "INVALID_SPEED",
          message: "rawValue \(rawValue) không hợp lệ",
          details: nil))
    }

    // 4) Kiểm tra thiết bị có hỗ trợ rawValue đó không
    let supported = camera.getSupportPlaySpeedList?() ?? []
    guard supported.contains(NSNumber(value: rawValue)) else {
      return result(
        FlutterError(
          code: "UNSUPPORTED_SPEED",
          message: "Camera không hỗ trợ \(speed)x",
          details: "Supported raws: \(supported)"))
    }

    // 5) Gọi API speedPlay (không callback)
    if let sp = camera.speedPlay {
      sp(speedEnum)
      // 6) Gửi event về Flutter để update UI
      let display = "\(speed)x"
      sendEventToFlutter(
        "playback_speed_changed",
        data: [
          "deviceId": deviceId,
          "speedText": display,
        ])
      result("ok")
    } else {
      result(
        FlutterError(
          code: "NO_API",
          message: "Không tìm thấy speedPlay API",
          details: nil))
    }
  }
  /// Lấy temp result callback (để TuyaPlaybackView có thể sử dụng)
  func getTempResultCallback() -> FlutterResult? {
    return tempResultCallback
  }

  /// Clear temp result callback
  func clearTempResultCallback() {
    tempResultCallback = nil
  }

  /// Gửi event đến Flutter (public method để TuyaPlaybackView có thể gọi)
  func sendEventToFlutter(_ event: String, data: [String: Any]? = nil) {
    sendEvent(event, data: data)
  }

  /// Setup progress tracking cho playback từ view
  func setupProgressTracking(deviceId: String, startTime: Int, zeroClock: Int) {

    currentDeviceId = deviceId
    playbackStartTime = startTime
    playbackZeroClock = zeroClock
    systemStartTime = nil  // Reset system start time
    hasReceivedFirstFrame = false
  }

  /// Sync playback state từ TuyaPlaybackView khi playback thực sự bắt đầu
  func syncPlaybackStarted(deviceId: String) {
    stateManager.updatePlaybackState(deviceId: deviceId, isPlaying: true, isPaused: false)
    currentDeviceId = deviceId
  }

  /// Sync playback state khi playback dừng từ view
  func syncPlaybackStopped(deviceId: String) {
    stateManager.updatePlaybackState(deviceId: deviceId, isPlaying: false, isPaused: false)
    if currentDeviceId == deviceId {
      currentDeviceId = nil
    }
  }

  /// Download playback video from SD card
  func downloadPlaybackVideo(
    deviceId: String,
    startTime: Int,
    duration: Int,
    result: @escaping FlutterResult
  ) {
    print("📥 [PlaybackService] downloadPlaybackVideo - start: \(startTime), duration: \(duration)")

    guard let camera = getCameraInstance(deviceId: deviceId) else {
      result(
        FlutterError(
          code: "CAMERA_NOT_FOUND",
          message: "Không tìm thấy camera instance",
          details: nil
        ))
      return
    }

    // Check if device supports download
    guard let downloadSupported = camera.isSupportPlaybackDownload?(), downloadSupported else {
      result(
        FlutterError(
          code: "NOT_SUPPORTED",
          message: "Thiết bị không hỗ trợ tải video từ thẻ nhớ",
          details: nil
        ))
      return
    }

    // 🔧 CRITICAL: Find segments in download range and adjust if needed
    let endTime = startTime + duration
    let adjustedRange = findAndAdjustDownloadRange(startTime: startTime, endTime: endTime)

    if adjustedRange == nil {
      print("❌ [PlaybackService] No video data in entire range \(startTime) - \(endTime)")
      result(
        FlutterError(
          code: "NO_VIDEO_DATA",
          message:
            "Không có video trong khoảng thời gian đã chọn. Vui lòng chọn đoạn có video (màu xanh trên timeline).",
          details: nil
        ))
      return
    }

    // Use adjusted range for download
    let finalStartTime = adjustedRange!.start
    let finalDuration = adjustedRange!.duration

    // 🔧 CRITICAL FIX: Ensure playback is ACTIVE before download
    let isPlaying = stateManager.isDevicePlaying(deviceId: deviceId)
    let isPaused = stateManager.isDevicePaused(deviceId: deviceId)

    if !isPlaying || isPaused {
      // Calculate segment boundaries for playback
      let finalEndTime = finalStartTime + finalDuration

      // Start playback at the download position
      camera.startPlayback(finalStartTime, startTime: finalStartTime, stopTime: finalEndTime)
      stateManager.updatePlaybackState(deviceId: deviceId, isPlaying: true, isPaused: false)

      // Set current device and timing
      currentDeviceId = deviceId
      playbackStartTime = finalStartTime
      playbackZeroClock = finalStartTime  // Simplified for download case
      systemStartTime = Date()
      // Wait for playback to fully initialize before downloading
      DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
        self?.performDownload(
          camera: camera,
          deviceId: deviceId,
          startTime: finalStartTime,
          duration: finalDuration,
          result: result
        )
      }
    } else {
      // Playback already active, proceed with download
      performDownload(
        camera: camera,
        deviceId: deviceId,
        startTime: finalStartTime,
        duration: finalDuration,
        result: result
      )
    }
  }

  /// Perform the actual download operation
  private func performDownload(
    camera: ThingSmartCameraType,
    deviceId: String,
    startTime: Int,
    duration: Int,
    result: @escaping FlutterResult
  ) {
    // Create download range
    let timeRange = NSRange(location: startTime, length: duration)

    // Generate file path
    let documentsPath = NSSearchPathForDirectoriesInDomains(
      .documentDirectory, .userDomainMask, true)[0]
    let fileName = "playback_\(deviceId)_\(startTime)_\(duration).mp4"
    let filePath = (documentsPath as NSString).appendingPathComponent(fileName)

    // Start download (optional method in protocol)
    _ = camera.downloadPlayBackVideo?(
      with: timeRange,
      filePath: filePath,
      success: { savedPath in

        // Save to Photos library
        guard let videoPath = savedPath else {
          self.sendEvent(
            "download_completed",
            data: [
              "deviceId": deviceId,
              "filePath": "",
              "startTime": startTime,
              "duration": duration,
            ])
          result(["success": true, "filePath": ""])
          return
        }

        self.saveVideoToPhotos(videoPath: videoPath) { success, photoPath in
          if success {
            self.sendEvent(
              "download_completed",
              data: [
                "deviceId": deviceId,
                "filePath": photoPath ?? videoPath,
                "startTime": startTime,
                "duration": duration,
              ])
            result(["success": true, "filePath": photoPath ?? videoPath])
          } else {
            self.sendEvent(
              "download_completed",
              data: [
                "deviceId": deviceId,
                "filePath": videoPath,
                "startTime": startTime,
                "duration": duration,
              ])
            result(["success": true, "filePath": videoPath])
          }
        }
      },
      progress: { progress in
        self.sendEvent(
          "download_progress",
          data: [
            "deviceId": deviceId,
            "progress": progress,
          ])
      },
      failure: { error in
        let errorMsg = error?.localizedDescription ?? "Unknown error"
        self.sendEvent(
          "download_failed",
          data: [
            "deviceId": deviceId,
            "error": errorMsg,
          ])
        result(
          FlutterError(
            code: "DOWNLOAD_FAILED",
            message: "Tải video thất bại: \(errorMsg)",
            details: nil
          ))
      }
    )
  }

  /// Save video to Photos library
  private func saveVideoToPhotos(videoPath: String, completion: @escaping (Bool, String?) -> Void) {
    // Check permission first
    let status = PHPhotoLibrary.authorizationStatus()

    if #available(iOS 14, *) {
      if status == .authorized || status == .limited {
        performSaveToPhotos(videoPath: videoPath, completion: completion)
      } else if status == .notDetermined {
        // Request permission
        PHPhotoLibrary.requestAuthorization { newStatus in
          if newStatus == .authorized || newStatus == .limited {
            self.performSaveToPhotos(videoPath: videoPath, completion: completion)
          } else {
            completion(false, nil)
          }
        }
      } else {
        completion(false, nil)
      }
    } else {
      // Fallback on earlier versions
    }
  }

  private func performSaveToPhotos(videoPath: String, completion: @escaping (Bool, String?) -> Void)
  {
    let videoURL = URL(fileURLWithPath: videoPath)

    PHPhotoLibrary.shared().performChanges({
      PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: videoURL)
    }) { success, error in
      if success {
        // Clean up temporary file
        try? FileManager.default.removeItem(at: videoURL)
        completion(true, "Camera Roll")
      } else {
        print(
          completion(false, nil)
        )
      }
    }
  }

  /// Lấy danh sách tốc độ được hỗ trợ cho dynamic UI
  func getSupportedPlaybackSpeeds(deviceId: String, result: @escaping FlutterResult) {
    guard let camera = getCameraInstance(deviceId: deviceId) else {
      result(FlutterError(code: "CAMERA_NOT_FOUND", message: "Camera not found", details: nil))
      return
    }
    let supported = camera.getSupportPlaySpeedList!() ?? []
    // Map rawValues về user-friendly speeds
    var supportedSpeeds: [Int] = []
    for rawValue in supported {
      let raw = rawValue.uintValue
      switch raw {
      case ThingSmartCameraPlayBackSpeed._10TIMES.rawValue:
        supportedSpeeds.append(1)  // 1×
      case ThingSmartCameraPlayBackSpeed._20TIMES.rawValue:
        supportedSpeeds.append(3)  // 2×
      case ThingSmartCameraPlayBackSpeed._40TIMES.rawValue:
        supportedSpeeds.append(4)  // 4×
      default:
        print("⚠️ [PlaybackService] Unknown speed rawValue: \(raw)")
      }
    }
    // Luôn bao gồm 1× nếu danh sách trống
    if supportedSpeeds.isEmpty {
      supportedSpeeds = [1]
    }
    result(["supportedSpeeds": supportedSpeeds])
  }

  /// Tua video playback đến timestamp cụ thể
  func seekToTimestamp(deviceId: String, timestamp: Int, result: @escaping FlutterResult) {
    guard let camera = getCameraInstance(deviceId: deviceId) else {
      result(FlutterError(code: "CAMERA_NOT_FOUND", message: "Camera not found", details: nil))
      return
    }

    // Kiểm tra xem có segments nào không
    guard !currentPlaybackSegments.isEmpty else {

      result(
        FlutterError(
          code: "NO_SEGMENTS",
          message: "Chưa có segments nào được load",
          details: nil))
      return
    }

    // Debug: in thông tin segments hiện tại
    debugCurrentSegments()

    // Tính toán absolute timestamp
    var absoluteTimestamp = playbackZeroClock + timestamp

    // 🔧 FIX: Kiểm tra xem playbackZeroClock có đúng ngày với segments không
    if let firstSegment = currentPlaybackSegments.first {
      let firstStartTime = firstSegment["startTime"] as? Int ?? 0
      let segmentDate = Date(timeIntervalSince1970: TimeInterval(firstStartTime))
      let calendar = Calendar.current
      let segmentComponents = calendar.dateComponents([.year, .month, .day], from: segmentDate)

      if let segmentYear = segmentComponents.year,
        let segmentMonth = segmentComponents.month,
        let segmentDay = segmentComponents.day
      {

        // Tính zeroClock đúng từ segment date
        var segmentDateComponents = DateComponents()
        segmentDateComponents.year = segmentYear
        segmentDateComponents.month = segmentMonth
        segmentDateComponents.day = segmentDay
        segmentDateComponents.hour = 0
        segmentDateComponents.minute = 0
        segmentDateComponents.second = 0

        if let correctZeroClock = calendar.date(from: segmentDateComponents) {
          let expectedZeroClock = Int(correctZeroClock.timeIntervalSince1970)

          // 🔧 CRITICAL FIX: So sánh playbackZeroClock với expected zeroClock
          if playbackZeroClock != expectedZeroClock {
            // Update selectedDate và zeroClock
            updateCurrentSegments(
              currentPlaybackSegments,
              forDate: (year: segmentYear, month: segmentMonth, day: segmentDay))

            // Recalculate absoluteTimestamp với zeroClock mới
            absoluteTimestamp = playbackZeroClock + timestamp
          }
        }
      }
    }

    // Tìm segment phù hợp với timestamp
    guard let segment = findSegmentForTimestamp(absoluteTimestamp) else {
      result(
        FlutterError(
          code: "SEGMENT_NOT_FOUND",
          message: "Không có đoạn phù hợp với timestamp=\(absoluteTimestamp)",
          details: nil))
      return
    }

    let segmentStartTime = segment["startTime"] as! Int
    let segmentEndTime = segment["endTime"] as! Int

    // Tính toán thời gian phát trong segment
    let playTime: Int
    if absoluteTimestamp < segmentStartTime {

      playTime = segmentStartTime
    } else if absoluteTimestamp > segmentEndTime {
      playTime = segmentStartTime
    } else {
      playTime = absoluteTimestamp
    }

    // 🔧 FIX: Dừng timer cũ trước khi seek
    stopProgressTimer()

    // Reset first frame flag for seek operation
    hasReceivedFirstFrame = false

    // Cập nhật tracking variables
    currentDeviceId = deviceId
    playbackStartTime = playTime
    systemStartTime = Date()  // Set to current time for accurate calculation

    // Bắt đầu playback từ timestamp mới
    cameraManager.updateCameraActivity(deviceId: deviceId)
    camera.startPlayback(
      playTime,
      startTime: segmentStartTime,
      stopTime: segmentEndTime
    )

    // Cập nhật state
    stateManager.updatePlaybackState(deviceId: deviceId, isPlaying: true, isPaused: false)

    // 🔧 FIX: Restart progress timer với timing mới
    startProgressTimer()

    result("ok")
  }

  // MARK: - Private Methods

  private func setupDelegates() {
    cameraManager.setDelegate(self)
  }

  /// Find segments in download range and adjust to include all available data
  /// Returns adjusted (start, duration) or nil if no data found
  private func findAndAdjustDownloadRange(startTime: Int, endTime: Int) -> (
    start: Int, duration: Int
  )? {
    guard !currentPlaybackSegments.isEmpty else {
      return nil
    }

    var overlappingSegments: [[String: Any]] = []

    // Find all segments that overlap with the download range
    for segment in currentPlaybackSegments {
      guard let segmentStart = segment["startTime"] as? Int,
        let segmentEnd = segment["endTime"] as? Int
      else {
        continue
      }

      // Check if there's any overlap between [startTime, endTime] and [segmentStart, segmentEnd]
      let hasOverlap = !(endTime < segmentStart || startTime > segmentEnd)

      if hasOverlap {
        overlappingSegments.append(segment)
      }
    }

    // If no segments found, return nil
    if overlappingSegments.isEmpty {

      return nil
    }

    // Find the earliest start and latest end in overlapping segments
    var minStart = Int.max
    var maxEnd = Int.min

    for segment in overlappingSegments {
      if let segmentStart = segment["startTime"] as? Int,
        let segmentEnd = segment["endTime"] as? Int
      {
        minStart = min(minStart, segmentStart)
        maxEnd = max(maxEnd, segmentEnd)
      }
    }

    // Clamp to original requested range
    let adjustedStart = max(minStart, startTime)
    let adjustedEnd = min(maxEnd, endTime)
    let adjustedDuration = adjustedEnd - adjustedStart
    return (start: adjustedStart, duration: adjustedDuration)
  }

  /// Tìm segment phù hợp với timestamp
  private func findSegmentForTimestamp(_ timestamp: Int) -> [String: Any]? {
    // Tìm segment có chứa timestamp
    if let segment = currentPlaybackSegments.first(where: { segment in
      let startTime = segment["startTime"] as? Int ?? 0
      let endTime = segment["endTime"] as? Int ?? 0
      return timestamp >= startTime && timestamp <= endTime
    }) {
      return segment
    }

    // 🔧 FIX: Smart fallback logic
    // Nếu timestamp quá lớn (lớn hơn segment cuối + 1 giờ), trả về segment đầu tiên
    // Nếu timestamp quá nhỏ (nhỏ hơn segment đầu - 1 giờ), trả về segment đầu tiên
    // Ngược lại, tìm segment gần nhất

    if let firstSegment = currentPlaybackSegments.first,
      let lastSegment = currentPlaybackSegments.last
    {
      let firstStart = firstSegment["startTime"] as? Int ?? 0
      let lastEnd = lastSegment["endTime"] as? Int ?? 0

      // Nếu timestamp quá xa so với segments (có thể do zeroClock sai), fallback về segment đầu tiên
      if timestamp > lastEnd + 3600 || timestamp < firstStart - 3600 {
        return currentPlaybackSegments.first
      }

      // Tìm segment gần nhất
      return currentPlaybackSegments.last(where: { segment in
        let startTime = segment["startTime"] as? Int ?? 0
        return startTime <= timestamp
      })
    }

    return currentPlaybackSegments.first
  }

  /// Cập nhật segments hiện tại
  private func updateCurrentSegments(
    _ segments: [[String: Any]], forDate dateInfo: (year: Int, month: Int, day: Int)
  ) {
    currentPlaybackSegments = segments
    selectedDate = dateInfo

    // Tính toán zeroClock cho ngày được chọn (local midnight)
    var calendar = Calendar.current
    calendar.timeZone = TimeZone.current

    var dateComponents = DateComponents()
    dateComponents.year = dateInfo.year
    dateComponents.month = dateInfo.month
    dateComponents.day = dateInfo.day
    dateComponents.hour = 0
    dateComponents.minute = 0
    dateComponents.second = 0

    if let date = calendar.date(from: dateComponents) {
      playbackZeroClock = Int(date.timeIntervalSince1970)
    }
  }

  /// Debug method để in thông tin segments hiện tại
  private func debugCurrentSegments() {
    for (index, segment) in currentPlaybackSegments.enumerated() {
      let startTime = segment["startTime"] as? Int ?? 0
      let endTime = segment["endTime"] as? Int ?? 0
    }
  }

  /// Helper method để tìm deviceId tương ứng với camera instance
  private func getCurrentDeviceId(for camera: ThingSmartCameraType) -> String? {
    for (deviceId, cameraInstance) in cameraInstances {
      if cameraInstance === camera {
        return deviceId
      }
    }
    return nil
  }

  private func setupTimeoutWithRetry(
    camera: ThingSmartCameraType, year: Int, month: Int, day: Int, result: @escaping FlutterResult
  ) {
    DispatchQueue.main.asyncAfter(deadline: .now() + 30.0) {
      if self.tempResultCallback != nil {
        let callback = self.tempResultCallback
        self.tempResultCallback = nil

        // Lấy ngày hiện tại và so sánh với ngày đã truyền vào
        let today = Date()
        let calendar = Calendar.current
        let todayYear = calendar.component(.year, from: today)
        let todayMonth = calendar.component(.month, from: today)
        let todayDay = calendar.component(.day, from: today)

        // Kiểm tra nếu ngày yêu cầu là ngày trong tương lai so với ngày hiện tại
        if year > todayYear || (year == todayYear && month > todayMonth)
          || (year == todayYear && month == todayMonth && day > todayDay)
        {

          // Thực hiện tự động retry với ngày hôm nay nếu là ngày trong tương lai
          self.tempResultCallback = callback
          camera.queryRecordTimeSlice(
            withYear: UInt(todayYear), month: UInt(todayMonth), day: UInt(todayDay))

          // Timeout cho retry
          DispatchQueue.main.asyncAfter(deadline: .now() + 15.0) {
            if self.tempResultCallback != nil {

              self.tempResultCallback = nil
              callback?(["items": []])
            }
          }
        } else {
          callback?(["items": []])
        }
      }
    }
  }

  private func handleTimeSliceQuery(camera: ThingSmartCameraType, year: Int, month: Int, day: Int) {
    let isConnected = cameraManager.checkCameraConnection(camera)

    if !isConnected {
      camera.connect()

      DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
        let newStatus = self.cameraManager.checkCameraConnection(camera)
        camera.queryRecordTimeSlice(withYear: UInt(year), month: UInt(month), day: UInt(day))
      }
    } else {
      camera.queryRecordTimeSlice(withYear: UInt(year), month: UInt(month), day: UInt(day))
    }
  }

  private func sendEvent(_ event: String, data: [String: Any]? = nil) {
    DispatchQueue.main.async {
      var eventData: [String: Any] = ["event": event]
      if let data = data {
        eventData.merge(data) { (_, new) in new }
      }

      if let sink = self.eventSink {
        sink(eventData)
      }
    }
  }

  // MARK: - Progress Timer Methods

  private func startProgressTimer() {
    stopProgressTimer()  // Stop existing timer if any

    // Record system start time for accurate calculation
    systemStartTime = Date()
    isProgressTimerRunning = true

    progressTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
      self?.updatePlaybackProgress()
    }

  }

  private func stopProgressTimer() {
    progressTimer?.invalidate()
    progressTimer = nil
    isProgressTimerRunning = false
  }

  private func updatePlaybackProgress() {
    guard let deviceId = currentDeviceId,
      let startTime = systemStartTime
    else {
      return
    }

    // Tính toán thời gian đã trôi qua kể từ khi bắt đầu phát (tính bằng giây)
    let elapsedSystemTime = Int(Date().timeIntervalSince(startTime))

    // Tính timestamp hiện tại dựa trên thời gian bắt đầu segment + thời gian đã trôi qua
    let currentTimestamp = playbackStartTime + elapsedSystemTime

    // Gửi progress event về Flutter
    let eventData =
      [
        "timestamp": currentTimestamp,
        "zeroClock": playbackZeroClock,
        "deviceId": deviceId,
      ] as [String: Any]
    sendEvent("onPlaybackTick", data: ["eventData": eventData])
    // Update state manager
    stateManager.updatePlaybackTime(deviceId: deviceId, time: currentTimestamp)

  }
}

// MARK: - ThingSmartCameraDelegate
extension TuyaPlaybackService: ThingSmartCameraDelegate {

  func cameraDidConnected(_ camera: any ThingSmartCameraType) {
    sendEvent("camera_connected")

    // Gửi notification đến TuyaPlaybackView tương ứng
    if let deviceId = getCurrentDeviceId(for: camera) {
      NotificationCenter.default.post(
        name: Notification.Name("CameraConnected_\(deviceId)"),
        object: nil
      )
    }
  }

  func cameraDisconnected(_ camera: ThingSmartCameraType, specificErrorCode errorCode: Int) {
    sendEvent("camera_disconnected", data: ["errorCode": errorCode])
  }

  func camera(_ camera: any ThingSmartCameraType, didReceiveRecordDayQueryData days: [NSNumber]) {

    let daysArray = days.map { $0.intValue }

    DispatchQueue.main.async {
      if let callback = self.tempResultCallback {
        callback(["dataDays": daysArray])
        self.tempResultCallback = nil
      } else {
        print("⚠️ [PlaybackService] No callback to send days data")
      }
    }
  }
  private func convertTimeSlices(
    _ timeSlices: [[AnyHashable: Any]]
  ) -> [[String: Any]] {
    return timeSlices.map { timeSlice in
      var slice: [String: Any] = [:]
      if let start = timeSlice["startTime"] as? NSNumber {
        slice["startTime"] = start.intValue
      }
      if let end = timeSlice["endTime"] as? NSNumber {
        slice["endTime"] = end.intValue
      }
      slice["videoType"] = 0
      return slice
    }
  }
  func camera(
    _ camera: any ThingSmartCameraType,
    didReceiveTimeSliceQueryData timeSlices: [[AnyHashable: Any]]
  ) {
    print("📦 [PlaybackService] didReceiveTimeSliceQueryData called")
    print("   Segments count: \(timeSlices.count)")
    print("   tempResultCallback status: \(tempResultCallback != nil ? "SET ✅" : "NIL ❌")")

    let convertedTimeSlices = convertTimeSlices(timeSlices)
    if let dateInfo = selectedDate {
      updateCurrentSegments(convertedTimeSlices, forDate: dateInfo)
    } else {

      currentPlaybackSegments = convertedTimeSlices

      // Extract date from first segment timestamp
      if let firstSegment = convertedTimeSlices.first,
        let firstStartTime = firstSegment["startTime"] as? Int
      {
        let date = Date(timeIntervalSince1970: TimeInterval(firstStartTime))
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month, .day], from: date)

        if let year = components.year, let month = components.month, let day = components.day {
          let extractedDate = (year: year, month: month, day: day)
          updateCurrentSegments(convertedTimeSlices, forDate: extractedDate)

        } else {
          print("❌ [PlaybackService] Failed to extract date from segments")
        }
      } else {
        print("❌ [PlaybackService] No segments to extract date from")
      }
    }

    // ✅ FIX: Luôn gửi event về Flutter, kể cả khi không có segments
    // để Flutter có thể tắt loading indicator
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {  // Delay 0.5 giây
      self.sendEvent("onPlaybackSegments", data: ["segments": convertedTimeSlices])
      if convertedTimeSlices.isEmpty {
        print("⚠️ [PlaybackService] Sent empty segments array to Flutter (no recordings)")
      } else {
        print("📤 [PlaybackService] Sent onPlaybackSegments event with \(convertedTimeSlices.count) segments")
      }
    }
    //  Gửi notification đến TuyaPlaybackView với segments data
    if let deviceId = getCurrentDeviceId(for: camera) {
      NotificationCenter.default.post(
        name: Notification.Name("PlaybackSegments_\(deviceId)"),
        object: nil,
        userInfo: ["segments": convertedTimeSlices]
      )
    }

    //   Nếu có callback, gửi dữ liệu về Flutter
    if let callback = tempResultCallback {
      // 🔥 GỬI CÙNG LÚC QUA CALLBACK VÀ EVENTSINK
      let responseData = ["items": convertedTimeSlices]
      print("✅ [PlaybackService] Sending segments to Flutter via callback")
      callback(responseData)
      tempResultCallback = nil
      print("✅ [PlaybackService] Callback cleared after sending")
    } else {
      print("❌ [PlaybackService] No callback found to send data")
    }
  }

  func cameraDidBeginPlayback(_ camera: any ThingSmartCameraType) {

    sendEvent("playback_started")

    // Gửi notification đến TuyaPlaybackView
    if let deviceId = getCurrentDeviceId(for: camera) {
      NotificationCenter.default.post(
        name: Notification.Name("PlaybackStarted_\(deviceId)"),
        object: nil
      )
    }

    // 🔧 FIX: Chỉ start progress timer nếu nó chưa chạy
    // (Nó có thể đã được start từ startPlayback hoặc seekToTimestamp)
    if currentDeviceId != nil && !isProgressTimerRunning {

      startProgressTimer()
    }
  }

  func cameraDidPausePlayback(_ camera: any ThingSmartCameraType) {
    sendEvent("playback_paused")
  }

  func cameraDidResumePlayback(_ camera: any ThingSmartCameraType) {
    sendEvent("playback_resumed")
  }

  func cameraDidStopPlayback(_ camera: any ThingSmartCameraType) {
    sendEvent("playback_stopped")
    stopProgressTimer()
  }

  func cameraPlaybackDidFinished(_ camera: any ThingSmartCameraType) {
    sendEvent("playback_finished")
    stopProgressTimer()

    // 🔧 FIX: Không auto-jump ở iOS side, để Flutter handle auto-jump logic
    // Flutter sẽ nhận "playback_finished" event và tự quyết định có jump hay không

    // Gửi notification đến TuyaPlaybackView (nếu cần)
    if let deviceId = getCurrentDeviceId(for: camera) {
      NotificationCenter.default.post(
        name: Notification.Name("PlaybackFinished_\(deviceId)"),
        object: nil
      )
    }
  }

  func camera(
    _ camera: any ThingSmartCameraType, didOccurredErrorAtStep errStepCode: ThingCameraErrorCode,
    specificErrorCode errorCode: Int
  ) {
    print("⚠️ [PlaybackService] Error at step \(errStepCode.rawValue), code: \(errorCode)")

    // 🔧 Handle connection/playback errors with retry
    if handlePlaybackError(camera: camera, errorCode: errorCode) {
        return // Retry logic triggered, don't send error to Flutter yet
    }

    if tempResultCallback != nil {
      let callback = tempResultCallback
      tempResultCallback = nil
      callback?(
        FlutterError(
          code: "CAMERA_ERROR",
          message: "Camera error at step \(errStepCode.rawValue)",
          details: "Error code: \(errorCode)"
        ))
    }

    sendEvent(
      "playback_error",
      data: [
        "stepCode": errStepCode.rawValue,
        "errorCode": errorCode,
        "message": "lỗi",
      ])
  }

  /// 🆕 Handle playback/connection error with retry
  private func handlePlaybackError(camera: ThingSmartCameraType, errorCode: Int) -> Bool {
    let retryableErrors = [
      -3,     // Connection timeout
      -12, -13, -14, // Connection/Session closed
      -16,    // Listener interrupted
      -19,    // Connection interrupted
      -33,    // Timeout getting token
      -38,    // DTLS handshake timeout
      -39,    // Peer did not respond
      -52, -53, // TCP relay failed
      -58, -60, -62, -63, -64, // MQTT/Command failed
      -100,   // Peer terminated
      -102,   // Privacy mode
      -103,   // Data thread failed
      -105,   // Auth failed (reconnection recommended)
      -1001, -1011, -1031, // API/Call failed
      -41001  // Device not responding
    ]

    guard retryableErrors.contains(errorCode) else { return false }

    if playbackRetryAttempt < maxPlaybackRetryAttempts {
      playbackRetryAttempt += 1
      let delay = Double(playbackRetryAttempt) * 2.0 // Backoff: 2s, 4s, 6s...
      print("⚠️ [PlaybackService] Playback failed (code: \(errorCode)). Retrying in \(delay)s... (\(playbackRetryAttempt)/\(maxPlaybackRetryAttempts))")

      pendingPlaybackRetryWorkItem?.cancel()
      pendingPlaybackRetryWorkItem = DispatchWorkItem { [weak self] in
        guard let self = self, let deviceId = self.getCurrentDeviceId(for: camera) else { return }

        print("🔄 [PlaybackService] Attempting to reconnect/restart playback for \(deviceId)...")

        // 🔧 OPTIMIZATION: Disconnect everything before reconnecting
        self.stopProgressTimer()
        camera.stopPreview()
        camera.disConnect()
        self.hasReceivedFirstFrame = false

        // ⏳ Wait 1s for SDK to release session
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
          guard let self = self else { return }

          // 1. Re-initialize connection via manager
          self.cameraManager.disconnectCamera(deviceId: deviceId)  // Clean manager cache
          if let _ = self.cameraManager.getCameraInstance(deviceId: deviceId) {
            // Instance creation triggers connection in manager
            print("🔌 [PlaybackService] Re-setup camera instance for \(deviceId)")
          }

          // 2. Thông báo cho Flutter là đang reconnecting
          self.sendEvent(
            "playback_reconnecting",
            data: [
              "deviceId": deviceId,
              "retryAttempt": self.playbackRetryAttempt,
              "errorCode": errorCode,
            ])
        }
      }
      DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: pendingPlaybackRetryWorkItem!)
      return true
    }

    return false
  }

  func camera(
    _ camera: any ThingSmartCameraType, thing_didReceiveVideoFrame sampleBuffer: CMSampleBuffer,
    frameInfo: ThingSmartVideoFrameInfo
  ) {
    // 🔧 Send "first_frame_rendered" event when first frame is received
    if !hasReceivedFirstFrame {
      hasReceivedFirstFrame = true
      sendEvent("first_frame_rendered")
      debugPrint("✅ [PlaybackService] First frame rendered - sent event to Flutter")
    }
  }
}
