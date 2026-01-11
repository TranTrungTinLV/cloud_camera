//
//  TuyaSmartSceneHandler.swift
//  Runner
//
//  Created by Hoang Quoc Huy on 29/9/25.
//

import Flutter
import Foundation
import ThingModuleServices
import ThingSmartBizCore
import ThingSmartDeviceKit
import ThingSmartSceneKit
import UIKit
import os.log

/// Flutter Usage:
/// 1. await TuyaScene.configure(homeId: currentHomeId)
/// 2. await TuyaScene.registerGeofence() // cho automation
/// 3. await TuyaScene.precacheSceneList() // cache danh sách scenes
/// 4. await TuyaScene.openAddTapToRun() // mở UI tạo tap-to-run
/// 5. await TuyaScene.openAddAutomation() // mở UI tạo automation
/// 6. await TuyaScene.openEditScene(sceneId: "scene_id") // edit scene
///
/// Tài liệu: Scene UI BizBundle iOS (ThingSmartSceneProtocol / ThingSmartSceneBizProtocol / ThingSmartGeofenceServiceProtocol)
@objc class TuyaSmartSceneHandler: NSObject, FlutterPlugin, FlutterStreamHandler {

  // MARK: - Channels
  private var eventSink: FlutterEventSink?

  // MARK: - State
  private var currentHomeId: Int64 = 0
  private var allowNonAdminEdit: Bool = true
  private var isConfigured: Bool = false

  static func register(with registrar: FlutterPluginRegistrar) {
    let method = FlutterMethodChannel(name: "tuya_scene", binaryMessenger: registrar.messenger())
    let instance = TuyaSmartSceneHandler()
    registrar.addMethodCallDelegate(instance, channel: method)

    let event = FlutterEventChannel(
      name: "tuya_scene_event", binaryMessenger: registrar.messenger())
    event.setStreamHandler(instance)

    // Đăng ký các service mà Scene UI BizBundle phụ thuộc (per docs)
    // Delay registration để đảm bảo instance đã khởi tạo hoàn chỉnh
    DispatchQueue.main.async {
      let bizCore = ThingSmartBizCore.sharedInstance()
      bizCore.registerService(ThingFamilyProtocol.self, withInstance: instance)
      bizCore.registerService(ThingSmartHouseIndexProtocol.self, withInstance: instance)
      bizCore.registerService(ThingSmartHomeDataProtocol.self, withInstance: instance)
      // Note: ThingSmartGeofenceServiceProtocol sẽ được sử dụng như service, không phải conform
    }
  }

