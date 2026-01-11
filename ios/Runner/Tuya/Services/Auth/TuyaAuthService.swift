import Foundation
import ThingSmartHomeKit

/// Service xử lý authentication với Tuya SDK
/// Singleton pattern để đảm bảo consistency trong toàn app
class TuyaAuthService {
  static let shared = TuyaAuthService()

  private init() {}

  // MARK: - Verify Code Methods

  /// Gửi mã xác nhận đến email/phone
  /// - Parameters:
  ///   - account: Email hoặc số điện thoại
  ///   - region: Vùng (có thể để trống)
  ///   - countryCode: Mã quốc gia
  ///   - type: Loại xác thực (email/phone)
  ///   - completion: Callback kết quả
  func sendVerifyCode(
    account: String,
    region: String,
    countryCode: String,
    type: Int,
    completion: @escaping (Result<Void, TuyaError>) -> Void
  ) {
    ThingSmartUser.sharedInstance().sendVerifyCode(
      withUserName: account,
      region: region,
      countryCode: countryCode,
      type: type,
      success: {
        completion(.success(()))
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Lỗi không xác định"
        completion(.failure(.sendCodeFailed(message)))
      }
    )
  }

  /// Kiểm tra mã xác nhận
  /// - Parameters:
  ///   - userName: Tên đăng nhập (email/phone)
  ///   - region: Vùng
  ///   - countryCode: Mã quốc gia
  ///   - code: Mã xác nhận
  ///   - type: Loại xác thực
  ///   - completion: Callback kết quả
  func checkCode(
    userName: String,
    region: String?,
    countryCode: String,
    code: String,
    type: Int,
    completion: @escaping (Result<Bool, TuyaError>) -> Void
  ) {
    ThingSmartUser.sharedInstance().checkCode(
      withUserName: userName,
      region: region,
      countryCode: countryCode,
      code: code,
      type: type,
      success: { result in
        completion(.success(result))
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Lỗi không xác định"
        completion(.failure(.verifyCodeFailed(message)))
      }
    )
  }

  // MARK: - Registration Methods

  /// Đăng ký bằng email
  /// - Parameters:
  ///   - email: Địa chỉ email
  ///   - password: Mật khẩu
  ///   - code: Mã xác nhận
  ///   - countryCode: Mã quốc gia
  ///   - completion: Callback kết quả
  func registerEmail(
    email: String,
    password: String,
    code: String,
    countryCode: String,
    completion: @escaping (Result<Void, TuyaError>) -> Void
  ) {
    ThingSmartUser.sharedInstance().register(
      byEmail: countryCode,
      email: email,
      password: password,
      code: code,
      success: {
        completion(.success(()))
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Lỗi không xác định"
        completion(.failure(.registerFailed(message)))
      }
    )
  }

  /// Đăng ký bằng số điện thoại
  /// - Parameters:
  ///   - phone: Số điện thoại
  ///   - password: Mật khẩu
  ///   - code: Mã xác nhận
  ///   - countryCode: Mã quốc gia
  ///   - completion: Callback kết quả
  func registerPhone(
    phone: String,
    password: String,
    code: String,
    countryCode: String,
    completion: @escaping (Result<Void, TuyaError>) -> Void
  ) {
    ThingSmartUser.sharedInstance().register(
      byPhone: countryCode,
      phoneNumber: phone,
      password: password,
      code: code,
      success: {
        completion(.success(()))
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Lỗi không xác định"
        completion(.failure(.registerFailed(message)))
      }
    )
  }

  // MARK: - Login Methods

  /// Đăng nhập bằng email
  /// - Parameters:
  ///   - email: Địa chỉ email
  ///   - password: Mật khẩu
  ///   - countryCode: Mã quốc gia
  ///   - completion: Callback kết quả
  func loginEmail(
    email: String,
    password: String,
    countryCode: String,
    completion: @escaping (Result<Void, TuyaError>) -> Void
  ) {
    ThingSmartUser.sharedInstance().login(
      byEmail: countryCode,
      email: email,
      password: password,
      success: {
        completion(.success(()))
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Lỗi không xác định"
        completion(.failure(.loginFailed(message)))
      }
    )
  }
  // MARK: - Logout (commented out in original)
  // Đăng xuất khỏi tài khoản
  /// - Parameter completion: Callback kết quả
  func logout(completion: @escaping (Result<Void, TuyaError>) -> Void) {
    ThingSmartUser.sharedInstance().loginOut(
      {
        completion(.success(()))
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Lỗi đăng xuất không xác định"
        completion(.failure(.logoutFailed(message)))
      }
    )
  }

