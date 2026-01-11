import Foundation
import ThingSmartDeviceKit

/// Service xử lý thông tin user profile với Tuya SDK
class TuyaUserService {
  static let shared = TuyaUserService()

  private init() {}

  // MARK: - User Information Methods

  /// Lấy thông tin người dùng hiện tại
  /// - Parameter completion: Callback trả về thông tin user hoặc error
  func getUserInfo(completion: @escaping (Result<[String: Any], TuyaError>) -> Void) {
    let user = ThingSmartUser.sharedInstance()

    // Kiểm tra xem người dùng có đăng nhập hay không
    guard user.isLogin else {
      completion(.failure(.userNotLoggedIn("User is not logged in")))
      return
    }

    // Tạo dictionary chứa thông tin người dùng
    let userInfo: [String: Any] = [
      "uid": user.uid ?? "",
      "userName": user.userName ?? "",
      "nickname": user.nickname ?? "",
      "headIconUrl": user.headIconUrl ?? "",
      "phoneNumber": user.phoneNumber ?? "",
      "email": user.email ?? "",
      "countryCode": user.countryCode ?? "",
      "timezoneId": user.timezoneId ?? "",
      "tempUnit": user.tempUnit,
    ]

    completion(.success(userInfo))
  }

  /// Cập nhật nickname người dùng
  /// - Parameters:
  ///   - nickname: Tên hiển thị mới
  ///   - completion: Callback kết quả
  func updateNickname(
    _ nickname: String,
    completion: @escaping (Result<Void, TuyaError>) -> Void
  ) {
    // Kiểm tra user đã đăng nhập chưa
    guard ThingSmartUser.sharedInstance().isLogin else {
      completion(.failure(.userNotLoggedIn("User is not logged in")))
      return
    }

    // Gọi Tuya SDK để cập nhật nickname
    ThingSmartUser.sharedInstance().updateNickname(
      nickname,
      success: {
        completion(.success(()))
      },
      failure: { error in
        let errorMessage = error?.localizedDescription ?? "Unknown error"
        completion(.failure(.updateNicknameFailed(errorMessage)))
      }
    )
  }

  // MARK: - Session Check Methods

  /// Kiểm tra session hiện tại
  /// - Returns: Dictionary chứa thông tin session
  func checkSession() -> [String: Any] {
    let user = ThingSmartUser.sharedInstance()

    if user.isLogin {
      return [
        "isLogin": true,
        "sid": user.sid ?? "",
        "uid": user.uid ?? "",
        "username": user.userName ?? "",
        "phone": user.phoneNumber ?? "",
        "email": user.email ?? "",
        "nickname": user.nickname ?? "",
        "headIconUrl": user.headIconUrl ?? "",
      ]
    } else {
      return [
        "isLogin": false,
        "sid": user.sid ?? "",
        "error": "Session expired",
      ]
    }
  }

  /// Kiểm tra trạng thái đăng nhập
  /// - Returns: True nếu đã đăng nhập
  func isLoggedIn() -> Bool {
    return ThingSmartUser.sharedInstance().isLogin
  }
}
