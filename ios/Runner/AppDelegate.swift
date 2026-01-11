import AVFoundation
//import FBSDKCoreKit
import Flutter
import ThingCloudStorageDebugger
import ThingModuleManager
import ThingSmartBaseKit
import ThingSmartBusinessExtensionKit
import ThingSmartCameraKit
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate {

  // ✅ Track registered plugins để tránh duplicate
  private var registeredPlugins: Set<String> = []

  // ✅ Track observers để cleanup
  private var observers: [NSObjectProtocol] = []

  // ✅ Lưu registrar để dùng lại
  private var authRegistrar: FlutterPluginRegistrar?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {

    // ✅ 1. Register Flutter plugins TRƯỚC
    GeneratedPluginRegistrant.register(with: self)

    // ✅ 2. Setup Audio Session for background audio (Required by Apple for audio background mode)
    //    setupAudioSession()

    // ✅ 3. Setup SIGPIPE handler
    setupSignalHandling()

    // ✅ 4. Init Facebook SDK CHỈ 1 LẦN
    //    ApplicationDelegate.shared.application(
    //      application,
    //      didFinishLaunchingWithOptions: launchOptions
    //    )

    // ✅ 5. Register handlers
    registerEssentialHandlers()

    // ✅ 6. Call super TRƯỚC để Flutter engine khởi tạo xong
    let result = super.application(application, didFinishLaunchingWithOptions: launchOptions)

    // ✅ 7. Init Tuya SDK SAU khi super đã hoàn thành
    initializeTuyaSDK()

    // ✅ 7. Register additional handlers sau một chút
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
      self?.registerAdditionalHandlers()

      // ✅ 8. Launch Call Service globally (Lightweight listener)
      // TuyaTwoWayCallService.shared.launchService() // 👈 Disabled to use BizBundle
    }

    return result
  }

  // ✅ Handle Remote Notifications for Tuya Call
  override func application(
    _ application: UIApplication,
    didReceiveRemoteNotification userInfo: [AnyHashable: Any],
    fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void
  ) {
    print("📬 AppDelegate: Received remote notification: \(userInfo)")

    // Pass notification to Tuya Call Service
    // TuyaTwoWayCallService.shared.handlePushMessage(userInfo) // 👈 Disabled to use BizBundle

    // Pass to other handlers if needed (e.g. TuyaPushMessageHandler)
    // ...

    super.application(
      application, didReceiveRemoteNotification: userInfo, fetchCompletionHandler: completionHandler
    )

    completionHandler(.newData)
  }

  // ✅ Register for Push Notifications
  override func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
  ) {
    let token = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()

    // ✅ CRITICAL: Register device token with Tuya SDK (Required by Tuya docs)
    ThingSmartSDK.sharedInstance().deviceToken = deviceToken

    super.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
  }

  override func application(
    _ application: UIApplication,
    didFailToRegisterForRemoteNotificationsWithError error: Error
  ) {
    print("❌ AppDelegate: Failed to register for push notifications: \(error.localizedDescription)")
  }

  // MARK: - Cleanup
  deinit {
    // Remove all observers
    observers.forEach { observer in
      NotificationCenter.default.removeObserver(observer)
    }
    observers.removeAll()

    // Remove named observer
    NotificationCenter.default.removeObserver(self)
  }

  // MARK: - Facebook URL Handling
  //  override func application(
  //    _ app: UIApplication,
  //    open url: URL,
  //    options: [UIApplication.OpenURLOptionsKey: Any] = [:]
  //  ) -> Bool {
  //    ApplicationDelegate.shared.application(
  //      app,
  //      open: url,
  //      sourceApplication: options[UIApplication.OpenURLOptionsKey.sourceApplication] as? String,
  //      annotation: options[UIApplication.OpenURLOptionsKey.annotation]
  //    )
  //    return super.application(app, open: url, options: options)
  //  }

  // ✅ Setup Audio Session for Background Audio
  // Required by Apple when declaring 'audio' in UIBackgroundModes
  //  private func setupAudioSession() {
  //    do {
  //      let audioSession = AVAudioSession.sharedInstance()
  //
  //      // Set category to playAndRecord to support:
  //      // 1. Playing audio from camera (live stream audio)
  //      // 2. Recording audio for two-way talk
  //      // 3. Background audio playback
  //      try audioSession.setCategory(
  //        .playAndRecord,
  //        mode: .videoChat,
  //        options: [.mixWithOthers, .allowBluetooth, .defaultToSpeaker]
  //      )
  //
  //      // Activate the audio session
  //      try audioSession.setActive(true)
  //    } catch {
  //      print("❌ Failed to setup Audio Session: \(error.localizedDescription)")
  //    }
  //  }

  // ✅ Setup signal handling an toàn
  private func setupSignalHandling() {
    signal(SIGPIPE, SIG_IGN)  // Ignore SIGPIPE thay vì custom handler
  }

  // ✅ Tách riêng Tuya SDK initialization
  private func initializeTuyaSDK() {
    let appKey = "dpgj7esmef7h9xkmqmjw"
    let secretKey = "ysfujxeme8nxdxv49wx95ngpujm83t4r"

    ThingSmartSDK.sharedInstance().debugMode = false
    ThingSmartSDK.sharedInstance().start(withAppKey: appKey, secretKey: secretKey)
    ThingSmartBusinessExtensionConfig.setupConfig()
    ThingModuleManager.sharedInstance().loadConfig()

    print("✅ Tuya SDK initialized with appKey: \(appKey)")

    // ✅ Request push notification permission
    requestPushNotificationPermission()
  }

  // ✅ Request push notification permission
  private func requestPushNotificationPermission() {
    let center = UNUserNotificationCenter.current()
    center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
      if let error = error {
        print("❌ Failed to request push permission: \(error.localizedDescription)")
        return
      }

      if granted {
        print("✅ Push notification permission granted")
        DispatchQueue.main.async {
          UIApplication.shared.registerForRemoteNotifications()
        }
      } else {
        print("⚠️ Push notification permission denied")
      }
    }
  }

  private func registerEssentialHandlers() {
    // ✅ Register Auth handler với duplicate check VÀ LƯU REGISTRAR
    registerPluginSafely("tuya_auth") { [weak self] registrar in
      self?.authRegistrar = registrar  // ✅ Lưu lại để dùng sau
      TuyaAuthHandler.register(with: registrar)
    }

    // ✅ Register Playback handler - CHỈ 1 LẦN
    registerPluginSafely("tuya_playback") { registrar in
      TuyaPlaybackHandler.register(with: registrar)
      print("✅ TuyaPlaybackHandler registered")
    }

    registerPluginSafely("tuya_playback_view") { registrar in
      let factory = TuyaPlaybackViewFactory(messenger: registrar.messenger())
      registrar.register(factory, withId: "tuya_playback_view")
      print("✅ TuyaPlaybackViewFactory registered")
    }

    // ✅ Register Cloud Playback handler
    registerPluginSafely("tuya_cloud_playback") { registrar in
      TuyaCloudPlaybackHandler.register(with: registrar)
      print("✅ TuyaCloudPlaybackHandler registered")
    }

    registerPluginSafely("tuya_cloud_playback_view") { registrar in
      let factory = TuyaCloudPlaybackViewFactory(messenger: registrar.messenger())
      registrar.register(factory, withId: "tuya_cloud_playback_view")
      print("✅ TuyaCloudPlaybackViewFactory registered")
    }

    registerPluginSafely("tuya_timeline_view") { registrar in
      let factory = TuyaTimelineViewFactory(messenger: registrar.messenger())
      registrar.register(factory, withId: "tuya_timeline_view")
    }

    registerPluginSafely("tuya_device_sharing_ui") { registrar in
      TuyaDeviceSharingUIHandler.register(with: registrar)
    }

    registerPluginSafely("tuya_alert_message") { registrar in
      TuyaAlertMessageHandler.register(with: registrar)
    }

    registerPluginSafely("wifi_service") { registrar in
      WiFiMethodChannelHandler.register(with: registrar)
    }

    // ✅ Register Mall handler
    registerPluginSafely("tuya_mall") { registrar in
      TuyaMallHandler.register(with: registrar)
    }

    // ✅ Session invalid listener với weak self
    let observer = NotificationCenter.default.addObserver(
      forName: NSNotification.Name(rawValue: "ThingSmartUserNotificationUserSessionInvalid"),
      object: nil,
      queue: .main
    ) { [weak self] _ in
      self?.sessionInvalid()
    }
    observers.append(observer)
  }

  private func registerAdditionalHandlers() {

    registerPluginSafely("tuya_multi_camera") { registrar in
      TuyaMultiCameraPlugin.register(with: registrar)
    }

    // Encrypted Image PlatformView
    registerPluginSafely("tuya_encrypted_image_view") { registrar in
      let factory = EncryptedImageViewFactory(messenger: registrar.messenger())
      registrar.register(factory, withId: "tuya_encrypted_image_view")
    }

    registerPluginSafely("tuya_user_profile") { registrar in
      TuyaUserProfileHandler.register(with: registrar)
    }

    registerPluginSafely("device_share_link_channel") { registrar in
      DeviceShareLinkHandler.register(with: registrar)
    }

    registerPluginSafely("tuya_device_pairing") { registrar in
      TuyaDevicePairingHandler.register(with: registrar)
    }

    registerPluginSafely("tuya_home") { registrar in
      TuyaHomeHandler.register(with: registrar)
    }

    registerPluginSafely("tuya_scene") { registrar in
      TuyaSmartSceneHandler.register(with: registrar)
    }

    registerPluginSafely("tuya_camera") { registrar in
      TuyaCameraHandler.register(with: registrar)
    }

    registerPluginSafely("tuya_device_camera") { registrar in
      TuyaDeviceInfoHandler.register(with: registrar)
    }

    registerPluginSafely("tuya_ptz_control") { registrar in
      TuyaPtzHandler.register(with: registrar)
    }

    // registerPluginSafely("tuya_ptz_preset") { registrar in
    //   TuyaPtzPresetHandler.register(with: registrar)
    // }

    registerPluginSafely("tuya_bluetooth_scanner") { registrar in
      TuyaBluetoothHandler.register(with: registrar)
    }

    registerPluginSafely("tuya_audio_talk_control") { registrar in
      TuyaVideoControlHandler.register(with: registrar)
    }

    registerPluginSafely("tuya_cloud_storage") { registrar in
      TuyaCloudStorageHandler.register(with: registrar)
    }

    registerPluginSafely("notifications_channel") { registrar in
      TuyaNotificationsHandler.register(with: registrar)
    }

    registerPluginSafely("tuya_push_message") { registrar in
      TuyaPushMessageHandler.register(with: registrar)
    }

    // ✅ Video calls now fully handled by TuyaTwoWayCallService (native-only)
    // No Flutter bridge needed - all UI is native Swift

    // Register Cloud Storage Debugger handler inline
    registerPluginSafely("tuya_cloud_storage_debugger") { [weak self] registrar in
      let channel = FlutterMethodChannel(
        name: "tuya_cloud_storage_debugger",
        binaryMessenger: registrar.messenger()
      )

      channel.setMethodCallHandler { [weak self] (call, result) in
        switch call.method {
        case "openDebugger":
          self?.handleOpenDebugger(call: call, result: result)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }

  @objc func sessionInvalid() {
    // ✅ Dùng registrar đã lưu thay vì gọi lại
    guard let registrar = authRegistrar else {
      print("⚠️ Auth registrar not available")
      return
    }

    let channel = FlutterMethodChannel(
      name: TuyaAuthHandler.channelName,
      binaryMessenger: registrar.messenger()
    )
    channel.invokeMethod("sessionInvalid", arguments: nil)
  }

  // ✅ App lifecycle handling cho camera stream
  override func applicationDidBecomeActive(_ application: UIApplication) {
    super.applicationDidBecomeActive(application)

    // ✅ Facebook App Events - Tracking app installs & opens
    //    AppEvents.shared.activateApp()

    NotificationCenter.default.post(
      name: NSNotification.Name("AppDidBecomeActive"),
      object: nil
    )
  }

  override func applicationWillResignActive(_ application: UIApplication) {
    super.applicationWillResignActive(application)

    NotificationCenter.default.post(
      name: NSNotification.Name("AppWillResignActive"),
      object: nil
    )
  }

  override func applicationDidEnterBackground(_ application: UIApplication) {
    super.applicationDidEnterBackground(application)
    print("📱 App entered background")
  }

  override func applicationWillEnterForeground(_ application: UIApplication) {
    super.applicationWillEnterForeground(application)
    print("📱 App will enter foreground - preparing camera restore")
  }

  // ✅ Helper methods để track plugin registration
  private func isPluginRegistered(_ pluginKey: String) -> Bool {
    return registeredPlugins.contains(pluginKey)
  }

  private func markPluginAsRegistered(_ pluginKey: String) {
    registeredPlugins.insert(pluginKey)
  }

  private func registerPluginSafely(
    _ pluginKey: String,
    registration: @escaping (FlutterPluginRegistrar) -> Void
  ) {
    guard let registrar = self.registrar(forPlugin: pluginKey) else {
      print("⚠️ Cannot get registrar for plugin: \(pluginKey)")
      return
    }

    guard !isPluginRegistered(pluginKey) else {
      print("⚠️ Plugin already registered: \(pluginKey)")
      return
    }

    registration(registrar)
    markPluginAsRegistered(pluginKey)
    print("✅ Registered plugin: \(pluginKey)")
  }

  // MARK: - Cloud Storage Debugger Handler
  private func handleOpenDebugger(call: FlutterMethodCall, result: @escaping FlutterResult) {
    DispatchQueue.main.async { [weak self] in
      guard let self = self else {
        result(
          FlutterError(
            code: "DEALLOCATED",
            message: "AppDelegate was deallocated",
            details: nil
          ))
        return
      }

      // ✅ Lấy root FlutterViewController
      guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
        let window = windowScene.windows.first,
        let rootVC = window.rootViewController
      else {
        result(
          FlutterError(
            code: "NO_CONTROLLER",
            message: "Cannot find rootViewController",
            details: nil
          ))
        return
      }

      // ✅ Luôn tạo một nav controller mới chỉ cho Debugger
      let navController = UINavigationController()

      // ✅ Present navController modally để không ảnh hưởng Flutter
      rootVC.present(navController, animated: true) {
        // ✅ Lấy homeId (deviceSpaceId)
        let homeId: Int64 = 600_841_642

        // ✅ Mở Cloud Storage Debugger trên navController
        ThingCloudStorageDebugger.sharedInstance().start(
          withDeviceSpaceId: homeId,
          navigationController: navController
        )

        result([
          "success": true,
          "message": "Cloud Storage Debugger opened successfully with homeId: \(homeId)",
        ])
      }
    }
  }
}
