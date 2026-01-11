import Foundation
import ThingSmartCameraKit

// Service chung để set DP value cho Tuya device
class TuyaDpValueService {
    static let shared = TuyaDpValueService()
    
    private init() {}
    
    // Set DP value với giá trị Bool
    func setDpValue(deviceId: String, dpCode: Int, value: Bool, completion: @escaping (Bool) -> Void) {
        guard let device = ThingSmartDevice(deviceId: deviceId) else {
            print("❌ TuyaDpValueService: Device not found for deviceId: \(deviceId)")
            completion(false)
            return
        }
        
        let dpKey = "\(dpCode)"
        let dpValue = [dpKey: value]
        print("📤 TuyaDpValueService: Setting DP \(dpCode) = \(value)")
        
        device.publishDps(
            dpValue,
            success: {
                print("✅ TuyaDpValueService: Set DP \(dpCode) thành công")
                completion(true)
            },
            failure: { error in
                print("❌ TuyaDpValueService: Set DP \(dpCode) thất bại: \(error?.localizedDescription ?? "Unknown")")
                completion(false)
            })
    }
    
    // Set DP value với giá trị Int
    func setDpValue(deviceId: String, dpCode: Int, value: Int, completion: @escaping (Bool) -> Void) {
        guard let device = ThingSmartDevice(deviceId: deviceId) else {
            print("❌ TuyaDpValueService: Device not found for deviceId: \(deviceId)")
            completion(false)
            return
        }
        
        let dpKey = "\(dpCode)"
        let dpValue = [dpKey: value]
        print("📤 TuyaDpValueService: Setting DP \(dpCode) = \(value)")
        
        device.publishDps(
            dpValue,
            success: {
                print("✅ TuyaDpValueService: Set DP \(dpCode) thành công")
                completion(true)
            },
            failure: { error in
                print("❌ TuyaDpValueService: Set DP \(dpCode) thất bại: \(error?.localizedDescription ?? "Unknown")")
                completion(false)
            })
    }
    
    // Set DP value với giá trị String
    func setDpValue(deviceId: String, dpCode: Int, value: String, completion: @escaping (Bool) -> Void) {
        guard let device = ThingSmartDevice(deviceId: deviceId) else {
            print("❌ TuyaDpValueService: Device not found for deviceId: \(deviceId)")
            completion(false)
            return
        }
        
        let dpKey = "\(dpCode)"
        let dpValue = [dpKey: value]
        print("📤 TuyaDpValueService: Setting DP \(dpCode) = \(value)")
        
        device.publishDps(
            dpValue,
            success: {
                print("✅ TuyaDpValueService: Set DP \(dpCode) thành công")
                completion(true)
            },
            failure: { error in
                print("❌ TuyaDpValueService: Set DP \(dpCode) thất bại: \(error?.localizedDescription ?? "Unknown")")
                completion(false)
            })
    }
    
    // Set DP value với giá trị Any (tổng quát)
    func setDpValue(deviceId: String, dpCode: Int, value: Any, completion: @escaping (Bool) -> Void) {
        guard let device = ThingSmartDevice(deviceId: deviceId) else {
            print("❌ TuyaDpValueService: Device not found for deviceId: \(deviceId)")
            completion(false)
            return
        }
        
        let dpKey = "\(dpCode)"
        let dpValue = [dpKey: value]
        print("📤 TuyaDpValueService: Setting DP \(dpCode) = \(value)")
        
        device.publishDps(
            dpValue,
            success: {
                print("✅ TuyaDpValueService: Set DP \(dpCode) thành công")
                completion(true)
            },
            failure: { error in
                print("❌ TuyaDpValueService: Set DP \(dpCode) thất bại: \(error?.localizedDescription ?? "Unknown")")
                completion(false)
            })
    }
    
    // Set nhiều DP values cùng lúc
    func setMultipleDpValues(deviceId: String, dpValues: [Int: Any], completion: @escaping (Bool) -> Void) {
        guard let device = ThingSmartDevice(deviceId: deviceId) else {
            print("❌ TuyaDpValueService: Device not found for deviceId: \(deviceId)")
            completion(false)
            return
        }
        
        let dpDict = dpValues.reduce(into: [String: Any]()) { result, element in
            result["\(element.key)"] = element.value
        }
        
        print("📤 TuyaDpValueService: Setting multiple DPs: \(dpDict)")
        
        device.publishDps(
            dpDict,
            success: {
                print("✅ TuyaDpValueService: Set multiple DPs thành công")
                completion(true)
            },
            failure: { error in
                print("❌ TuyaDpValueService: Set multiple DPs thất bại: \(error?.localizedDescription ?? "Unknown")")
                completion(false)
            })
    }
}
