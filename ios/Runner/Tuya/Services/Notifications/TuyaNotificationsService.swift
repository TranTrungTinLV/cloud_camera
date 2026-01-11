import Foundation
import ThingSmartBaseKit
import UserNotifications
import UIKit

/// Service xử lý notifications với Tuya SDK
/// Singleton pattern để đảm bảo consistency trong toàn app
class TuyaNotificationsService {
  static let shared = TuyaNotificationsService()
  private init() {}

  // MARK: - Push Status Methods

  /// Lấy trạng thái push notification chính
  /// - Parameter completion: Callback kết quả
  func getPushStatus(completion: @escaping (Result<Bool, TuyaError>) -> Void) {
    ThingSmartSDK.sharedInstance().getPushStatus(
      success: { isEnabled in
        print("trạng thái púh notification là::: \(isEnabled)")
        completion(.success(isEnabled))
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Lỗi không xác định"
        completion(.failure(.getPushStatusFailed(message)))
      }
    )
  }

  /// Set trạng thái push notification chính
  /// - Parameters:
  ///   - enable: Bật/tắt thông báo
  ///   - completion: Callback kết quả
  func setPushStatus(enable: Bool, completion: @escaping (Result<Void, TuyaError>) -> Void) {
    ThingSmartSDK.sharedInstance().setPushStatusWithStatus(
      enable,
      success: {
        completion(.success(()))
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Lỗi không xác định"
        completion(.failure(.setPushStatusFailed(message)))
      }
    )
  }

  // MARK: - Device Push Status Methods

  /// Lấy trạng thái push notification thiết bị
  /// - Parameter completion: Callback kết quả
  func getDevicePushStatus(completion: @escaping (Result<Bool, TuyaError>) -> Void) {
    ThingSmartSDK.sharedInstance().getDevicePushStatus(
      success: { isEnabled in
        print("trạng thái push notification của device là::: \(isEnabled)")
        completion(.success(isEnabled))
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Lỗi không xác định"
        completion(.failure(.getDevicePushStatusFailed(message)))
      }
    )
  }

  /// Set trạng thái push notification thiết bị
  /// - Parameters:
  ///   - enable: Bật/tắt thông báo
  ///   - completion: Callback kết quả
  func setDevicePushStatus(enable: Bool, completion: @escaping (Result<Void, TuyaError>) -> Void) {
    ThingSmartSDK.sharedInstance().setDevicePushStatusWithStauts(
      enable,
      success: {
        completion(.success(()))
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Lỗi không xác định"
        completion(.failure(.setDevicePushStatusFailed(message)))
      }
    )
  }

  // MARK: - Push Permission

  /// Request push notification permission
  /// - Parameter completion: Callback kết quả (granted, error)
  func requestPushPermission(completion: @escaping (Bool, Error?) -> Void) {
    let center = UNUserNotificationCenter.current()
    center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
      if granted {
        DispatchQueue.main.async {
          UIApplication.shared.registerForRemoteNotifications()
        }
      }
      completion(granted, error)
    }
  }
}