  // MARK: - Flutter method handling
  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {

    case "configure":

      guard
        let args = call.arguments as? [String: Any],
        let homeId = args["homeId"] as? Int64
      else {
        result(FlutterError(code: "INVALID_ARGS", message: "homeId required", details: nil))
        return
      }
      self.currentHomeId = homeId
      self.isConfigured = true
      if let allow = args["allowNonAdminEdit"] as? Bool {
        self.allowNonAdminEdit = allow
      }
      logInfo("Configured homeId=\(homeId), allowNonAdminEdit=\(allowNonAdminEdit)")
      result(nil)

    case "openAddTapToRun":
      guard isConfigured else {
        result(
          FlutterError(code: "NOT_CONFIGURED", message: "Call configure() first", details: nil))
        return
      }
      openAddTapToRun(result: result)

    case "openAddAutomation":
      guard isConfigured else {
        result(
          FlutterError(code: "NOT_CONFIGURED", message: "Call configure() first", details: nil))
        return
      }
      openAddAutomation(result: result)

    case "openEditScene":
      guard isConfigured else {
        result(
          FlutterError(code: "NOT_CONFIGURED", message: "Call configure() first", details: nil))
        return
      }
      guard
        let args = call.arguments as? [String: Any],
        let sceneId = args["sceneId"] as? String
      else {
        result(FlutterError(code: "INVALID_ARGS", message: "sceneId required", details: nil))
        return
      }
      openEditScene(sceneId: sceneId, result: result)

    case "precacheSceneList":
      guard isConfigured else {
        result(
          FlutterError(code: "NOT_CONFIGURED", message: "Call configure() first", details: nil))
        return
      }
      precacheSceneList(result: result)

    case "registerGeofence":
      registerGeofence(result: result)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - Scene UI actions

  /// Mở UI tạo Tap-to-Run (addScene)
  private func openAddTapToRun(result: @escaping FlutterResult) {
    let sceneService = ThingSmartBizCore.sharedInstance().service(of: ThingSmartSceneProtocol.self)

    guard let sceneObj = sceneService as AnyObject? else {
      result(
        FlutterError(
          code: "NO_SCENE_UI", message: "ThingSmartSceneProtocol not available", details: nil))
      return
    }

    // Kiểm tra xem có method addScene: không
    let selector = Selector(("addScene:"))
    guard sceneObj.responds(to: selector) else {
      result(
        FlutterError(code: "METHOD_NOT_FOUND", message: "addScene: method not found", details: nil))
      return
    }

    // Tạo completion block với signature phù hợp
    let completion: @convention(block) (ThingSmartSceneModel?, Bool) -> Void = {
      [weak self] (sceneModel: ThingSmartSceneModel?, success: Bool) in
      DispatchQueue.main.async {
        if success, let model = sceneModel {
          self?.sendEvent(
            "scene_created",
            [
              "type": "tap_to_run",
              "sceneId": model.sceneId ?? "",
              "name": model.name ?? "",
            ])
        } else {
          self?.sendEvent("scene_create_cancelled", ["type": "tap_to_run"])
        }
      }
    }

    // Convert block thành IMP và gọi
    let blockObject = unsafeBitCast(
      completion as @convention(block) (ThingSmartSceneModel?, Bool) -> Void, to: AnyObject.self)
    _ = sceneObj.perform(selector, with: blockObject)

    result(nil)
  }

  /// Mở UI tạo Automation (addAutoScene)
  private func openAddAutomation(result: @escaping FlutterResult) {
    let sceneService = ThingSmartBizCore.sharedInstance().service(of: ThingSmartSceneProtocol.self)

    guard let sceneObj = sceneService as AnyObject? else {
      result(
        FlutterError(
          code: "NO_SCENE_UI", message: "ThingSmartSceneProtocol not available", details: nil))
      return
    }

    // Kiểm tra xem có method addAutoScene: không
    let selector = Selector(("addAutoScene:"))
    guard sceneObj.responds(to: selector) else {
      result(
        FlutterError(
          code: "METHOD_NOT_FOUND", message: "addAutoScene: method not found", details: nil))
      return
    }

    // Tạo completion block
    let completion: @convention(block) (ThingSmartSceneModel?, Bool) -> Void = {
      [weak self] (sceneModel: ThingSmartSceneModel?, success: Bool) in
      DispatchQueue.main.async {
        if success, let model = sceneModel {
          self?.sendEvent(
            "scene_created",
            [
              "type": "automation",
              "sceneId": model.sceneId ?? "",
              "name": model.name ?? "",
            ])
        } else {
          self?.sendEvent("scene_create_cancelled", ["type": "automation"])
        }
      }
    }

    // Convert block thành IMP và gọi
    let blockObject = unsafeBitCast(
      completion as @convention(block) (ThingSmartSceneModel?, Bool) -> Void, to: AnyObject.self)
    _ = sceneObj.perform(selector, with: blockObject)

    result(nil)
  }

  /// Mở UI edit scene
  private func openEditScene(sceneId: String, result: @escaping FlutterResult) {
    guard
      let biz = ThingSmartBizCore.sharedInstance().service(of: ThingSmartSceneBizProtocol.self)
        as? ThingSmartSceneBizProtocol
    else {
      result(
        FlutterError(
          code: "NO_SCENE_BIZ", message: "ThingSmartSceneBizProtocol not available", details: nil))
      return
    }

    // Lấy list scenes đã cache để tìm model cần edit
    biz.getSceneList(
      withHomeId: currentHomeId,
      withSuccess: { [weak self] scenes in
        guard let self = self else { return }

        guard let model = scenes.first(where: { $0.sceneId == sceneId }) else {
          result(
            FlutterError(
              code: "SCENE_NOT_FOUND",
              message: "Scene not found in cache. Call precacheSceneList first.", details: nil))
          return
        }

        let sceneService = ThingSmartBizCore.sharedInstance().service(
          of: ThingSmartSceneProtocol.self)
        guard let sceneObj = sceneService as AnyObject? else {
          result(
            FlutterError(
              code: "NO_SCENE_UI", message: "ThingSmartSceneProtocol not available", details: nil))
          return
        }

        // Kiểm tra method editScene:
        let selector = Selector(("editScene:"))
        guard sceneObj.responds(to: selector) else {
          result(
            FlutterError(
              code: "METHOD_NOT_FOUND", message: "editScene: method not found", details: nil))
          return
        }

        DispatchQueue.main.async {
          _ = sceneObj.perform(selector, with: model)
          self.sendEvent("scene_edit_opened", ["sceneId": sceneId, "name": model.name ?? ""])
          result(nil)
        }
      },
      failure: { error in
        result(FlutterError(code: "LIST_FAILED", message: error.localizedDescription, details: nil))
      })
  }

  /// Cache danh sách scenes cho home hiện tại (cần trước khi edit để Scene UI có thể điều hướng)
  private func precacheSceneList(result: @escaping FlutterResult) {
    guard currentHomeId > 0 else {
      result(
        FlutterError(
          code: "INVALID_HOME",
          message: "Invalid homeId. Call configure() with valid homeId first.", details: nil))
      return
    }

    guard
      let impl = ThingSmartBizCore.sharedInstance().service(of: ThingSmartSceneBizProtocol.self)
        as? ThingSmartSceneBizProtocol
    else {
      result(
        FlutterError(
          code: "NO_SCENE_BIZ", message: "ThingSmartSceneBizProtocol not available", details: nil))
      return
    }

    impl.getSceneList(
      withHomeId: currentHomeId,
      withSuccess: { [weak self] scenes in
        guard let self = self else { return }
        DispatchQueue.main.async {
          self.sendEvent("scene_list_cached", ["count": scenes.count])
          result(scenes.map { ["id": $0.sceneId ?? "", "name": $0.name ?? ""] })
        }
      },
      failure: { error in
        result(FlutterError(code: "LIST_FAILED", message: error.localizedDescription, details: nil))
      })
  }

  /// Đăng ký geofencing cho automation scenes (cần thiết cho BizBundle)
  private func registerGeofence(result: @escaping FlutterResult) {
    guard
      let geofenceService = ThingSmartBizCore.sharedInstance().service(
        of: ThingSmartGeofenceServiceProtocol.self) as? ThingSmartGeofenceServiceProtocol
    else {
      result(
        FlutterError(
          code: "NO_GEOFENCE_SERVICE",
          message: "ThingSmartGeofenceServiceProtocol not available",
          details: nil))
      return
    }

    // Đăng ký tất cả geofences vào system theo documentation
    geofenceService.getAllSmartGeofenceListAndRegisterGeofenceIntoSystem()
    logInfo("Geofence service registered successfully")
    result(nil)
  }

  // MARK: - FlutterStreamHandler
  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    self.eventSink = events

    // Đăng ký notification của BizBundle (scene add/edit/delete)
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleSceneListUpdate(_:)),
      name: NSNotification.Name("kNotificationSmartSceneListUpdate"),
      object: nil
    )
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleSceneSaved(_:)),
      name: NSNotification.Name("kNotificationSmartSceneSaved"),
      object: nil
    )
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleRecomDeleted(_:)),
      name: NSNotification.Name("kNotificationSmartSceneRecomDeleted"),
      object: nil
    )

    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    self.eventSink = nil
    NotificationCenter.default.removeObserver(self)
    return nil
  }

  // MARK: - Notifications -> EventChannel
  @objc private func handleSceneListUpdate(_ n: Notification) {
    sendEvent("scene_list_updated", nil)
  }

  @objc private func handleSceneSaved(_ n: Notification) {
    sendEvent("scene_saved", nil)
  }

  @objc private func handleRecomDeleted(_ n: Notification) {
    sendEvent("scene_recommend_deleted", nil)
  }

  // MARK: - Helpers
  private static let logger = OSLog(subsystem: "com.yourapp.scene", category: "TuyaScene")

  private func sendEvent(_ event: String, _ data: [String: Any]?) {
    DispatchQueue.main.async { [weak self] in
      guard let self = self, let sink = self.eventSink else { return }
      var payload: [String: Any] = ["event": event]
      if let d = data {
        payload.merge(d) { _, new in new }
      }
      sink(payload)
    }
  }

  private func logInfo(_ msg: String) {
    os_log("%{public}@", log: TuyaSmartSceneHandler.logger, type: .info, msg)
    print("[TuyaScene] \(msg)")
  }
}

