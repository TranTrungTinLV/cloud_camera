//
//  TuyaBluetoothHandler.swift
//  Runner
//
//  Tạo bởi Hoang Quoc Huy vào 2025/07/08.
//  Xử lý kết nối và ghép nối thiết bị Bluetooth Tuya
//

import Flutter
import ThingSmartActivatorKit
import ThingSmartBLECoreKit
import ThingSmartBLEKit
import ThingSmartBaseKit
import ThingSmartDeviceKit
import ThingSmartHomeKit
import UIKit

class TuyaBluetoothHandler: NSObject, FlutterPlugin {

  // MARK: - Tên các kênh giao tiếp với Flutter
  static let channelName = "tuya_bluetooth_scanner"
  static let deviceEventChannelName = "tuya_device_pairing_event"
  static let stateEventChannelName = "bluetooth_state_changes"
  static let pairingResultChannelName = "tuya_device_pairing_result"

  // MARK: - Các kênh giao tiếp Flutter
  private var methodChannel: FlutterMethodChannel?
  private var deviceEventChannel: FlutterEventChannel?
  private var stateEventChannel: FlutterEventChannel?
  private var pairingResultEventChannel: FlutterEventChannel?

  // MARK: - Event sinks để gửi dữ liệu về Flutter
  internal var deviceEventSink: FlutterEventSink?
  internal var stateEventSink: FlutterEventSink?
  internal var pairingResultEventSink: FlutterEventSink?
  // MARK: - Quản lý Tuya SDK
  private let bleManager = ThingSmartBLEManager.sharedInstance()

  // Activator cho thiết bị combo (BLE + WiFi)
  private var comboActivator: ThingSmartBLEWifiActivator?

  // MARK: - Trạng thái ghép nối
  private var pairingResult: FlutterResult?  // Kết quả trả về Flutter
  private var pairingUUID: String?  // UUID thiết bị đang ghép nối
  private var pairingProductKey: String?  // Product key thiết bị
  private var pairingHomeId: Int64?  // ID nhà trong Tuya
  private var timeoutTimer: Timer?  // Timer timeout cho ghép nối

  // MARK: - Khởi tạo
  override init() {
    super.init()
    // Thiết lập delegate sớm để nhận các sự kiện BLE
    bleManager.delegate = self
  }

  // MARK: - Đăng ký plugin với Flutter
  static func register(with registrar: FlutterPluginRegistrar) {
    let instance = TuyaBluetoothHandler()

    // Kênh method để xử lý các lệnh từ Flutter
    instance.methodChannel = FlutterMethodChannel(
      name: channelName,
      binaryMessenger: registrar.messenger()
    )
    registrar.addMethodCallDelegate(instance, channel: instance.methodChannel!)

    // Kênh event để gửi thông tin thiết bị được tìm thấy
    instance.deviceEventChannel = FlutterEventChannel(
      name: deviceEventChannelName,
      binaryMessenger: registrar.messenger()
    )
    instance.deviceEventChannel?.setStreamHandler(instance)

    // Kênh event để gửi trạng thái Bluetooth
    instance.stateEventChannel = FlutterEventChannel(
      name: stateEventChannelName,
      binaryMessenger: registrar.messenger()
    )
    instance.stateEventChannel?.setStreamHandler(TuyaBluetoothStateHandler(instance))

    instance.pairingResultEventChannel = FlutterEventChannel(
      name: pairingResultChannelName,
      binaryMessenger: registrar.messenger()
    )
    instance.pairingResultEventChannel?.setStreamHandler(
      PairingResultStreamHandler(handler: instance))
  }

  // MARK: - Xử lý các lệnh từ Flutter
  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "isBluetoothEnabled":
      // Kiểm tra trạng thái Bluetooth
      let isOn = bleManager.isPoweredOn
      result(isOn)
      stateEventSink?(isOn)

    case "startBleScan":
      // Bắt đầu quét thiết bị BLE
      let args = call.arguments as? [String: Any]
      let scanType = args?["scanType"] as? Int ?? 1
      let clearCache = args?["clearCache"] as? Bool ?? true
      let tuyaScanType: ThingBLEScanType = (scanType == 2) ? .qrCode : .noraml
      bleManager.startListening(with: tuyaScanType, cacheStatu: clearCache)
      result(true)

    case "stopBleScan":
      // Dừng quét thiết bị BLE
      bleManager.stopListening(true)
      result(true)

    case "startPairingDeviceBluetooth":
      // Bắt đầu ghép nối thiết bị combo (BLE + WiFi)
      handleStartPairingComboDevice(call: call, result: result)

