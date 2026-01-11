//
//  TuyaCloudPlaybackService.swift
//  Runner
//
//  Created for Cloud Playback Feature
//

import CoreMedia
import Foundation
import Photos
import ThingSmartCameraKit

class TuyaCloudPlaybackService: NSObject {

  // MARK: - Singleton
  static let shared = TuyaCloudPlaybackService()

  // MARK: - Properties
  private var cloudManagers: [String: ThingSmartCloudManager] = [:]
  private var eventSink: FlutterEventSink?
  private var tempResultCallback: FlutterResult?

  // Progress tracking
  private var progressTimer: Timer?
  private var currentDeviceId: String?
  private var playbackStartTime: Int = 0
  private var playbackZeroClock: Int = 0
  private var systemStartTime: Date?
  private var isProgressTimerRunning: Bool = false
  private var hasReceivedFirstFrame: Bool = false

  // Cloud data
  private var currentCloudDays: [ThingSmartCloudDayModel] = []
  private var currentTimePieces: [ThingSmartCloudTimePieceModel] = []
  private var currentTimeEvents: [ThingSmartCloudTimeEventModel] = []
  private var selectedCloudDay: ThingSmartCloudDayModel?

  // MARK: - Initialization
  private override init() {
    super.init()
  }

  // MARK: - Cloud Manager Management

  func getOrCreateCloudManager(deviceId: String) -> ThingSmartCloudManager? {
    if let existing = cloudManagers[deviceId] {
      return existing
    }

    guard let manager = ThingSmartCloudManager(deviceId: deviceId) else {
      print("❌ [CloudPlayback] Failed to create cloud manager for: \(deviceId)")
      return nil
    }

    manager.delegate = self
    manager.autoRender = true
    manager.timeZone = TimeZone.current
    cloudManagers[deviceId] = manager

    print("✅ [CloudPlayback] Created new cloud manager for: \(deviceId)")
    return manager
  }

  func removeCloudManager(deviceId: String) {
    if let manager = cloudManagers[deviceId] {
      manager.destroy()
      cloudManagers.removeValue(forKey: deviceId)
      print("🗑️ [CloudPlayback] Removed cloud manager for: \(deviceId)")
    }
  }

  // MARK: - Event Sink

  func setEventSink(_ eventSink: FlutterEventSink?) {
    self.eventSink = eventSink
    if eventSink != nil {
      print("✅ [CloudPlayback] EventSink connected")
    }
  }

  // MARK: - Cloud Storage Support

  func checkCloudSupport(deviceId: String, result: @escaping FlutterResult) {
    let isSupported = ThingSmartCloudManager.isSupportCloudStorage(deviceId)
    result([
      "isSupported": isSupported,
      "deviceId": deviceId,
    ])
  }

  // MARK: - Fetch Cloud State

  func fetchCloudState(deviceId: String, result: @escaping FlutterResult) {
    guard let manager = getOrCreateCloudManager(deviceId: deviceId) else {
      result(
        FlutterError(code: "MANAGER_FAILED", message: "Không thể tạo cloud manager", details: nil))
      return
    }

    manager.fetchCloudStorageStateCompletion { [weak self] state in
      let stateString = self?.cloudStateToString(state) ?? "unknown"
      result([
        "state": stateString,
        "stateCode": state.rawValue,
        "deviceId": deviceId,
      ])
    }
  }

  // MARK: - Load Cloud Data