// MARK: - Protocol implementations required by Scene UI BizBundle

extension TuyaSmartSceneHandler: ThingFamilyProtocol {
  func currentFamilyId() -> Int64 {
    // Trả về Home/Family ID hiện tại — đã set qua method "configure"
    return currentHomeId
  }

  /// Quyền để hoàn thành thao tác scene (tuỳ app bạn muốn cảnh báo UI hay không)
  func checkAdminAndRightLimit(alert: Bool) -> Bool {
    // Demo: cho phép tất cả; thực tế hãy kiểm tra role người dùng
    return true
  }

  // Một số SDK có thêm biến thể withHomeId — nếu có, bạn có thể forward về currentHomeId
  @objc(checkAdminAndRightLimit:withHomeId:)
  func checkAdminAndRightLimit(_ alert: Bool, withHomeId homeId: Int64) -> Bool {
    return true
  }
}

extension TuyaSmartSceneHandler: ThingSmartHouseIndexProtocol {
  func homeAdminValidation() -> Bool {
    // Demo: nếu cho phép non-admin edit thì trả YES; ngược lại kiểm tra role user
    return allowNonAdminEdit
  }
}

extension TuyaSmartSceneHandler: ThingSmartHomeDataProtocol {
  // Deprecated nhưng một số bundle vẫn gọi; trả về instance dựa trên currentHomeId
  func getCurrentHome() -> ThingSmartHome! {
    guard currentHomeId > 0 else {
      logInfo("Warning: getCurrentHome called with invalid homeId=\(currentHomeId)")
      return nil
    }
    return ThingSmartHome(homeId: currentHomeId)
  }
}

// MARK: - Geofencing Service Helper
// Note: We don't conform to ThingSmartGeofenceServiceProtocol - we just use it as a service
