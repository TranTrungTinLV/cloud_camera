//
//  TuyaTimelineViewFactory.swift
//  Runner
//
//  Created by Tuya Timeline Integration
//

import Flutter
import Foundation
import ThingCameraUIKit
import UIKit

/// Factory class for creating native Tuya Timeline views
class TuyaTimelineViewFactory: NSObject, FlutterPlatformViewFactory {
  private var messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    return TuyaTimelineView(
      frame: frame,
      viewIdentifier: viewId,
      arguments: args,
      binaryMessenger: messenger
    )
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }
}

/// Flutter Platform View wrapper for ThingTimelineView
class TuyaTimelineView: NSObject, FlutterPlatformView {
  private var _view: UIView
  private var timelineView: ThingTimelineView
  private var methodChannel: FlutterMethodChannel
  private var delegate: TuyaTimelineDelegate?

  private var deviceId: String?
  private var selectedDate: Date = Date()

  init(
    frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?,
    binaryMessenger messenger: FlutterBinaryMessenger
  ) {
    // Create container view
    _view = UIView(frame: frame)
    _view.backgroundColor = .systemBackground

    // Create timeline view
    timelineView = ThingTimelineView(
      frame: CGRect(x: 0, y: 0, width: frame.width, height: frame.height))

    // Setup method channel for communication
    methodChannel = FlutterMethodChannel(
      name: "tuya_timeline_view_\(viewId)",
      binaryMessenger: messenger
    )

    super.init()

    // Configure timeline view
    configureTimelineView()

    // Add timeline to container
    _view.addSubview(timelineView)

    // Setup constraints
    setupConstraints()

    // Parse arguments
    if let args = args as? [String: Any] {
      parseArguments(args)
    }

    // Setup method channel handler
    setupMethodChannel()
  }

  func view() -> UIView {
    return _view
  }

  // MARK: - Configuration

  private func configureTimelineView() {
    // ========================================================================
    // 🎯 PHẦN 1: CẤU HÌNH GIAO DIỆN VÀ ĐƠN VỊ THỜI GIAN
    // ========================================================================

    // Enable user interaction
    timelineView.isUserInteractionEnabled = true

    // Khoảng cách giữa các vạch dài (spacePerUnit)
    timelineView.spacePerUnit = 60.0

    // Chế độ đơn vị thời gian (unitMode) - 60 giây giữa hai vạch dài
    timelineView.unitMode = ThingTimelineUnitMode(rawValue: 0)!  // 60s mode

    // Chiều cao thanh hiển thị thời gian phía trên
    timelineView.timeHeaderHeight = 35.0

    // Bật/tắt hiển thị chuỗi thời gian
    timelineView.showTimeText = true

    // Bật/tắt hiển thị các vạch ngắn
    timelineView.showShortMark = true

    // ========================================================================
    // 🎨 PHẦN 2: MÀU SẮC CƠ BẢN
    // ========================================================================

    // Màu của các vạch chia thời gian (tickMarkColor)
    timelineView.tickMarkColor = UIColor.systemGray.withAlphaComponent(0.6)

    // Màu nội dung lát cắt thời gian - segments có data (contentColor)
    timelineView.contentColor = UIColor.systemOrange

    // Màu đường chọn trung tâm - current time indicator (midLineColor)
    timelineView.midLineColor = UIColor.systemRed.withAlphaComponent(0.9)

    // Màu hộp chọn - selection box (selectionBoxColor)
    timelineView.selectionBoxColor = UIColor.systemBlue

    // ========================================================================
    // 🎨 PHẦN 3: GRADIENT - NỀN VÀ NỘI DUNG
    // ========================================================================

    // Gradient nền (backgroundGradientColors + backgroundGradientLocations)
    timelineView.backgroundGradientColors = [
      UIColor(red: 0.75, green: 0.75, blue: 0.75, alpha: 1.0),  // Medium gray top
      UIColor(red: 0.7, green: 0.7, blue: 0.7, alpha: 1.0),  // Darker gray bottom
    ]
    timelineView.backgroundGradientLocations = [0, 1]

    // Gradient nội dung - video segments (contentGradientColors + contentGradientLocations)
    timelineView.contentGradientColors = [
      UIColor.systemOrange,
      UIColor.systemOrange.withAlphaComponent(0.8),
    ]
    timelineView.contentGradientLocations = [0, 1]

    // Gradient sự kiện - event segments (eventGradientColors)
    timelineView.eventGradientColors = [
      UIColor.systemOrange,
      UIColor.systemOrange.withAlphaComponent(0.8),
    ]

    // ========================================================================
    // 🔲 PHẦN 4: CHẾ ĐỘ CHỌN (SELECTION MODE)
    // ========================================================================

    // Màu nền thời gian được chọn (selectionTimeBackgroundColor)
    timelineView.selectionTimeBackgroundColor = UIColor.systemBlue.withAlphaComponent(0.3)

    // Màu chữ thời gian được chọn (selectionTimeTextColor)
    timelineView.selectionTimeTextColor = UIColor.white

    // ========================================================================
    // 🗂 PHẦN 5: DỮ LIỆU VÀ TRẠNG THÁI HIỆN TẠI
    // ========================================================================

    // Múi giờ (timeZone)
    timelineView.timeZone = TimeZone.current

    // Ngày timeline hiển thị (date)
    timelineView.date = Date()
  }

