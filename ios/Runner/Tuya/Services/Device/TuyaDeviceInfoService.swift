//
//  TuyaDeviceInfoService.swift
//  Runner
//
//  Tạo bởi Hoang Quoc Huy vào 2025/06/18.
//
import Foundation
import ThingSmartDeviceKit
import ThingSmartHomeKit

/// Service để lấy thông tin chi tiết thiết bị từ Tuya SDK
class TuyaDeviceInfoService: NSObject, ThingSmartDeviceDelegate {
  static let shared = TuyaDeviceInfoService()

  // Dictionary để lưu trữ completion callbacks cho từng deviceId
  private var wifiSignalCompletions: [String: (Result<String, TuyaError>) -> Void] = [:]
  private var wifiSignalDevices: [String: ThingSmartDevice] = [:]

  private override init() {
    super.init()
  }

  // MARK: - Device Information Methods

  /// Lấy thông tin chi tiết thiết bị theo devId
  /// - Parameters:
  ///   - devId: ID của thiết bị
  ///   - completion: Callback trả về thông tin thiết bị hoặc error
  func getDeviceById(
    devId: String,
    completion: @escaping (Result<[String: Any], TuyaError>) -> Void
  ) {
    print("🔍 Fetching device with ID: \(devId)")

    guard let device = ThingSmartDevice(deviceId: devId) else {
      let errorMessage = "❌ Device not found with ID: \(devId)"
      print(errorMessage)
      completion(.failure(.deviceNotFound(errorMessage)))
      return
    }

    let deviceModel = device.deviceModel
    // print("✅ Found device: \(deviceModel.name ?? "Unnamed")")

    // // 🔍 LOG CHI TIẾT THÔNG TIN THIẾT BỊ
    // print("\n" + String(repeating: "=", count: 60))
    // print("DEVICE INFORMATION DETAILS")
    // print(String(repeating: "=", count: 60))
    // print("Device ID: \(deviceModel.devId ?? "N/A")")
    // print("Name: \(deviceModel.name ?? "N/A")")
    // print("Product ID: \(deviceModel.productId ?? "N/A")")
    // print("Category: \(deviceModel.category ?? "N/A") / Code: \(deviceModel.categoryCode ?? "N/A")")
    // print("IP: \(deviceModel.ip ?? "N/A")")
    // print("MAC: \(deviceModel.mac ?? "N/A")")
    // print("UUID: \(deviceModel.uuid ?? "N/A")")
    // print("Timezone: \(deviceModel.timezoneId ?? "N/A")")
    // print("Location: Lat=\(deviceModel.latitude ?? "N/A"), Long=\(deviceModel.longitude ?? "N/A")")
    // print("\n--- VERSION INFO ---")
    // print("Firmware (verSw): \(deviceModel.verSw ?? "NOT AVAILABLE")")
    // print("Product Ver: \(deviceModel.productVer ?? "N/A")")
    // print("\n--- STATUS ---")
    // print("Online: \(deviceModel.isOnline)")
    // print("Cloud Online: \(deviceModel.isCloudOnline)")
    // print("Local Online: \(deviceModel.isLocalOnline)")
    // print("Shared: \(deviceModel.isShare)")
    // print(String(repeating: "=", count: 60) + "\n")

    // Tạo dictionary chứa thông tin chi tiết thiết bị
    var deviceInfo: [String: Any] = [:]

    // Log tất cả thông tin cơ bản
    let baseInfo: [String: Any] = [
      "devId": deviceModel.devId ?? "",
      "name": deviceModel.name ?? "",
      "iconUrl": deviceModel.iconUrl ?? "",
      "isOnline": deviceModel.isOnline,
      "isCloudOnline": deviceModel.isCloudOnline,
      "isLocalOnline": deviceModel.isLocalOnline,
      "isShare": deviceModel.isShare,
      "productId": deviceModel.productId ?? "",
      "category": deviceModel.category ?? "",
      "categoryCode": deviceModel.categoryCode ?? "",
      "ip": deviceModel.ip ?? "",
      "mac": deviceModel.mac ?? "",
      "uuid": deviceModel.uuid ?? "",
      "timezoneId": deviceModel.timezoneId ?? "",
      "nodeId": deviceModel.nodeId ?? "",
      "parentId": deviceModel.parentId ?? "",
      "homeDisplayOrder": deviceModel.homeDisplayOrder,
      "sharedTime": deviceModel.sharedTime,
      "accessType": deviceModel.accessType,
      "schema": deviceModel.schema ?? "",
      "cadv": deviceModel.cadv ?? "",
      "productVer": deviceModel.productVer ?? "",
      "uiName": deviceModel.uiName ?? "",
      "uiId": deviceModel.uiId ?? "",
      "pv": deviceModel.pv ?? "",
      "verSw": deviceModel.verSw ?? "",  // 🆕 Firmware version
      "latitude": deviceModel.latitude ?? "",
      "longitude": deviceModel.longitude ?? "",
      "supportGroup": deviceModel.supportGroup,
      "gwType": deviceModel.gwType ?? "",
      "dpName": deviceModel.dpName ?? "",
    ]

    // In log từng phần thông tin
    baseInfo.forEach { key, value in
      deviceInfo[key] = value
    }

    deviceInfo["localKey"] = deviceModel.localKey ?? ""
    deviceInfo["devKey"] = deviceModel.devKey ?? ""

    // Xử lý DPS (Device Properties)
    let dps = deviceModel.dps ?? [:]
    print("\n--- DEVICE PROPERTIES (DPS) ---")
    if dps.isEmpty {
      print("⚠️ No DPS data available")
    } else {
      print("📊 Total DPS: \(dps.count)")
      dps.forEach { print("  DP[\($0.key)]: \($0.value)") }
    }
    deviceInfo["dps"] = dps

    // In toàn bộ deviceInfo dạng JSON để debug
    print("\n--- FULL DEVICE INFO (JSON) ---")
    do {
      let jsonData = try JSONSerialization.data(withJSONObject: deviceInfo, options: .prettyPrinted)
      if let jsonString = String(data: jsonData, encoding: .utf8) {
        print(jsonString)
      }
    } catch {
      print("❌ Failed to convert device info to JSON: \(error)")
    }
    print(String(repeating: "=", count: 60) + "\n")

    completion(.success(deviceInfo))
  }
  // MARK: Set DP Value
  func setDpValue(deviceId: String, dpCode: Int, value: Bool, completion: @escaping (Bool) -> Void)
  {
    guard let device = ThingSmartDevice(deviceId: deviceId) else {
      completion(false)
      return
    }
    let dpKey = "\(dpCode)"
    let dpValue = [dpKey: value]
    device.publishDps(
      dpValue,
      success: {
        completion(true)
        print("✅ set dps success: \(dpValue)")
      },
      failure: { error in
        completion(false)
        print("thất bại rồi ::: \(error?.localizedDescription)")
      })
  }

