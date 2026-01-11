//
//  TuyaCloudPlaybackHandler.swift
//  Runner
//
//  Created for Cloud Playback Feature
//

import Flutter
import Foundation
import ThingSmartCameraKit

@objc class TuyaCloudPlaybackHandler: NSObject, FlutterPlugin, FlutterStreamHandler {
    
    private var methodChannel: FlutterMethodChannel?
    private var eventChannel: FlutterEventChannel?
    private let cloudService = TuyaCloudPlaybackService.shared
    
    static func register(with registrar: FlutterPluginRegistrar) {
        let instance = TuyaCloudPlaybackHandler()
        
        // Method Channel
        let mChannel = FlutterMethodChannel(
            name: "tuya_cloud_playback",
            binaryMessenger: registrar.messenger()
        )
        registrar.addMethodCallDelegate(instance, channel: mChannel)
        instance.methodChannel = mChannel
        
        // Event Channel
        let eChannel = FlutterEventChannel(
            name: "tuya_cloud_playback_event",
            binaryMessenger: registrar.messenger()
        )
        eChannel.setStreamHandler(instance)
        instance.eventChannel = eChannel
        
        print("✅ TuyaCloudPlaybackHandler registered")
    }
    
    // MARK: - FlutterPlugin Method Handler
    func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let args = call.arguments as? [String: Any] ?? [:]
        let devId = args["devId"] as? String ?? args["deviceId"] as? String ?? ""
        
        switch call.method {
            
        // MARK: - Cloud Support & State
        case "checkCloudSupport":
            guard !devId.isEmpty else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId is required", details: nil))
                return
            }
            cloudService.checkCloudSupport(deviceId: devId, result: result)
            