  private func setupConstraints() {
    timelineView.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      timelineView.topAnchor.constraint(equalTo: _view.topAnchor),
      timelineView.leadingAnchor.constraint(equalTo: _view.leadingAnchor),
      timelineView.trailingAnchor.constraint(equalTo: _view.trailingAnchor),
      timelineView.bottomAnchor.constraint(equalTo: _view.bottomAnchor),
    ])
  }

  private func parseArguments(_ args: [String: Any]) {
    deviceId = args["deviceId"] as? String

    if let dateTimestamp = args["date"] as? Double {
      selectedDate = Date(timeIntervalSince1970: dateTimestamp)
      timelineView.date = selectedDate
    }

    // Apply custom configuration if provided
    if let config = args["config"] as? [String: Any] {
      applyConfiguration(config)
    }
  }

  private func applyConfiguration(_ config: [String: Any]) {
    if let spacePerUnit = config["spacePerUnit"] as? CGFloat {
      timelineView.spacePerUnit = spacePerUnit
    }

    if let unitMode = config["unitMode"] as? Int {
      switch unitMode {
      case 60:
        timelineView.unitMode = ThingTimelineUnitMode(rawValue: 0)!
      case 300:
        timelineView.unitMode = ThingTimelineUnitMode(rawValue: 1)!
      case 600:
        timelineView.unitMode = ThingTimelineUnitMode(rawValue: 2)!
      case 900:
        timelineView.unitMode = ThingTimelineUnitMode(rawValue: 3)!
      case 1800:
        timelineView.unitMode = ThingTimelineUnitMode(rawValue: 4)!
      case 3600:
        timelineView.unitMode = ThingTimelineUnitMode(rawValue: 5)!
      default:
        break
      }
    }

    if let tickMarkColor = config["tickMarkColor"] as? String {
      timelineView.tickMarkColor = UIColor(hexString: tickMarkColor)
    }

    if let contentColor = config["contentColor"] as? String {
      timelineView.contentColor = UIColor(hexString: contentColor)
    }

    if let midLineColor = config["midLineColor"] as? String {
      timelineView.midLineColor = UIColor(hexString: midLineColor)
    }

    if let showTimeText = config["showTimeText"] as? Bool {
      timelineView.showTimeText = showTimeText
    }

    if let showShortMark = config["showShortMark"] as? Bool {
      timelineView.showShortMark = showShortMark
    }
  }

  // MARK: - Method Channel

  private func setupMethodChannel() {
    methodChannel.setMethodCallHandler { [weak self] (call, result) in
      self?.handleMethodCall(call, result: result)
    }
  }

  private func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    // Methods that don't require arguments
    switch call.method {
    case "disableSelectionMode":
      handleDisableSelectionMode(result: result)
      return

    case "finishSelection":
      handleFinishSelection(result: result)
      return

    default:
      break
    }

    // Methods that require arguments
    guard let args = call.arguments as? [String: Any] else {
      result(FlutterError(code: "INVALID_ARGS", message: "Arguments must be a map", details: nil))
      return
    }

    switch call.method {
    case "updateSegments":
      handleUpdateSegments(args: args, result: result)

    case "setCurrentTime":
      handleSetCurrentTime(args: args, result: result)

    case "setDate":
      handleSetDate(args: args, result: result)

    case "setUnitMode":
      handleSetUnitMode(args: args, result: result)

    case "enableSelectionMode":
      handleEnableSelectionMode(args: args, result: result)

    case "updateConfig":
      handleUpdateConfig(args: args, result: result)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func handleUpdateSegments(args: [String: Any], result: @escaping FlutterResult) {
    guard let segments = args["segments"] as? [[String: Any]] else {
      result(FlutterError(code: "INVALID_ARGS", message: "Missing segments", details: nil))
      return
    }

    print("🔍 [handleUpdateSegments] Received \(segments.count) segments from Flutter")

    // Log first few segments for debugging
    for (index, dict) in segments.prefix(3).enumerated() {
      if let startTime = dict["startTime"] as? TimeInterval,
        let endTime = dict["endTime"] as? TimeInterval
      {
        let startDate = Date(timeIntervalSince1970: startTime)
        let endDate = Date(timeIntervalSince1970: endTime)
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
      }
    }

    // 🔧 CRITICAL FIX: Create MULTIPLE data sources, one per segment
    // ThingTimelineViewSource protocol only has start/stop methods
    // To show discrete segments, we need multiple sources
    let dataSources = segments.compactMap { dict -> TuyaTimelineSegmentSource? in
      guard let startTime = dict["startTime"] as? TimeInterval,
        let endTime = dict["endTime"] as? TimeInterval
      else {
        return nil
      }

      return TuyaTimelineSegmentSource(
        startTime: startTime,
        endTime: endTime,
        date: selectedDate
      )
    }

    print("✅ [handleUpdateSegments] Created \(dataSources.count) separate data sources")

    // Set multiple sources to timeline
    timelineView.sourceModels = dataSources

    // 🎨 CRITICAL: Force orange color for segments after setting sources
    timelineView.contentColor = UIColor.systemOrange
    timelineView.contentGradientColors = [
      UIColor.systemOrange,
      UIColor.systemOrange.withAlphaComponent(0.8),
    ]
    timelineView.eventGradientColors = [
      UIColor.systemOrange,
      UIColor.systemOrange.withAlphaComponent(0.8),
    ]

    // Force reload the view to apply new colors
    DispatchQueue.main.async {
      self.timelineView.setNeedsDisplay()
    }

    // Setup delegate if not already set
    if delegate == nil {
      delegate = TuyaTimelineDelegate(
        viewId: String(describing: timelineView.hash),
        methodChannel: methodChannel,
        selectedDate: selectedDate)
      timelineView.delegate = delegate
    } else {
      // Update delegate's selected date if it changed
      delegate?.updateSelectedDate(selectedDate)
    }

    result(["success": true])
  }

  private func handleSetCurrentTime(args: [String: Any], result: @escaping FlutterResult) {
    guard let secondsFromStartOfDay = args["timeInterval"] as? TimeInterval else {
      result(FlutterError(code: "INVALID_ARGS", message: "Missing timeInterval", details: nil))
      return
    }

    // Convert seconds from start of day to absolute timestamp
    let calendar = Calendar.current
    let startOfDay = calendar.startOfDay(for: selectedDate)
    let absoluteTimestamp = startOfDay.timeIntervalSince1970 + secondsFromStartOfDay

    let animated = args["animated"] as? Bool ?? false
    timelineView.setCurrentTime(absoluteTimestamp, animated: animated)

    // Debug log occasionally (every 30 seconds)
    if Int(secondsFromStartOfDay) % 30 == 0 {
      let hours = Int(secondsFromStartOfDay) / 3600
      let minutes = (Int(secondsFromStartOfDay) % 3600) / 60
      let seconds = Int(secondsFromStartOfDay) % 60
      print(
        "🕐 [TuyaTimelineView] Set position: \(Int(secondsFromStartOfDay))s (\(String(format: "%02d:%02d:%02d", hours, minutes, seconds))) → absolute: \(Int(absoluteTimestamp))"
      )
    }

    result(["success": true])
  }

  private func handleSetDate(args: [String: Any], result: @escaping FlutterResult) {
    guard let timestamp = args["timestamp"] as? Double else {
      result(FlutterError(code: "INVALID_ARGS", message: "Missing timestamp", details: nil))
      return
    }

    selectedDate = Date(timeIntervalSince1970: timestamp)
    timelineView.date = selectedDate

    // Update delegate's selected date
    delegate?.updateSelectedDate(selectedDate)

    result(["success": true])
  }

  private func handleSetUnitMode(args: [String: Any], result: @escaping FlutterResult) {
    guard let unitModeSeconds = args["unitMode"] as? Int else {
      result(FlutterError(code: "INVALID_ARGS", message: "Missing unitMode", details: nil))
      return
    }

    // Map seconds to ThingTimelineUnitMode
    let unitMode: ThingTimelineUnitMode
    switch unitModeSeconds {
    case 60:
      unitMode = ThingTimelineUnitMode(rawValue: 0)!  // ThingTimelineUnitMode_60
      timelineView.spacePerUnit = 70.0
    case 300:
      unitMode = ThingTimelineUnitMode(rawValue: 1)!  // ThingTimelineUnitMode_300
      timelineView.spacePerUnit = 60.0
    case 600:
      unitMode = ThingTimelineUnitMode(rawValue: 2)!  // ThingTimelineUnitMode_600
      timelineView.spacePerUnit = 50.0
    case 900:
      unitMode = ThingTimelineUnitMode(rawValue: 3)!  // ThingTimelineUnitMode_900
      timelineView.spacePerUnit = 45.0
    case 1800:
      unitMode = ThingTimelineUnitMode(rawValue: 4)!  // ThingTimelineUnitMode_1800
      timelineView.spacePerUnit = 40.0
    case 3600:
      unitMode = ThingTimelineUnitMode(rawValue: 5)!  // ThingTimelineUnitMode_3600
      timelineView.spacePerUnit = 35.0
    default:
      unitMode = ThingTimelineUnitMode(rawValue: 0)!
      timelineView.spacePerUnit = 70.0
    }

    timelineView.unitMode = unitMode
    result(["success": true])
  }

  private func handleEnableSelectionMode(args: [String: Any], result: @escaping FlutterResult) {
    guard let minLength = args["minLength"] as? Int,
      let maxLength = args["maxLength"] as? Int
    else {
      result(FlutterError(code: "INVALID_ARGS", message: "Missing min/max length", details: nil))
      return
    }

    timelineView.enableSelectionMode(withMinLength: minLength, maxLength: maxLength)
    print("✅ [TuyaTimelineView] Selection mode enabled (min: \(minLength)s, max: \(maxLength)s)")
    result(["success": true])
  }

  private func handleDisableSelectionMode(result: @escaping FlutterResult) {
    // finishSelection() exits selection mode and returns the selected range
    // We just call it to exit without using the result
    _ = timelineView.finishSelection()
    print("✅ [TuyaTimelineView] Selection mode disabled (cancelled)")
    result(["success": true])
  }

  private func handleFinishSelection(result: @escaping FlutterResult) {
    let selectedRange = timelineView.finishSelection()

    result([
      "success": true,
      "startTime": selectedRange.location,
      "duration": selectedRange.length,
    ])
  }

  private func handleUpdateConfig(args: [String: Any], result: @escaping FlutterResult) {
    applyConfiguration(args)
    result(["success": true])
  }
}

