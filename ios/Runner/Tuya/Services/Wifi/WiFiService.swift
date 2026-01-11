

import Foundation
import SystemConfiguration.CaptiveNetwork
import CoreLocation

struct NetworkInfo {
    var interface: String
    var success: Bool = false
    var ssid: String?
    var bssid: String?
}

class WiFiService: NSObject, CLLocationManagerDelegate {
    
    static let shared = WiFiService()
    private var locationManager: CLLocationManager?
    private var completion: ((String?) -> Void)?
    
    private override init() {
        super.init()
    }
    
    // MARK: - Public Methods
    
    /// Lấy SSID của WiFi hiện tại
    /// - Parameter completion: Callback trả về SSID hoặc nil nếu không có
    func getCurrentSSID(completion: @escaping (String?) -> Void) {
        self.completion = completion
        
        // Kiểm tra quyền location
        if #available(iOS 13.0, *) {
            let status = CLLocationManager.authorizationStatus()
            
            switch status {
            case .authorizedWhenInUse, .authorizedAlways:
                // Đã có quyền, lấy SSID ngay
                fetchSSID()
                
            case .notDetermined:
                // Chưa xin quyền, request quyền
                requestLocationPermission()
                
            case .denied, .restricted:
                completion(nil)
                
            @unknown default:
                completion(nil)
            }
        } else {
            // iOS < 13, không cần kiểm tra quyền chi tiết
            fetchSSID()
        }
    }
    
    // MARK: - Private Methods
    
    private func requestLocationPermission() {
        if locationManager == nil {
            locationManager = CLLocationManager()
            locationManager?.delegate = self
        }
        
        locationManager?.requestWhenInUseAuthorization()
    }
    
    private func fetchSSID() {
        if let networkInfos = SSID.fetchNetworkInfo() {
            let ssid = networkInfos.first?.ssid
            
            if let ssid = ssid, !ssid.isEmpty {
                completion?(ssid)
            } else {
                completion?(nil)
            }
        } else {
            completion?(nil)
        }
        
        // Clear completion to avoid retain cycle
        completion = nil
    }
    
    // MARK: - CLLocationManagerDelegate
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        if #available(iOS 14.0, *) {
            // iOS 14+ uses locationManagerDidChangeAuthorization instead
            return
        }
        
        handleAuthorizationChange(status)
    }
    
    @available(iOS 14.0, *)
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        handleAuthorizationChange(manager.authorizationStatus)
    }
    
    private func handleAuthorizationChange(_ status: CLAuthorizationStatus) {
        switch status {
        case .authorizedWhenInUse, .authorizedAlways:
            print("✅ WiFiService: Location permission granted")
            fetchSSID()
            
        case .denied, .restricted:
            print("⚠️ WiFiService: Location permission denied")
            completion?(nil)
            completion = nil
            
        case .notDetermined:
            // Chưa quyết định, chờ user response
            break
            
        @unknown default:
            print("⚠️ WiFiService: Unknown authorization status")
            completion?(nil)
            completion = nil
        }
    }
}

// MARK: - SSID Fetcher

class SSID {
    
    /// Lấy thông tin tất cả các network interfaces
    /// - Returns: Mảng NetworkInfo hoặc nil nếu không có
    class func fetchNetworkInfo() -> [NetworkInfo]? {
        guard let interfaces = CNCopySupportedInterfaces() as? [String] else {
            return nil
        }
        
        var networkInfos = [NetworkInfo]()
        
        for interfaceName in interfaces {
            var networkInfo = NetworkInfo(
                interface: interfaceName,
                success: false,
                ssid: nil,
                bssid: nil
            )
            
            if let dict = CNCopyCurrentNetworkInfo(interfaceName as CFString) as NSDictionary? {
                networkInfo.success = true
                networkInfo.ssid = dict[kCNNetworkInfoKeySSID as String] as? String
                networkInfo.bssid = dict[kCNNetworkInfoKeyBSSID as String] as? String
            }
            
            networkInfos.append(networkInfo)
        }
        
        return networkInfos.isEmpty ? nil : networkInfos
    }
}