        case "fetchCloudState":
            guard !devId.isEmpty else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId is required", details: nil))
                return
            }
            cloudService.fetchCloudState(deviceId: devId, result: result)
            
        case "loadCloudData":
            guard !devId.isEmpty else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId is required", details: nil))
                return
            }
            cloudService.loadCloudData(deviceId: devId, result: result)
            
        case "reloadCloudDays":
            guard !devId.isEmpty else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId is required", details: nil))
                return
            }
            cloudService.reloadCloudDays(deviceId: devId, result: result)
            
        // MARK: - Timeline & Events
        case "getCloudTimeline":
            guard !devId.isEmpty,
                  let dayTimestamp = args["dayTimestamp"] as? Int else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId and dayTimestamp are required", details: nil))
                return
            }
            cloudService.getCloudTimeline(deviceId: devId, dayTimestamp: dayTimestamp, result: result)
            
        case "getCloudTimeEvents":
            guard !devId.isEmpty,
                  let dayTimestamp = args["dayTimestamp"] as? Int else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId and dayTimestamp are required", details: nil))
                return
            }
            let offset = args["offset"] as? Int ?? 0
            let limit = args["limit"] as? Int ?? -1
            cloudService.getCloudTimeEvents(
                deviceId: devId,
                dayTimestamp: dayTimestamp,
                offset: offset,
                limit: limit,
                result: result
            )
            
        // MARK: - Playback Control
        case "playCloudVideo":
            guard !devId.isEmpty,
                  let startTime = args["startTime"] as? Int,
                  let endTime = args["endTime"] as? Int else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId, startTime, endTime are required", details: nil))
                return
            }
            let isEvent = args["isEvent"] as? Bool ?? false
            cloudService.playCloudVideo(
                deviceId: devId,
                startTime: startTime,
                endTime: endTime,
                isEvent: isEvent,
                result: result
            )
            
        case "pauseCloudVideo":
            guard !devId.isEmpty else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId is required", details: nil))
                return
            }
            cloudService.pauseCloudVideo(deviceId: devId, result: result)
            
        case "resumeCloudVideo":
            guard !devId.isEmpty else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId is required", details: nil))
                return
            }
            cloudService.resumeCloudVideo(deviceId: devId, result: result)
            
        case "stopCloudVideo":
            guard !devId.isEmpty else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId is required", details: nil))
                return
            }
            cloudService.stopCloudVideo(deviceId: devId, result: result)
            
        // MARK: - Audio Control
        case "setMute":
            guard !devId.isEmpty else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId is required", details: nil))
                return
            }
            let mute = args["mute"] as? Bool ?? true
            cloudService.setMute(deviceId: devId, mute: mute, result: result)
            
        case "isMuted":
            guard !devId.isEmpty else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId is required", details: nil))
                return
            }
            cloudService.isMuted(deviceId: devId, result: result)
            
        // MARK: - Recording & Snapshot
        case "startRecord":
            guard !devId.isEmpty else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId is required", details: nil))
                return
            }
            let filePath = args["filePath"] as? String
            cloudService.startRecord(deviceId: devId, filePath: filePath, result: result)
            
        case "stopRecord":
            guard !devId.isEmpty else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId is required", details: nil))
                return
            }
            cloudService.stopRecord(deviceId: devId, result: result)
            
        case "takeSnapshot":
            guard !devId.isEmpty else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId is required", details: nil))
                return
            }
            let filePath = args["filePath"] as? String
            let thumbnailPath = args["thumbnailPath"] as? String
            cloudService.takeSnapshot(deviceId: devId, filePath: filePath, thumbnailPath: thumbnailPath, result: result)
            
        // MARK: - Download
        case "downloadCloudVideo":
            guard !devId.isEmpty,
                  let startTime = args["startTime"] as? Int,
                  let duration = args["duration"] as? Int else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId, startTime, duration are required", details: nil))
                return
            }
            let documentsPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0]
            let fileName = "cloud_\(devId)_\(startTime)_\(duration).mp4"
            let defaultFilePath = (documentsPath as NSString).appendingPathComponent(fileName)
            let filePath = args["filePath"] as? String ?? defaultFilePath
            
            cloudService.downloadCloudVideo(
                deviceId: devId,
                startTime: startTime,
                duration: duration,
                filePath: filePath,
                result: result
            )
            
        case "pauseDownload":
            guard !devId.isEmpty else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId is required", details: nil))
                return
            }
            cloudService.pauseDownload(deviceId: devId, result: result)
            
        case "resumeDownload":
            guard !devId.isEmpty else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId is required", details: nil))
                return
            }
            cloudService.resumeDownload(deviceId: devId, result: result)
            
        case "cancelDownload":
            guard !devId.isEmpty else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId is required", details: nil))
                return
            }
            cloudService.cancelDownload(deviceId: devId, result: result)
            
        // MARK: - Delete
        case "deleteCloudVideo":
            guard !devId.isEmpty,
                  let startTime = args["startTime"] as? Int,
                  let duration = args["duration"] as? Int else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId, startTime, duration are required", details: nil))
                return
            }
            cloudService.deleteCloudVideo(
                deviceId: devId,
                startTime: startTime,
                duration: duration,
                result: result
            )
            
        case "deleteAllDayCloudVideo":
            guard !devId.isEmpty,
                  let startTime = args["startTime"] as? Int,
                  let duration = args["duration"] as? Int else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId, startTime, duration are required", details: nil))
                return
            }
            cloudService.deleteAllDayCloudVideo(
                deviceId: devId,
                startTime: startTime,
                duration: duration,
                result: result
            )
            
        // MARK: - Playback Speed
        case "setPlaybackSpeed":
            guard !devId.isEmpty,
                  let speed = args["speed"] as? Int else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId and speed are required", details: nil))
                return
            }
            cloudService.setPlaybackSpeed(deviceId: devId, speed: speed, result: result)
            
        // MARK: - Video Direction
        case "setVideoDirection":
            guard !devId.isEmpty,
                  let direction = args["direction"] as? Int else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId and direction are required", details: nil))
                return
            }
            let horizontalMirror = args["horizontalMirror"] as? Bool ?? false
            cloudService.setVideoDirection(deviceId: devId, direction: direction, horizontalMirror: horizontalMirror, result: result)
            
        // MARK: - Cleanup
        case "destroy":
            guard !devId.isEmpty else {
                result(FlutterError(code: "INVALID_ARGS", message: "devId is required", details: nil))
                return
            }
            cloudService.destroy(deviceId: devId, result: result)
            
        case "destroyAll":
            cloudService.destroyAll()
            result(["success": true])
            
        default:
            result(FlutterMethodNotImplemented)
        }
    }
    
    // MARK: - FlutterStreamHandler
    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        cloudService.setEventSink(events)
        return nil
    }
    
    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        cloudService.setEventSink(nil)
        return nil
    }
}