// MARK: - Timeline Data Source for Single Segment

/// Data source for a single video segment
/// Each segment gets its own data source to display discrete colored bars
class TuyaTimelineSegmentSource: NSObject, ThingTimelineViewSource {
  private let segmentStartTime: TimeInterval
  private let segmentEndTime: TimeInterval
  private let referenceDate: Date

  init(startTime: TimeInterval, endTime: TimeInterval, date: Date) {
    self.segmentStartTime = startTime
    self.segmentEndTime = endTime
    self.referenceDate = date
    super.init()
  }

  func startTimeInterval(since date: Date) -> TimeInterval {
    let calendar = Calendar.current
    let startOfDay = calendar.startOfDay(for: date).timeIntervalSince1970
    let secondsFromStartOfDay = segmentStartTime - startOfDay
    return secondsFromStartOfDay
  }

  func stopTimeInterval(since date: Date) -> TimeInterval {
    let calendar = Calendar.current
    let startOfDay = calendar.startOfDay(for: date).timeIntervalSince1970
    let secondsFromStartOfDay = segmentEndTime - startOfDay
    return secondsFromStartOfDay
  }

  // Optional methods to control segment appearance
  func getRecordType() -> Int32 {
    return 0  // Normal recording (ThingPlaybackRecordNormal)
  }
}