  func loadCloudData(deviceId: String, result: @escaping FlutterResult) {
    guard let manager = getOrCreateCloudManager(deviceId: deviceId) else {
      result(
        FlutterError(code: "MANAGER_FAILED", message: "Không thể tạo cloud manager", details: nil))
      return
    }

    manager.loadCloudData { [weak self] state in
      guard let self = self else { return }

      let stateString = self.cloudStateToString(state)
      self.currentCloudDays = manager.cloudDays ?? []

      let daysData = self.currentCloudDays.map { day -> [String: Any] in
        let timestamp = self.getTimestampFromCloudDay(day)
        let (dayStart, dayEnd) = self.getDayStartEndTime(from: day)
        return [
          "sumDuration": day.sumDuration,
          "uploadDay": day.uploadDay ?? "",
          "timestamp": timestamp,
          "currentDayStart": dayStart,
          "currentDayEnd": dayEnd,
        ]
      }

      result([
        "state": stateString,
        "stateCode": state.rawValue,
        "cloudDays": daysData,
        "deviceId": deviceId,
      ])

      self.sendEvent(
        "cloud_data_loaded",
        data: [
          "state": stateString,
          "daysCount": daysData.count,
          "deviceId": deviceId,
        ])
    }
  }

  /// Get day start and end time from ThingSmartCloudDayModel
  /// Uses SDK's provided startTime and endTime if available
  private func getDayStartEndTime(from day: ThingSmartCloudDayModel) -> (Int, Int) {
    // ✅ IMPORTANT: Use SDK's provided startTime/endTime first
    // ThingSmartCloudDayModel has startTime and endTime properties
    let sdkStartTime = day.startTime
    let sdkEndTime = day.endTime

    // Debug logs
    print("🕐 [CloudPlayback] getDayStartEndTime:")
    print("   - uploadDay: \(day.uploadDay ?? "nil")")
    print("   - SDK startTime: \(sdkStartTime)")
    print("   - SDK endTime: \(sdkEndTime)")

    // If SDK provides valid times, use them
    if sdkStartTime > 0 && sdkEndTime > 0 {
      print("   ✅ Using SDK provided times")
      return (Int(sdkStartTime), Int(sdkEndTime))
    }

    // Fallback: Calculate from uploadDay string
    print("   ⚠️ SDK times invalid, calculating from uploadDay...")

    guard let uploadDay = day.uploadDay else {
      return (0, 0)
    }

    let formatter = DateFormatter()
    formatter.timeZone = TimeZone.current

    // Try different formats
    let formats = ["yyyy-MM-dd", "yyyyMMdd"]
    var dayStartDate: Date?

    for format in formats {
      formatter.dateFormat = format
      if let date = formatter.date(from: uploadDay) {
        dayStartDate = date
        break
      }
    }

    guard let startDate = dayStartDate else {
      print("   ❌ Could not parse uploadDay")
      return (0, 0)
    }

    // Get start of day (00:00:00)
    let calendar = Calendar.current
    let startOfDay = calendar.startOfDay(for: startDate)
    let dayStart = Int(startOfDay.timeIntervalSince1970)

    // Get end of day (23:59:59)
    let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!.addingTimeInterval(-1)
    let dayEnd = Int(endOfDay.timeIntervalSince1970)

    print("   ✅ Calculated times - start: \(dayStart), end: \(dayEnd)")
    return (dayStart, dayEnd)
  }

  private func getTimestampFromCloudDay(_ day: ThingSmartCloudDayModel) -> Int {
    // uploadDay format is typically "YYYY-MM-DD" or similar
    guard let uploadDay = day.uploadDay else { return 0 }

    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd"
    formatter.timeZone = TimeZone.current

    if let date = formatter.date(from: uploadDay) {
      return Int(date.timeIntervalSince1970)
    }

    // Alternative format
    formatter.dateFormat = "yyyyMMdd"
    if let date = formatter.date(from: uploadDay) {
      return Int(date.timeIntervalSince1970)
    }

    return 0
  }

  // MARK: - Reload Cloud Days