  /// Hủy tài khoản người dùng
  /// Sau một tuần, tất cả thông tin tài khoản sẽ bị xóa vĩnh viễn khỏi server
  /// Nếu đăng nhập trước khi thông tin bị xóa, yêu cầu hủy sẽ bị hủy bỏ
  /// - Parameter completion: Callback kết quả
  func cancelAccount(completion: @escaping (Result<Void, TuyaError>) -> Void) {
    ThingSmartUser.sharedInstance().cancelAccount(
      {
        completion(.success(()))
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Lỗi hủy tài khoản không xác định"
        completion(.failure(.cancelAccountFailed(message)))
      }
    )
  }
  /// Đăng nhập bằng số điện thoại
  /// - Parameters:
  ///   - phone: Số điện thoại
  ///   - password: Mật khẩu
  ///   - countryCode: Mã quốc gia
  ///   - completion: Callback kết quả
  func loginPhone(
    phone: String,
    password: String,
    countryCode: String,
    completion: @escaping (Result<Void, TuyaError>) -> Void
  ) {
    ThingSmartUser.sharedInstance().login(
      byPhone: countryCode,
      phoneNumber: phone,
      password: password,
      success: {
        completion(.success(()))
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Lỗi không xác định"
        completion(.failure(.loginFailed(message)))
      }
    )
  }
  /// Đăng nhập bằng Google (OAuth 2.0)
  /// Sử dụng method loginByAuth2 của Tuya SDK với type "gg"
  /// - Parameters:
  ///   - countryCode: Mã quốc gia (ví dụ: "1" cho Mỹ, "84" cho Việt Nam)
  ///   - idToken: ID Token nhận được từ Google Sign-In
  ///   - completion: Callback kết quả
  func loginByGoogle(
    countryCode: String,
    idToken: String,
    completion: @escaping (Result<Void, TuyaError>) -> Void
  ) {
    ThingSmartUser.sharedInstance().loginByAuth2(
      withType: "gg",
      countryCode: countryCode,
      accessToken: idToken,
      extraInfo: ["pubVersion": NSNumber(value: 1)],
      success: {
        completion(.success(()))
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Lỗi đăng nhập Google không xác định"
        completion(.failure(.loginFailed(message)))
      }
    )
  }

  /// Đăng nhập bằng Facebook (Sử dụng hàm chuyên biệt của Tuya SDK)
  /// Phương thức này ánh xạ trực tiếp đến hàm `loginByFacebook:` trong ThingSmartUser.h
  /// - Parameters:
  ///   - countryCode: Mã quốc gia (ví dụ: "1" cho Mỹ, "84" cho Việt Nam)
  ///   - token: Access Token nhận được từ Facebook SDK
  ///   - completion: Callback kết quả
  func loginByFacebook(
    countryCode: String,
    token: String,
    completion: @escaping (Result<Void, TuyaError>) -> Void
  ) {
      // Gọi API từ SDK
      ThingSmartUser.sharedInstance().login(
        byFacebook : "84",
          token: token,
          success: {
            completion(.success(()))
          },
          failure: { error in
            let message = error?.localizedDescription ?? "Lỗi đăng nhập Facebook không xác định"
              print("message lỗi:::: \(message)")
            completion(.failure(.loginFailed(message)))
          }
        )
  }

  /// Đăng nhập bằng Apple (OAuth 2.0)
  /// Sử dụng method loginByAuth2 của Tuya SDK với type "ap"
  /// - Parameters:
  ///   - countryCode: Mã quốc gia (ví dụ: "1" cho Mỹ, "84" cho Việt Nam)
  ///   - idToken: Identity Token nhận được từ Apple Sign-In
  ///   - extraInfo: Thông tin bổ sung (userIdentifier, email, nickname, snsNickname)
  ///   - completion: Callback kết quả
  func loginByApple(
    countryCode: String,
    idToken: String,
    extraInfo: [String: Any],
    completion: @escaping (Result<Void, TuyaError>) -> Void
  ) {
    ThingSmartUser.sharedInstance().loginByAuth2(
      withType: ThingSmartUserLoginTypeApple,
      countryCode: countryCode,
      accessToken: idToken,
      extraInfo: extraInfo,
      success: {
        completion(.success(()))
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Lỗi đăng nhập Apple không xác định"
        completion(.failure(.loginFailed(message)))
      }
    )
  }
  // MARK: - Password Reset Methods

  /// Đặt lại mật khẩu bằng email
  /// - Parameters:
  ///   - email: Địa chỉ email
  ///   - newPassword: Mật khẩu mới
  ///   - code: Mã xác nhận
  ///   - countryCode: Mã quốc gia
  ///   - completion: Callback kết quả
  func resetPasswordByEmail(
    email: String,
    newPassword: String,
    code: String,
    countryCode: String,
    completion: @escaping (Result<Void, TuyaError>) -> Void
  ) {
    ThingSmartUser.sharedInstance().resetPassword(
      byEmail: countryCode,
      email: email,
      newPassword: newPassword,
      code: code,
      success: {
        completion(.success(()))
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Lỗi không xác định"
        completion(.failure(.resetPasswordFailed(message)))
      }
    )
  }

  // MARK: - Session Management

  /// Kiểm tra trạng thái đăng nhập
  /// - Returns: True nếu đã đăng nhập
  func isUserLoggedIn() -> Bool {
    return ThingSmartUser.sharedInstance().isLogin
  }

  /// Lấy thông tin user hiện tại
  /// - Returns: Dictionary chứa thông tin user
  func getCurrentUserInfo() -> [String: Any] {
    let user = ThingSmartUser.sharedInstance()
    return [
      "isLogin": user.isLogin,
      "sid": user.sid ?? "",
      "uid": user.uid ?? "",
      "username": user.userName ?? "",
      "phone": user.phoneNumber ?? "",
      "email": user.email ?? "",
      "nickname": user.nickname ?? "",
      "headIconUrl": user.headIconUrl ?? "",
      "countryCode": user.countryCode ?? "",
      "timezoneId": user.timezoneId ?? "",
      "tempUnit": user.tempUnit,
    ]
  }

}