// MARK: - Timeline Delegate

class TuyaTimelineDelegate: NSObject, ThingTimelineViewDelegate {
  private let viewId: String
  private let methodChannel: FlutterMethodChannel
  private var selectedDate: Date

  init(viewId: String, methodChannel: FlutterMethodChannel, selectedDate: Date) {
    self.viewId = viewId
    self.methodChannel = methodChannel
    self.selectedDate = selectedDate
  }

  func updateSelectedDate(_ date: Date) {
    self.selectedDate = date
  }

  // Convert absolute timestamp to seconds from start of day
  private func getSecondsFromStartOfDay(_ timeInterval: TimeInterval) -> TimeInterval {
    let calendar = Calendar.current
    let startOfDay = calendar.startOfDay(for: selectedDate)
    let absoluteTime = Date(timeIntervalSince1970: timeInterval)

    // Calculate seconds from start of selected date
    let secondsFromStartOfDay = absoluteTime.timeIntervalSince(startOfDay)

    return secondsFromStartOfDay
  }

  func timelineViewWillBeginDragging(_ timeLineView: ThingTimelineView) {
    print("👆 [TimelineDelegate] User started dragging timeline")
    methodChannel.invokeMethod("onDragStart", arguments: ["viewId": viewId])
  }

  func timelineViewDidEndDragging(
    _ timeLineView: ThingTimelineView, willDecelerate decelerate: Bool
  ) {
    print("👆 [TimelineDelegate] User ended dragging, will decelerate: \(decelerate)")
    methodChannel.invokeMethod(
      "onDragEnd",
      arguments: [
        "viewId": viewId,
        "willDecelerate": decelerate,
      ])
  }