  func reloadCloudDays(deviceId: String, result: @escaping FlutterResult) {
    guard let manager = getOrCreateCloudManager(deviceId: deviceId) else {
      result(
        FlutterError(code: "MANAGER_FAILED", message: "Không thể tạo cloud manager", details: nil))
      return
    }

    manager.reLoadCloudDays { [weak self] cloudDays in
      guard let self = self else { return }

      self.currentCloudDays = cloudDays ?? []

      let daysData = self.currentCloudDays.map { day -> [String: Any] in
        let timestamp = self.getTimestampFromCloudDay(day)
        let (dayStart, dayEnd) = self.getDayStartEndTime(from: day)
        return [
          "sumDuration": day.sumDuration,
          "uploadDay": day.uploadDay ?? "",
          "timestamp": timestamp,
          "currentDayStart": dayStart,
          "currentDayEnd": dayEnd,
        ]
      }

      result([
        "cloudDays": daysData,
        "deviceId": deviceId,
      ])
    }
  }

  // MARK: - Get Timeline (Time Pieces)

  func getCloudTimeline(deviceId: String, dayTimestamp: Int, result: @escaping FlutterResult) {
    guard let manager = getOrCreateCloudManager(deviceId: deviceId) else {
      result(
        FlutterError(code: "MANAGER_FAILED", message: "Không thể tạo cloud manager", details: nil))
      return
    }

    guard let cloudDay = findCloudDay(timestamp: dayTimestamp) else {
      result(
        FlutterError(
          code: "DAY_NOT_FOUND",
          message: "Không tìm thấy ngày cloud với timestamp: \(dayTimestamp)",
          details: nil
        ))
      return
    }

    selectedCloudDay = cloudDay

    manager.timeLine(withCloudDay: cloudDay) { [weak self] timePieces in
      guard let self = self else { return }

      self.currentTimePieces = timePieces ?? []

      let piecesData = self.currentTimePieces.map { piece -> [String: Any] in
        return [
          "startTime": piece.startTime,
          "endTime": piece.endTime,
          "playTime": piece.playTime,
        ]
      }

      result([
        "timePieces": piecesData,
        "deviceId": deviceId,
      ])

      self.sendEvent(
        "cloud_timeline_loaded",
        data: [
          "piecesCount": piecesData.count,
          "deviceId": deviceId,
        ])

    } failure: { error in
      result(
        FlutterError(
          code: "TIMELINE_FAILED",
          message: error?.localizedDescription ?? "Lỗi không xác định",
          details: nil
        ))
    }
  }

  // MARK: - Get Time Events

  func getCloudTimeEvents(
    deviceId: String,
    dayTimestamp: Int,
    offset: Int,
    limit: Int,
    result: @escaping FlutterResult
  ) {
    guard let manager = getOrCreateCloudManager(deviceId: deviceId) else {
      result(
        FlutterError(code: "MANAGER_FAILED", message: "Không thể tạo cloud manager", details: nil))
      return
    }

    guard let cloudDay = findCloudDay(timestamp: dayTimestamp) else {
      result(
        FlutterError(
          code: "DAY_NOT_FOUND",
          message: "Không tìm thấy ngày cloud với timestamp: \(dayTimestamp)",
          details: nil
        ))
      return
    }

    // 🔥 Implementation matches Android: Fetch Secret Key first
    ThingSmartCloudManager.fetchSecretKey(withDevId: deviceId) { key, error in
      let encryptKey = key ?? ""
      if let err = error {
        print("⚠️ [CloudPlayback] Failed to fetch secret key: \(err.localizedDescription)")
      } else {
        print("🔑 [CloudPlayback] Got cloud secret key: \(encryptKey.prefix(5))...")
      }

      manager.timeEvents(
        withCloudDay: cloudDay,
        offset: Int32(offset),
        limit: Int32(limit),
        success: { [weak self] timeEvents in
          guard let self = self else { return }

          self.currentTimeEvents = timeEvents ?? []

          let eventsData = self.currentTimeEvents.map { event -> [String: Any] in
             // Append key to URL for EncryptedImage widget: url@key
             var snapshotUrl = event.snapshotUrl ?? ""
             if !snapshotUrl.isEmpty && !encryptKey.isEmpty {
                 snapshotUrl = "\(snapshotUrl)@\(encryptKey)"
             }

            return [
              "startTime": event.startTime,
              "endTime": event.endTime,
              "snapshotUrl": snapshotUrl,
              "describe": event.describe ?? "",
              "isEncrypted": event.isEncypt,
              "encryptionKey": encryptKey, // Keep for backward compatibility if needed
            ]
          }

          result([
            "timeEvents": eventsData,
            "deviceId": deviceId,
          ])
        },
        failure: { error in
          result(
            FlutterError(
              code: "EVENTS_FAILED",
              message: error?.localizedDescription ?? "Lỗi không xác định",
              details: nil
            ))
        }
      )
    }
  }

