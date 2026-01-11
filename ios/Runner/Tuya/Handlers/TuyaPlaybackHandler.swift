//
//  TuyaPlaybackHandler.swift
//  Runner
//
//  Created by Hoang Quoc Huy on 30/6/25.
//

import Flutter
import Foundation
import ThingSmartCameraKit

@objc class TuyaPlaybackHandler: NSObject, FlutterPlugin, FlutterStreamHandler {
  private var methodChannel: FlutterMethodChannel?
  private var eventChannel: FlutterEventChannel?
  private let playbackService = TuyaPlaybackService.shared

  static func register(with registrar: FlutterPluginRegistrar) {
    let instance = TuyaPlaybackHandler()

    // MARK: Method Channel
    let mChannel = FlutterMethodChannel(
      name: "tuya_playback",
      binaryMessenger: registrar.messenger()
    )
    registrar.addMethodCallDelegate(instance, channel: mChannel)
    instance.methodChannel = mChannel

    // MARK: Event Channel
    let eChannel = FlutterEventChannel(
      name: "tuya_playback_event",
      binaryMessenger: registrar.messenger()
    )
    eChannel.setStreamHandler(instance)
    instance.eventChannel = eChannel

    print("✅ TuyaPlaybackHandler registered")
  }

  // MARK: FlutterPlugin Method Handler
  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let devId = args["devId"] as? String
    else {
      result(
        FlutterError(
          code: "INVALID_ARGUMENTS",
          message: "Thiếu hoặc sai định dạng arguments",
          details: nil))
      return
    }

    switch call.method {
    case "queryRecordDays":
      guard let year = args["year"] as? Int,
        let month = args["month"] as? Int
      else {
        result(
          FlutterError(
            code: "MISSING_PARAMETER",
            message: "Thiếu year hoặc month",
            details: nil))
        return
      }
      playbackService.queryRecordDays(
        deviceId: devId,
        year: year, month: month,
        result: result)

    case "queryRecordTimeSliceByDay":
      guard let year = args["year"] as? Int,
        let month = args["month"] as? Int,
        let day = args["day"] as? Int
      else {
        result(
          FlutterError(
            code: "MISSING_PARAMETER",
            message: "Thiếu year, month hoặc day",
            details: nil))
        return
      }
      playbackService.queryRecordTimeSliceByDay(
        deviceId: devId,
        year: year,
        month: month,
        day: day,
        result: result)

    case "startPlayback":
      guard let startTime = args["start"] as? Int,
        let endTime = args["end"] as? Int,
        let playTime = args["play"] as? Int
      else {
        result(
          FlutterError(
            code: "MISSING_PARAMETER",
            message: "Thiếu start, end hoặc play",
            details: nil))
        return
      }
      playbackService.startPlayback(
        deviceId: devId,
        startTime: startTime,
        endTime: endTime,
        playTime: playTime,
        result: result)

    case "pausePlayback":
      playbackService.pausePlayback(deviceId: devId, result: result)

    case "resumePlayback":
      playbackService.resumePlayback(deviceId: devId, result: result)
    case "toggleMute":
      let muteValue = args["mute"] as? Int ?? 0
      let shouldMute = muteValue == 1
      playbackService.toggleMute(deviceId: devId, shouldMute: shouldMute, result: result)

    case "stopPlayback":
      playbackService.stopPlayback(deviceId: devId, result: result)

    case "forceDisconnect":
      playbackService.forceDisconnectCamera(deviceId: devId, result: result)

    case "setPlaybackSpeed":
      let speed = args["speed"] as? Int ?? 1
      playbackService.changePlaybackSpeed(
        deviceId: devId,
        speed: speed,
        result: result)

    case "getSupportedPlaybackSpeeds":
      playbackService.getSupportedPlaybackSpeeds(
        deviceId: devId,
        result: result)

    case "seekTo":
      let timestamp = args["timestamp"] as? Int ?? 0
      playbackService.seekToTimestamp(
        deviceId: devId,
        timestamp: timestamp,
        result: result)

    case "downloadVideo":
      guard let startTime = args["startTime"] as? Int,
        let duration = args["duration"] as? Int
      else {
        result(
          FlutterError(
            code: "MISSING_PARAMETER",
            message: "Thiếu startTime hoặc duration",
            details: nil))
        return
      }
      playbackService.downloadPlaybackVideo(
        deviceId: devId,
        startTime: startTime,
        duration: duration,
        result: result)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: FlutterStreamHandler
  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    playbackService.setEventSink(events)
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    print("📡 [PlaybackHandler] onCancel called - clearing EventSink")
    playbackService.setEventSink(nil)
    return nil
  }
}