  func timelineViewDidScroll(
    _ timeLineView: ThingTimelineView, time timeInterval: TimeInterval, isDragging: Bool
  ) {
    // Convert absolute timestamp to seconds from start of day
    let secondsFromStartOfDay = getSecondsFromStartOfDay(timeInterval)

    // Only log occasionally to avoid spam (every 30 seconds)
    if Int(secondsFromStartOfDay) % 30 == 0 {
      let hours = Int(secondsFromStartOfDay) / 3600
      let minutes = (Int(secondsFromStartOfDay) % 3600) / 60
      let seconds = Int(secondsFromStartOfDay) % 60
      print(
        "📜 [TimelineDelegate] Scrolling to: \(Int(secondsFromStartOfDay))s (\(String(format: "%02d:%02d:%02d", hours, minutes, seconds))), dragging: \(isDragging)"
      )
    }

    methodChannel.invokeMethod(
      "onScroll",
      arguments: [
        "viewId": viewId,
        "timeInterval": secondsFromStartOfDay,
        "isDragging": isDragging,
      ])
  }

  func timelineView(
    _ timeLineView: ThingTimelineView, didEndScrollingAtTime timeInterval: TimeInterval,
    in source: ThingTimelineViewSource
  ) {
    // Convert absolute timestamp to seconds from start of day
    let secondsFromStartOfDay = getSecondsFromStartOfDay(timeInterval)

    let hours = Int(secondsFromStartOfDay) / 3600
    let minutes = (Int(secondsFromStartOfDay) % 3600) / 60
    let seconds = Int(secondsFromStartOfDay) % 60
    print(
      "🎯 [TimelineDelegate] Scroll ended at: \(Int(secondsFromStartOfDay))s (\(String(format: "%02d:%02d:%02d", hours, minutes, seconds))) - seeking video"
    )

    methodChannel.invokeMethod(
      "onScrollEnd",
      arguments: [
        "viewId": viewId,
        "timeInterval": secondsFromStartOfDay,
      ])
  }