  // MARK: - Play Cloud Video

  func playCloudVideo(
    deviceId: String,
    startTime: Int,
    endTime: Int,
    isEvent: Bool,
    result: @escaping FlutterResult
  ) {
    guard let manager = getOrCreateCloudManager(deviceId: deviceId) else {
      result(
        FlutterError(code: "MANAGER_FAILED", message: "Không thể tạo cloud manager", details: nil))
      return
    }

    // Debug logs
    print("🎬 [CloudPlayback] Attempting to play cloud video:")
    print("   - Device: \(deviceId)")
    print("   - Start: \(startTime) (\(Date(timeIntervalSince1970: TimeInterval(startTime))))")
    print("   - End: \(endTime) (\(Date(timeIntervalSince1970: TimeInterval(endTime))))")
    print("   - Is Event: \(isEvent)")
    print("   - Manager exists: \(manager != nil)")
    print("   - Video view exists: \(manager.videoView() != nil)")

    hasReceivedFirstFrame = false
    currentDeviceId = deviceId
    playbackStartTime = startTime
    systemStartTime = Date()

    // Calculate zeroClock (midnight of the day)
    let date = Date(timeIntervalSince1970: TimeInterval(startTime))
    let calendar = Calendar.current
    let midnight = calendar.startOfDay(for: date)
    playbackZeroClock = Int(midnight.timeIntervalSince1970)

    let errCode = manager.playCloudVideo(
      withStartTime: Int(startTime),
      endTime: Int(endTime),
      isEvent: isEvent
    ) { [weak self] responseCode in
      print("🎬 [CloudPlayback] Response callback: \(responseCode)")
      if responseCode == 0 {
        self?.startProgressTimer()
        self?.sendEvent(
          "cloud_playback_response",
          data: [
            "deviceId": deviceId,
            "success": true,
          ])
      } else {
        print("❌ [CloudPlayback] Play response failed: \(responseCode)")
        self?.sendEvent(
          "cloud_playback_response",
          data: [
            "deviceId": deviceId,
            "success": false,
            "errorCode": responseCode,
          ])
      }
    } onFinished: { [weak self] finishCode in
      print("🎬 [CloudPlayback] Finished callback: \(finishCode)")
      self?.stopProgressTimer()
      self?.sendEvent(
        "cloud_playback_finished",
        data: [
          "deviceId": deviceId,
          "finishCode": finishCode,
        ])
    }

    print("🎬 [CloudPlayback] Initial error code: \(errCode)")

    if errCode == 0 {
      result(["success": true, "deviceId": deviceId])
    } else {
      result(
        FlutterError(
          code: "PLAY_FAILED",
          message: "Không thể phát video cloud. Error code: \(errCode)",
          details: nil
        ))
    }
  }

  // MARK: - Pause Cloud Video

  func pauseCloudVideo(deviceId: String, result: @escaping FlutterResult) {
    guard let manager = cloudManagers[deviceId] else {
      result(
        FlutterError(
          code: "MANAGER_NOT_FOUND",
          message: "Cloud manager không tồn tại",
          details: nil
        ))
      return
    }

    let errCode = manager.pausePlayCloudVideo()
    stopProgressTimer()

    if errCode == 0 {
      sendEvent("cloud_playback_paused", data: ["deviceId": deviceId])
      result(["success": true])
    } else {
      result(
        FlutterError(
          code: "PAUSE_FAILED",
          message: "Không thể tạm dừng. Error code: \(errCode)",
          details: nil
        ))
    }
  }