    case "disconnectDevice":
      // Ngắt kết nối thiết bị
      result(true)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - Xử lý ghép nối thiết bị combo (BLE + WiFi)
  private func handleStartPairingComboDevice(
    call: FlutterMethodCall, result: @escaping FlutterResult
  ) {
    // Lấy các tham số từ Flutter (bỏ lấy homeId)
    guard let args = call.arguments as? [String: Any],
      let uuid = args["uuid"] as? String,
      let productId = args["productId"] as? String,
      let ssid = args["ssid"] as? String,
      let password = args["password"] as? String
    else {
      result(
        FlutterError(
          code: "INVALID_ARGUMENTS", message: "Thiếu tham số cần thiết cho combo device",
          details: nil))
      return
    }
    // Lưu trạng thái ghép nối
    self.pairingResult = result
    self.pairingUUID = uuid
    self.pairingProductKey = productId
    // self.pairingHomeId sẽ được gán sau khi lấy được homeId

    // Hàm thực hiện pairing sau khi đã có homeId
    func startPairingWithHomeId(_ homeId: Int64) {
      self.pairingHomeId = homeId
      self.comboActivator = ThingSmartBLEWifiActivator.sharedInstance()
      self.comboActivator?.bleWifiDelegate = self
      self.timeoutTimer = Timer.scheduledTimer(withTimeInterval: 120.0, repeats: false) {
        [weak self] _ in
        self?.handlePairingTimeout()
      }
      self.comboActivator?.startConfigBLEWifiDevice(
        withUUID: uuid,
        homeId: homeId,
        productId: productId,
        ssid: ssid,
        password: password,
        timeout: 120.0,
        success: {
          print("📡 Bắt đầu ghép nối BLE+WiFi thành công")
        },
        failure: {
          print("❌ Lỗi khi bắt đầu ghép nối BLE+WiFi")
          self.resetPairingState()
        }
      )
    }

    // Lấy homeId hiện tại hoặc tạo home mặc định nếu chưa có
    TuyaHomeService.shared.getHomeListWithDevices { serviceResult in
      switch serviceResult {
      case .success(let homeList):
        if let firstHome = homeList.first, let homeId = firstHome["homeId"] as? Int64 {
          let length = homeList.count
          print("Số lượng homeList: \(length)")
          // Có home, dùng homeId này
          startPairingWithHomeId(homeId)
        } else {
          // Không có home, tạo home mặc định
          TuyaHomeService.shared.createHome(
            homeName: "My Home",
            geoName: "Default",
            rooms: [],
            latitude: 0.0,
            longitude: 0.0
          ) { createResult in
            switch createResult {
            case .success(let newHomeId):
              startPairingWithHomeId(newHomeId)
            case .failure(let error):
              result(
                FlutterError(
                  code: "CREATE_HOME_FAILED",
                  message: "Không thể tạo home mặc định: \(error)",
                  details: nil
                ))
            }
          }
        }
      case .failure(let error):
        result(
          FlutterError(
            code: "GET_HOME_LIST_FAILED",
            message: "Không thể lấy danh sách home: \(error)",
            details: nil
          ))
      }
    }
  }

  // MARK: - Xử lý timeout ghép nối
  private func handlePairingTimeout() {
    guard pairingResult != nil else { return }

    // Dừng quá trình discover
    comboActivator?.stopDiscover()

    // Trả về lỗi timeout
    pairingResult?(
      FlutterError(
        code: "COMBO_PAIRING_TIMEOUT",
        message: "Ghép nối thiết bị combo timeout sau 120s",
        details: nil))

    resetPairingState()
  }

  // MARK: - Hoàn thành ghép nối thành công
  private func completePairing(_ deviceModel: ThingSmartDeviceModel, method: String) {
    print("✅ Ghép nối combo thành công bằng phương thức: \(method)")

    // Tạo thông tin thiết bị trả về Flutter
    let info: [String: Any] = [
      "deviceId": deviceModel.devId ?? "",
      "deviceName": deviceModel.name ?? "Camera Device",
      "iconUrl": deviceModel.iconUrl ?? "",
      "latitude": deviceModel.latitude ?? 0.0,
      "longitude": deviceModel.longitude ?? 0.0,
      "success": true,
      "pairingMethod": method,
      "status": "success",
    ]

    // Trả về kết quả thành công
    pairingResultEventSink?(info)
    pairingResult?(info)
    resetPairingState()
  }

  // MARK: - Reset trạng thái ghép nối
  private func resetPairingState() {
    // Hủy timer timeout
    timeoutTimer?.invalidate()
    timeoutTimer = nil

    // Dừng và reset combo activator
    comboActivator?.stopDiscover()
    comboActivator?.bleWifiDelegate = nil
    comboActivator = nil

    // Xóa trạng thái ghép nối
    pairingResult = nil
    pairingUUID = nil
    pairingProductKey = nil
    pairingHomeId = nil
  }
}

// MARK: - Xử lý event stream từ Flutter
extension TuyaBluetoothHandler: FlutterStreamHandler {
  func onListen(withArguments _: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    // Lưu event sink để gửi dữ liệu thiết bị về Flutter
    deviceEventSink = events
    return nil
  }

  func onCancel(withArguments _: Any?) -> FlutterError? {
    // Xóa event sink khi Flutter hủy listening
    deviceEventSink = nil
    stateEventSink = nil
    return nil
  }
}

// MARK: - Delegate xử lý sự kiện BLE từ Tuya SDK
extension TuyaBluetoothHandler: ThingSmartBLEManagerDelegate {

