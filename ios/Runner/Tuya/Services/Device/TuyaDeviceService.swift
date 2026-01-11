import Foundation
import ThingSmartActivatorKit
import ThingSmartBaseKit
import ThingSmartDeviceKit
import ThingSmartHomeKit

/// Service xử lý device pairing với Tuya SDK
class TuyaDeviceService {
  static let shared = TuyaDeviceService()

  private var activator: ThingSmartActivator?

  private init() {}

  // MARK: - Token Management

  /// Lấy token để pairing device
  /// - Parameters:
  ///   - homeId: ID của home
  ///   - completion: Callback trả về token hoặc error
  func getToken(
    homeId: Int64,
    completion: @escaping (Result<String, TuyaError>) -> Void
  ) {
    ThingSmartActivator.sharedInstance()?.getTokenWithHomeId(
      homeId,
      success: { token in
        completion(.success(token ?? ""))
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Failed to get token"
        completion(.failure(.getTokenFailed(message)))
      }
    )
  }

  // MARK: - QR Code Generation

  /// Tạo QR code string để pairing
  /// - Parameters:
  ///   - ssid: Tên WiFi
  ///   - password: Mật khẩu WiFi
  ///   - token: Token từ getToken
  ///   - completion: Callback trả về QR string hoặc error
  func generateQRCode(
    ssid: String,
    password: String,
    token: String,
    completion: @escaping (Result<String, TuyaError>) -> Void
  ) {
    let dictionary: [String: String] = [
      "s": ssid,
      "p": password,
      "t": token,
    ]
    do {
      let jsonData = try JSONSerialization.data(withJSONObject: dictionary, options: [])
      let jsonString = String(data: jsonData, encoding: .utf8) ?? ""
      completion(.success(jsonString))
    } catch {
      completion(
        .failure(.jsonError("Failed to generate QR code string: \(error.localizedDescription)")))
    }
  }

  // MARK: - Device Pairing Methods

  /// Bắt đầu pairing với QR Code mode
  /// - Parameters:
  ///   - ssid: Tên WiFi
  ///   - password: Mật khẩu WiFi
  ///   - token: Token pairing
  ///   - timeout: Timeout (default: 100 giây)
  ///   - delegate: Delegate để nhận callback
  ///   - completion: Callback kết quả
  func startPairingQRCode(
    ssid: String,
    password: String,
    token: String,
    timeout: TimeInterval = 100.0,
    delegate: ThingSmartActivatorDelegate,
    completion: @escaping (Result<Void, TuyaError>) -> Void
  ) {
    // Tạo instance của ThingSmartActivator
    activator = ThingSmartActivator.sharedInstance()
    activator?.delegate = delegate

    // Bắt đầu pairing với QR Code mode
    activator?.startConfigWiFi(
      .qrCode, ssid: ssid, password: password, token: token, timeout: timeout)

    completion(.success(()))
  }

  /// Bắt đầu pairing với EZ mode
  /// - Parameters:
  ///   - ssid: Tên WiFi
  ///   - password: Mật khẩu WiFi
  ///   - token: Token pairing
  ///   - timeout: Timeout (default: 100 giây)
  ///   - delegate: Delegate để nhận callback
  ///   - completion: Callback kết quả
  func startPairingEZ(
    ssid: String,
    password: String,
    token: String,
    timeout: TimeInterval = 100.0,
    delegate: ThingSmartActivatorDelegate,
    completion: @escaping (Result<Void, TuyaError>) -> Void
  ) {
    // Tạo instance của ThingSmartActivator
    activator = ThingSmartActivator.sharedInstance()
    activator?.delegate = delegate

    // Bắt đầu pairing với EZ mode
    activator?.startConfigWiFi(.EZ, ssid: ssid, password: password, token: token, timeout: timeout)

    completion(.success(()))
  }