  // MARK: - Resume Cloud Video

  func resumeCloudVideo(deviceId: String, result: @escaping FlutterResult) {
    guard let manager = cloudManagers[deviceId] else {
      result(
        FlutterError(
          code: "MANAGER_NOT_FOUND",
          message: "Cloud manager không tồn tại",
          details: nil
        ))
      return
    }

    let errCode = manager.resumePlayCloudVideo()

    if errCode == 0 {
      systemStartTime = Date()
      startProgressTimer()
      sendEvent("cloud_playback_resumed", data: ["deviceId": deviceId])
      result(["success": true])
    } else {
      result(
        FlutterError(
          code: "RESUME_FAILED",
          message: "Không thể tiếp tục. Error code: \(errCode)",
          details: nil
        ))
    }
  }

  // MARK: - Stop Cloud Video

  func stopCloudVideo(deviceId: String, result: @escaping FlutterResult) {
    guard let manager = cloudManagers[deviceId] else {
      result(
        FlutterError(
          code: "MANAGER_NOT_FOUND",
          message: "Cloud manager không tồn tại",
          details: nil
        ))
      return
    }

    let errCode = manager.stopPlayCloudVideo()
    stopProgressTimer()
    currentDeviceId = nil

    if errCode == 0 {
      sendEvent("cloud_playback_stopped", data: ["deviceId": deviceId])
      result(["success": true])
    } else {
      result(
        FlutterError(
          code: "STOP_FAILED",
          message: "Không thể dừng. Error code: \(errCode)",
          details: nil
        ))
    }
  }

  // MARK: - Mute Control

  func setMute(deviceId: String, mute: Bool, result: @escaping FlutterResult) {
    guard let manager = cloudManagers[deviceId] else {
      result(
        FlutterError(
          code: "MANAGER_NOT_FOUND",
          message: "Cloud manager không tồn tại",
          details: nil
        ))
      return
    }

    manager.enableMute(mute) { [weak self] in
      self?.sendEvent(
        "cloud_mute_changed",
        data: [
          "deviceId": deviceId,
          "isMuted": mute,
        ])
      result(["success": true, "isMuted": mute])
    } failure: { error in
      result(
        FlutterError(
          code: "MUTE_FAILED",
          message: error?.localizedDescription ?? "Lỗi không xác định",
          details: nil
        ))
    }
  }

  func isMuted(deviceId: String, result: @escaping FlutterResult) {
    guard let manager = cloudManagers[deviceId] else {
      result(
        FlutterError(
          code: "MANAGER_NOT_FOUND",
          message: "Cloud manager không tồn tại",
          details: nil
        ))
      return
    }

    result(["isMuted": manager.isMuted()])
  }

  // MARK: - Recording & Snapshot

  func startRecord(deviceId: String, filePath: String?, result: @escaping FlutterResult) {
    guard let manager = cloudManagers[deviceId] else {
      result(
        FlutterError(
          code: "MANAGER_NOT_FOUND",
          message: "Cloud manager không tồn tại",
          details: nil
        ))
      return
    }

    var errCode: Int32
    if let path = filePath, !path.isEmpty {
      errCode = manager.startRecord(atPath: path)
    } else {
      errCode = manager.startRecord()
    }

    if errCode == 0 {
      sendEvent("cloud_record_started", data: ["deviceId": deviceId])
      result(["success": true])
    } else {
      result(
        FlutterError(
          code: "RECORD_START_FAILED",
          message: "Không thể bắt đầu ghi. Error code: \(errCode)",
          details: nil
        ))
    }
  }