  func timelineView(_ timeLineView: ThingTimelineView, scaleTo unitMode: ThingTimelineUnitMode) {
    // Map ThingTimelineUnitMode rawValue to seconds
    var unitModeValue = 60
    switch unitMode.rawValue {
    case 0: unitModeValue = 60  // 1 phút
    case 1: unitModeValue = 300  // 5 phút
    case 2: unitModeValue = 600  // 10 phút
    case 3: unitModeValue = 900  // 15 phút
    case 4: unitModeValue = 1800  // 30 phút
    case 5: unitModeValue = 3600  // 1 giờ
    default: unitModeValue = 60
    }

    methodChannel.invokeMethod(
      "onScaleChange",
      arguments: [
        "viewId": viewId,
        "unitMode": unitModeValue,
      ])
  }
}

// MARK: - VideoSegment Model

struct VideoSegment {
  let startTime: TimeInterval
  let endTime: TimeInterval
  let duration: TimeInterval
  let source: VideoSource
  let quality: VideoQuality

  init(
    startTime: TimeInterval,
    endTime: TimeInterval,
    source: VideoSource = .sdCard,
    quality: VideoQuality = .high
  ) {
    self.startTime = startTime
    self.endTime = endTime
    self.duration = endTime - startTime
    self.source = source
    self.quality = quality
  }
}

enum VideoSource {
  case sdCard
  case cloudStorage
}

enum VideoQuality {
  case low
  case medium
  case high
  case ultra
}

// MARK: - UIColor Extension

extension UIColor {
  convenience init(hexString: String) {
    let hex = hexString.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
    var int: UInt64 = 0
    Scanner(string: hex).scanHexInt64(&int)
    let a: UInt64
    let r: UInt64
    let g: UInt64
    let b: UInt64
    switch hex.count {
    case 3:  // RGB (12-bit)
      (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
    case 6:  // RGB (24-bit)
      (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
    case 8:  // ARGB (32-bit)
      (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
    default:
      (a, r, g, b) = (255, 0, 0, 0)
    }
    self.init(
      red: CGFloat(r) / 255,
      green: CGFloat(g) / 255,
      blue: CGFloat(b) / 255,
      alpha: CGFloat(a) / 255
    )
  }
}