  // MARK: Update Device Name
  func updateDeviceName(deviceId: String, newName: String, completion: @escaping (Bool) -> Void) {
    guard let device = ThingSmartDevice(deviceId: deviceId) else {
      completion(false)
      return
    }
    let name = newName
    print("name::: \(name)")
    device.updateName(
      name,
      success: {
        completion(true)
        print("thành công")
      },
      failure: { error in
        completion(false)
        print("thất bại rồi ::: \(error?.localizedDescription)")
      })
  }

  //MARK: remove device from home
  ///   - devId: ID thiết bị cần xoá
  ///   - homeId: ID của home chứa phòng cần đổi tên
  func removeDeviceFromHome(
    deviceId: String,
    completion: @escaping (Bool) -> Void
  ) {
    guard let device = ThingSmartDevice(deviceId: deviceId) else {
      completion(false)
      return
    }

    device.remove(
      {
        completion(true)
        print("Xoá thiết bị thành công")
      },
      failure: { error in
        completion(false)
        print("thất bại rồi ::: \(error?.localizedDescription)")
      })

  }

  // MARK: - WiFi Signal Strength
  /// Lấy cường độ tín hiệu WiFi của thiết bị
  /// - Parameters:
  ///   - deviceId: ID của thiết bị
  ///   - completion: Callback trả về cường độ tín hiệu hoặc lỗi
  func getWifiSignalStrength(
    deviceId: String, completion: @escaping (Result<String, TuyaError>) -> Void
  ) {
//    print("🔍 Getting WiFi signal strength for device: \(deviceId)")

    guard let device = ThingSmartDevice(deviceId: deviceId) else {
      let errorMessage = "❌ Device not found with ID: \(deviceId)"
      print(errorMessage)
      completion(.failure(.deviceNotFound(errorMessage)))
      return
    }

    // Lưu completion callback và device reference
    wifiSignalCompletions[deviceId] = completion
    wifiSignalDevices[deviceId] = device

    // Set delegate để nhận signal response
    device.delegate = self

    // Gửi request lấy WiFi signal strength
    device.getWifiSignalStrength(
      success: {
//        print("✅ Successfully requested WiFi signal strength")
        // Tín hiệu sẽ được trả về qua delegate method device:signal:
      },
      failure: { [weak self] error in
        let errorMessage =
          "❌ Failed to get WiFi signal strength: \(error?.localizedDescription ?? "Unknown error")"
        print(errorMessage)

        // Cleanup và gọi completion
        self?.wifiSignalCompletions.removeValue(forKey: deviceId)
        self?.wifiSignalDevices.removeValue(forKey: deviceId)
        completion(.failure(.getWifiSignalFailed(errorMessage)))
      })
  }

  // MARK: - ThingSmartDeviceDelegate

  /// Delegate method được gọi khi nhận được tín hiệu WiFi
  func device(_ device: ThingSmartDevice!, signal: String!) {
    let deviceId = device.deviceModel.devId ?? ""
//    print("📶 Received WiFi signal for device \(deviceId): \(signal ?? "nil")")
//    print("kết qủa ::: \(signal ?? "unknown")")

    // Tìm completion callback tương ứng
    if let completion = wifiSignalCompletions[deviceId] {
      // Cleanup
      wifiSignalCompletions.removeValue(forKey: deviceId)
      wifiSignalDevices.removeValue(forKey: deviceId)

      // Gọi completion với kết quả
      let signalValue = signal ?? "0"
      completion(.success(signalValue))
    } else {
      print("⚠️ No completion found for device: \(deviceId)")
    }
  }

}