  /// Bắt đầu pairing với AP mode
  /// - Parameters:
  ///   - ssid: Tên WiFi
  ///   - password: Mật khẩu WiFi
  ///   - token: Token pairing
  ///   - timeout: Timeout (default: 100 giây)
  ///   - delegate: Delegate để nhận callback
  ///   - completion: Callback kết quả
  func startPairingAP(
    ssid: String,
    password: String,
    token: String,
    timeout: TimeInterval = 100.0,
    delegate: ThingSmartActivatorDelegate,
    completion: @escaping (Result<Void, TuyaError>) -> Void
  ) {
    // Tạo instance của ThingSmartActivator
    activator = ThingSmartActivator.sharedInstance()
    activator?.delegate = delegate

    // Bắt đầu pairing với AP mode
    activator?.startConfigWiFi(.AP, ssid: ssid, password: password, token: token, timeout: timeout)

    completion(.success(()))
  }

  /// Dừng pairing
  /// - Parameter completion: Callback kết quả
  func stopPairing(completion: @escaping (Result<Void, TuyaError>) -> Void) {
    activator?.stopConfigWiFi()
    activator?.delegate = nil
    activator = nil
    completion(.success(()))
  }

  // MARK: - TuyaLink Device Binding

  /// Bind TuyaLink device trực tiếp từ QR code theo API mới
  /// - Parameters:
  ///   - qrCode: QR code string (URL)
  ///   - homeId: Home ID để bind device
  ///   - completion: Callback trả về kết quả binding

  // MARK: - NB-IoT Device Pairing

  /// Parse QR code để lấy device token cho NB-IoT device
  /// - Parameters:
  ///   - qrContent: Nội dung QR code
  ///   - completion: Callback trả về parsed data hoặc error
  func parseNBDeviceQRCode(
    qrContent: String,
    completion: @escaping (Result<[String: Any], TuyaError>) -> Void
  ) {
    ThingSmartActivator.parseQRCode(qrContent) { result in
      print("result:::::::::: \(result)")
      if let qrDict = result as? [String: Any] {
        completion(.success(qrDict))
      } else {
        completion(.failure(.jsonError("Failed to parse QR code data")))
      }
    } failure: { error in
      let message = error?.localizedDescription ?? "Failed to parse QR code"
      completion(.failure(.pairingFailed(message)))
    }
  }

  /// Bind NB-IoT device với cloud service
  /// - Parameters:
  ///   - deviceToken: Device token từ QR code (hid)
  ///   - timeZone: Time zone của device
  ///   - spaceId: Space ID (gid) của device
  ///   - completion: Callback trả về kết quả binding
  func bindNBDevice(
    deviceToken: String,
    timeZone: String,
    spaceId: Int64,
    completion: @escaping (Result<[String: Any], TuyaError>) -> Void
  ) {
    // Tạo request data
    let requestData = ThingSmartNBDeviceBindRequestData()
    requestData.hid = deviceToken
    requestData.timeZone = timeZone
    requestData.gid = spaceId

    // Tạo activator cho NB device
    let nbActivator = ThingSmartNBDeviceActivator()

    nbActivator.requestNBDeviceBind(withParam: requestData) { result in
      let responseDict: [String: Any] = [
        "success": true,
        "deviceId": result.devId ?? "",
        "deviceName": result.name ?? "",
        "message": "NB-IoT device bound successfully",
      ]
      completion(.success(responseDict))
    } failure: { error in
      let message = error?.localizedDescription ?? "Failed to bind NB-IoT device"
      completion(.failure(.pairingFailed(message)))
    }
  }

  // MARK: - Utility Methods

  /// Chuyển đổi device model thành dictionary
  /// - Parameter deviceModel: ThingSmartDeviceModel
  /// - Returns: Dictionary chứa thông tin device
  static func deviceModelToDictionary(_ deviceModel: ThingSmartDeviceModel) -> [String: Any] {
    return [
      "success": true,
      "deviceId": deviceModel.devId ?? "",
      "deviceName": deviceModel.name ?? "",
      "deviceIcon": deviceModel.iconUrl ?? "",
      "isOnline": deviceModel.isOnline,
      "productId": deviceModel.productId ?? "",
      "category": deviceModel.category ?? "",
    ]
  }

  /// Tạo error data cho pairing failed
  /// - Parameter error: Error object
  /// - Returns: Dictionary chứa error info
  static func createErrorData(from error: Error) -> [String: Any] {
    return [
      "success": false,
      "error": error.localizedDescription,
      "errorCode": (error as NSError).code,
    ]
  }
}