  func stopRecord(deviceId: String, result: @escaping FlutterResult) {
    guard let manager = cloudManagers[deviceId] else {
      result(
        FlutterError(
          code: "MANAGER_NOT_FOUND",
          message: "Cloud manager không tồn tại",
          details: nil
        ))
      return
    }

    let errCode = manager.stopRecord()

    if errCode == 0 {
      sendEvent("cloud_record_stopped", data: ["deviceId": deviceId])
      result(["success": true])
    } else {
      result(
        FlutterError(
          code: "RECORD_STOP_FAILED",
          message: "Không thể dừng ghi. Error code: \(errCode)",
          details: nil
        ))
    }
  }

  func takeSnapshot(
    deviceId: String, filePath: String?, thumbnailPath: String?, result: @escaping FlutterResult
  ) {
    guard let manager = cloudManagers[deviceId] else {
      result(
        FlutterError(
          code: "MANAGER_NOT_FOUND",
          message: "Cloud manager không tồn tại",
          details: nil
        ))
      return
    }

    var image: UIImage?
    if let path = filePath, !path.isEmpty {
      image = manager.snapShoot(atPath: path, thumbnilPath: thumbnailPath)
    } else {
      image = manager.snapShoot()
    }

    if image != nil {
      sendEvent(
        "cloud_snapshot_taken",
        data: [
          "deviceId": deviceId,
          "filePath": filePath ?? "",
        ])
      result(["success": true, "filePath": filePath ?? ""])
    } else {
      result(
        FlutterError(
          code: "SNAPSHOT_FAILED",
          message: "Không thể chụp ảnh",
          details: nil
        ))
    }
  }

  // MARK: - Download Cloud Video