  // Được gọi khi tìm thấy thiết bị BLE
  func didDiscoveryDevice(withDeviceInfo deviceInfo: ThingBLEAdvModel) {
    // Tạo dữ liệu thiết bị để gửi về Flutter
    let deviceData: [String: Any] = [
      "uuid": deviceInfo.uuid ?? "",
      "productId": deviceInfo.productId ?? "",
      "mac": deviceInfo.mac ?? "",
      "isActive": deviceInfo.isActive,
      "bleType": deviceInfo.bleType.rawValue,
      "isSupport5G": deviceInfo.isSupport5G,
      "bleProtocolVersion": deviceInfo.bleProtocolV,
      "isQRCodeDevice": deviceInfo.isQRCodeDevice,
      "isSupportMultiUserShare": deviceInfo.isSupportMultiUserShare,
      "isRoaming": deviceInfo.isRoaming,
      "isSupportQueryWifiList": deviceInfo.isSupportQueryWifiList,
      "isBeaconWiFi": deviceInfo.isBeaconWiFi,
      "isSupportPegasus": deviceInfo.isSupportPegasus,
      "communicationCapability": deviceInfo.bleCommunicationCapability.rawValue,
      "deviceType": "combo",  // Loại thiết bị combo
      "isActivated": deviceInfo.isActive,
    ]

    // Gửi dữ liệu thiết bị về Flutter
    if let eventSink = deviceEventSink {
      eventSink(deviceData)
      print("✅ Đã gửi dữ liệu thiết bị combo về Flutter: \(deviceInfo.uuid ?? "không xác định")")
    } else {
      print(
        "⚠️ Event sink null, không gửi được dữ liệu thiết bị: \(deviceInfo.uuid ?? "không xác định")"
      )
    }
  }

  // Được gọi khi trạng thái Bluetooth thay đổi
  func bluetoothDidUpdateState(_ isPoweredOn: Bool) {
    stateEventSink?(isPoweredOn)
  }
}

// MARK: - Delegate xử lý ghép nối combo (BLE + WiFi)
extension TuyaBluetoothHandler: ThingSmartBLEWifiActivatorDelegate {

  // Được gọi khi nhận được kết quả ghép nối thiết bị combo
  func bleWifiActivator(
    _ activator: ThingSmartBLEWifiActivator,
    didReceiveBLEWifiConfigDevice deviceModel: ThingSmartDeviceModel?, error: Error?
  ) {
    // Hủy timer timeout
    timeoutTimer?.invalidate()
    timeoutTimer = nil

    if let error = error {
      // Có lỗi trong quá trình ghép nối
      let errorMap: [String: Any] = [
        "success": false,
        "errorMessage": error.localizedDescription,
        "errorCode": "COMBO_PAIRING_ERROR",
        "status": "failed",
      ]
      pairingResultEventSink?(errorMap)
      pairingResult?(errorMap)
      resetPairingState()
    } else if let deviceModel = deviceModel {
      // Ghép nối thành công
      completePairing(deviceModel, method: "combo_ble_wifi")
    } else {
      // Trạng thái không xác định
      let errorMap: [String: Any] = [
        "success": false,
        "errorMessage": "Trạng thái ghép nối combo không xác định",
        "errorCode": "UNKNOWN_COMBO_STATE",
        "status": "failed",
      ]
      pairingResultEventSink?(errorMap)
      pairingResult?(errorMap)
      resetPairingState()
    }
  }

  // Được gọi khi thiết bị không trong trạng thái config
  func bleWifiActivator(
    _ activator: ThingSmartBLEWifiActivator, notConfigStateWithError error: Error
  ) {
    if pairingResult != nil {
      pairingResult?(
        FlutterError(
          code: "DEVICE_NOT_CONFIG_STATE",
          message: "Thiết bị không trong trạng thái config: \(error.localizedDescription)",
          details: nil))
      resetPairingState()
    }
  }

  // Được gọi khi quét danh sách WiFi
  func bleWifiActivator(
    _ activator: ThingSmartBLEWifiActivator, didScanWifiList wifiList: [Any], uuid: String,
    error: Error?
  ) {
    if let error = error {
      print("⚠️ Lỗi quét WiFi: \(error.localizedDescription)")
    } else {
      print("📶 Đã quét được \(wifiList.count) mạng WiFi cho thiết bị \(uuid)")
    }
  }
}

// MARK: - Xử lý event stream cho trạng thái Bluetooth
class TuyaBluetoothStateHandler: NSObject, FlutterStreamHandler {
  private weak var bluetoothHandler: TuyaBluetoothHandler?

  init(_ handler: TuyaBluetoothHandler) {
    self.bluetoothHandler = handler
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    // Lưu event sink để gửi trạng thái Bluetooth
    bluetoothHandler?.stateEventSink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    // Xóa event sink khi Flutter hủy listening
    bluetoothHandler?.stateEventSink = nil
    return nil
  }
}
class PairingResultStreamHandler: NSObject, FlutterStreamHandler {
  weak var handler: TuyaBluetoothHandler?
  init(handler: TuyaBluetoothHandler) {
    self.handler = handler
  }
  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    handler?.pairingResultEventSink = events
    return nil
  }
  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    handler?.pairingResultEventSink = nil
    return nil
  }
}
