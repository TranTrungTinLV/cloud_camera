import Foundation
import ThingSmartDeviceKit

// MARK: - Extensions for Tuya Services

extension Result {
  /// Tiện ích để xử lý Result trong context của Tuya SDK
  func handleTuyaResult<T>(
    success: @escaping (Success) -> T,
    failure: @escaping (Failure) -> T
  ) -> T {
    switch self {
    case .success(let value):
      return success(value)
    case .failure(let error):
      return failure(error)
    }
  }
}

// MARK: - ThingSmartUser Extensions

extension ThingSmartUser {
  /// Lấy thông tin user dưới dạng dictionary chuẩn
  var userInfoDictionary: [String: Any] {
    return [
      "isLogin": self.isLogin,
      "sid": self.sid ?? "",
      "uid": self.uid ?? "",
      "username": self.userName ?? "",
      "phone": self.phoneNumber ?? "",
      "email": self.email ?? "",
      "nickname": self.nickname ?? "",
      "headIconUrl": self.headIconUrl ?? "",
      "countryCode": self.countryCode ?? "",
      "timezoneId": self.timezoneId ?? "",
      "tempUnit": self.tempUnit,
    ]
  }

  /// Kiểm tra và lấy thông tin user nếu đã login
  func getLoggedInUserInfo() -> Result<[String: Any], TuyaError> {
    guard self.isLogin else {
      return .failure(.userNotLoggedIn("User is not logged in"))
    }
    return .success(self.userInfoDictionary)
  }
}

// MARK: - Dictionary Extensions for Argument Validation

extension Dictionary where Key == String, Value == Any {
  /// Lấy giá trị String bắt buộc từ dictionary
  func requiredString(for key: String) throws -> String {
    guard let value = self[key] as? String else {
      throw TuyaError.invalidArguments("Missing required string parameter: \(key)")
    }
    return value
  }

  /// Lấy giá trị Int bắt buộc từ dictionary
  func requiredInt(for key: String) throws -> Int {
    guard let value = self[key] as? Int else {
      throw TuyaError.invalidArguments("Missing required int parameter: \(key)")
    }
    return value
  }

  /// Lấy giá trị Int64 bắt buộc từ dictionary
  func requiredInt64(for key: String) throws -> Int64 {
    guard let value = self[key] as? Int64 else {
      throw TuyaError.invalidArguments("Missing required int64 parameter: \(key)")
    }
    return value
  }

  /// Lấy giá trị TimeInterval tùy chọn với default value
  func optionalTimeInterval(for key: String, defaultValue: TimeInterval = 100.0) -> TimeInterval {
    return self[key] as? TimeInterval ?? defaultValue
  }
}

// MARK: - Logging Utilities

struct TuyaLogger {
  static func logSuccess(_ operation: String, details: String = "") {
    print("✅ Tuya SDK [\(operation)]: Success \(details)")
  }

  static func logError(_ operation: String, error: Error) {
    print("❌ Tuya SDK [\(operation)]: Error - \(error.localizedDescription)")
  }

  static func logInfo(_ operation: String, message: String) {
    print("ℹ️ Tuya SDK [\(operation)]: \(message)")
  }
}

// MARK: - Validation Utilities

struct TuyaValidator {
  /// Validate email format (basic)
  static func isValidEmail(_ email: String) -> Bool {
    let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
    let emailPred = NSPredicate(format: "SELF MATCHES %@", emailRegEx)
    return emailPred.evaluate(with: email)
  }

  /// Validate phone number (basic)
  static func isValidPhoneNumber(_ phone: String) -> Bool {
    let phoneRegEx = "^[+]?[0-9]{8,15}$"
    let phonePred = NSPredicate(format: "SELF MATCHES %@", phoneRegEx)
    return phonePred.evaluate(with: phone)
  }

  /// Validate password strength (basic)
  static func isValidPassword(_ password: String) -> Bool {
    return password.count >= 6
  }
}