  func downloadCloudVideo(
    deviceId: String,
    startTime: Int,
    duration: Int,
    filePath: String,
    result: @escaping FlutterResult
  ) {
    guard let manager = cloudManagers[deviceId] else {
      result(
        FlutterError(
          code: "MANAGER_NOT_FOUND",
          message: "Cloud manager không tồn tại",
          details: nil
        ))
      return
    }

    let timeRange = NSRange(location: startTime, length: duration)

    _ = manager.downloadCloudVideo(
      with: timeRange,
      filePath: filePath
    ) { [weak self] savedPath in

      let finalPath = savedPath ?? filePath

      // Save to Photo Library
      PHPhotoLibrary.shared().performChanges({
          PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: URL(fileURLWithPath: finalPath))
      }) { success, error in
          if success {
              print("✅ [CloudPlayback] Saved video to photos: \(finalPath)")
          } else {
              print("❌ [CloudPlayback] Failed to save video to photos: \(error?.localizedDescription ?? "unknown")")
          }
      }

      self?.sendEvent(
        "cloud_download_completed",
        data: [
          "deviceId": deviceId,
          "filePath": finalPath,
        ])
      result(["success": true, "filePath": finalPath])

    } progress: { [weak self] progress in
      self?.sendEvent(
        "cloud_download_progress",
        data: [
          "deviceId": deviceId,
          "progress": progress,
        ])

    } failure: { [weak self] error in
      self?.sendEvent(
        "cloud_download_failed",
        data: [
          "deviceId": deviceId,
          "error": error?.localizedDescription ?? "Unknown",
        ])
      result(
        FlutterError(
          code: "DOWNLOAD_FAILED",
          message: error?.localizedDescription ?? "Lỗi tải video",
          details: nil
        ))
    }
  }

  func pauseDownload(deviceId: String, result: @escaping FlutterResult) {
    guard let manager = cloudManagers[deviceId] else {
      result(
        FlutterError(
          code: "MANAGER_NOT_FOUND", message: "Cloud manager không tồn tại", details: nil))
      return
    }

    let errCode = manager.pauseDownloadCloudVideo()
    result(["success": errCode == 0])
  }

  func resumeDownload(deviceId: String, result: @escaping FlutterResult) {
    guard let manager = cloudManagers[deviceId] else {
      result(
        FlutterError(
          code: "MANAGER_NOT_FOUND", message: "Cloud manager không tồn tại", details: nil))
      return
    }

    let errCode = manager.resumeDownloadCloudVideo { error in
      if let err = error {
        self.sendEvent(
          "cloud_download_resume_failed",
          data: [
            "deviceId": deviceId,
            "error": err.localizedDescription,
          ])
      }
    }
    result(["success": errCode == 0])
  }

  func cancelDownload(deviceId: String, result: @escaping FlutterResult) {
    guard let manager = cloudManagers[deviceId] else {
      result(
        FlutterError(
          code: "MANAGER_NOT_FOUND", message: "Cloud manager không tồn tại", details: nil))
      return
    }

    let errCode = manager.cancelDownloadCloudVideo()
    result(["success": errCode == 0])
  }

  // MARK: - Delete Cloud Video

  func deleteCloudVideo(
    deviceId: String,
    startTime: Int,
    duration: Int,
    result: @escaping FlutterResult
  ) {
    guard let manager = cloudManagers[deviceId] else {
      result(
        FlutterError(
          code: "MANAGER_NOT_FOUND",
          message: "Cloud manager không tồn tại",
          details: nil
        ))
      return
    }

    let timeRange = NSRange(location: startTime, length: duration)

    manager.deleteCloudVideo(with: timeRange) { [weak self] in
      self?.sendEvent(
        "cloud_video_deleted",
        data: [
          "deviceId": deviceId,
          "startTime": startTime,
          "duration": duration,
        ])
      result(["success": true])

    } failure: { error in
      result(
        FlutterError(
          code: "DELETE_FAILED",
          message: error?.localizedDescription ?? "Lỗi xóa video",
          details: nil
        ))
    }
  }

  func deleteAllDayCloudVideo(
    deviceId: String,
    startTime: Int,
    duration: Int,
    result: @escaping FlutterResult
  ) {
    guard let manager = cloudManagers[deviceId] else {
      result(
        FlutterError(
          code: "MANAGER_NOT_FOUND", message: "Cloud manager không tồn tại", details: nil))
      return
    }

    let timeRange = NSRange(location: startTime, length: duration)

    manager.deleteAllDayCloudVideo(with: timeRange) { [weak self] in
      self?.sendEvent("cloud_day_deleted", data: ["deviceId": deviceId])
      result(["success": true])
    } failure: { error in
      result(
        FlutterError(
          code: "DELETE_DAY_FAILED",
          message: error?.localizedDescription ?? "Lỗi xóa video",
          details: nil
        ))
    }
  }

  // MARK: - Playback Speed

  func setPlaybackSpeed(deviceId: String, speed: Int, result: @escaping FlutterResult) {
    guard let manager = cloudManagers[deviceId] else {
      result(
        FlutterError(
          code: "MANAGER_NOT_FOUND",
          message: "Cloud manager không tồn tại",
          details: nil
        ))
      return
    }

    let speedEnum: ThingSmartCameraPlayBackSpeed
    switch speed {
    case 2:
      speedEnum = ._20TIMES
    case 4:
      speedEnum = ._40TIMES
    default:
      speedEnum = ._10TIMES
    }

    let errCode = manager.setCloudVideoPlay(speedEnum)

    if errCode == 0 {
      sendEvent(
        "cloud_speed_changed",
        data: [
          "deviceId": deviceId,
          "speed": speed,
        ])
      result(["success": true, "speed": speed])
    } else {
      result(
        FlutterError(
          code: "SPEED_FAILED",
          message: "Không thể thay đổi tốc độ. Error code: \(errCode)",
          details: nil
        ))
    }
  }

  // MARK: - Video View

  func getVideoView(deviceId: String) -> UIView? {
    return cloudManagers[deviceId]?.videoView()
  }

  // MARK: - Video Rotation

  func setVideoDirection(
    deviceId: String, direction: Int, horizontalMirror: Bool, result: @escaping FlutterResult
  ) {
    guard let manager = cloudManagers[deviceId] else {
      result(
        FlutterError(
          code: "MANAGER_NOT_FOUND", message: "Cloud manager không tồn tại", details: nil))
      return
    }

    guard let rotateDirection = ThingSmartVideoRotateDirection(rawValue: UInt(direction)) else {
      result(
        FlutterError(code: "INVALID_DIRECTION", message: "Direction không hợp lệ", details: nil))
      return
    }

    let errCode = manager.setVideoDirection(rotateDirection, horizontalMirror: horizontalMirror)
    result(["success": errCode == 0])
  }

  // MARK: - Destroy

  func destroy(deviceId: String, result: @escaping FlutterResult) {
    stopProgressTimer()
    removeCloudManager(deviceId: deviceId)

    if currentDeviceId == deviceId {
      currentDeviceId = nil
    }

    result(["success": true])
  }

  func destroyAll() {
    stopProgressTimer()
    for (deviceId, manager) in cloudManagers {
      manager.destroy()
      print("🗑️ [CloudPlayback] Destroyed manager for: \(deviceId)")
    }
    cloudManagers.removeAll()
    currentDeviceId = nil
  }

  // MARK: - Private Helpers

  private func findCloudDay(timestamp: Int) -> ThingSmartCloudDayModel? {
    return currentCloudDays.first { day in
      let dayStart = getTimestampFromCloudDay(day)
      let dayEnd = dayStart + 86400  // 24 hours
      return timestamp >= dayStart && timestamp < dayEnd
    }
  }

  private func cloudStateToString(_ state: ThingSmartCloudState) -> String {
    switch state {
    case .noService:
      return "no_service"
    case .noData:
      return "no_data"
    case .validData:
      return "valid_data"
    case .expiredNoData:
      return "expired_no_data"
    case .expiredData:
      return "expired_data"
    case .loadFailed:
      return "load_failed"
    @unknown default:
      return "unknown"
    }
  }

  private func sendEvent(_ event: String, data: [String: Any]? = nil) {
    DispatchQueue.main.async {
      var eventData: [String: Any] = ["event": event]
      if let data = data {
        eventData.merge(data) { (_, new) in new }
      }
      self.eventSink?(eventData)
    }
  }

  // MARK: - Progress Timer

  private func startProgressTimer() {
    stopProgressTimer()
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

    let elapsedTime = Int(Date().timeIntervalSince(startTime))
    let currentTimestamp = playbackStartTime + elapsedTime

    sendEvent(
      "cloud_playback_tick",
      data: [
        "timestamp": currentTimestamp,
        "zeroClock": playbackZeroClock,
        "deviceId": deviceId,
      ])
  }
}

// MARK: - ThingSmartCloudManagerDelegate
extension TuyaCloudPlaybackService: ThingSmartCloudManagerDelegate {

  func cloudManager(
    _ cloudManager: ThingSmartCloudManager, didReceivedFrame frameBuffer: CMSampleBuffer,
    videoFrameInfo frameInfo: ThingSmartVideoFrameInfo
  ) {
    if !hasReceivedFirstFrame {
      hasReceivedFirstFrame = true
      sendEvent(
        "cloud_first_frame_rendered",
        data: [
          "deviceId": currentDeviceId ?? ""
        ])
    }
  }

  func cloudManager(
    _ cloudManager: ThingSmartCloudManager,
    didReceivedAudioFrameInfo frameInfo: ThingSmartAudioFrameInfo
  ) {
    // Audio frame received
  }

  func cloudManager(
    _ cloudManager: ThingSmartCloudManager,
    playbackFragmentDidStart videoType: ThingSmartPlaybackVideoType
  ) {
    sendEvent(
      "cloud_fragment_started",
      data: [
        "deviceId": currentDeviceId ?? "",
        "videoType": videoType.rawValue,
      ])
  }

  func cloudManager(
    _ cloudManager: ThingSmartCloudManager, cloudDataloadFail message: UnsafePointer<CChar>
  ) {
    let errorMessage = String(cString: message)
    sendEvent(
      "cloud_data_load_failed",
      data: [
        "deviceId": currentDeviceId ?? "",
        "message": errorMessage,
      ])
  }
}
