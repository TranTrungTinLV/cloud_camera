import Foundation

class TuyaErrorHandler {

  /// Chuyển đổi TuyaError thành Flutter-compatible error data
  /// - Parameters:
  ///   - code: Mã lỗi Flutter
  ///   - error: TuyaError hoặc Error object
  /// - Returns: Dictionary để trả về Flutter
  static func createFlutterError(code: String, error: Error?) -> [String: Any] {
    let nsError = error as NSError?
    let errorMessage = error?.localizedDescription ?? "Không xác định"

    return [
      "code": code,
      "message": errorMessage,
      "details": [
        "code": nsError?.code ?? -1,
        "message": errorMessage,
        "platform": "iOS",
      ],
    ]
  }

  /// Chuyển đổi TuyaError thành Flutter-compatible error với code tự động
  /// - Parameter error: TuyaError
  /// - Returns: Dictionary
  static func createFlutterError(from tuyaError: TuyaError) -> [String: Any] {
    return [
      "code": tuyaError.code,
      "message": tuyaError.localizedDescription,
      "details": [
        "platform": "iOS",
        "errorType": "TuyaError",
      ],
    ]
  }

  /// Tạo error data cho invalid arguments
  /// - Parameter message: Thông báo lỗi
  /// - Returns: Dictionary
  static func invalidArgumentsError(_ message: String = "Thiếu tham số") -> [String: Any] {
    return [
      "code": "INVALID_ARGUMENTS",
      "message": message,
      "details": ["platform": "iOS"],
    ]
  }

  /// Tạo error data cho method not implemented
  /// - Parameter method: Tên method
  /// - Returns: Dictionary
  static func methodNotImplementedError(_ method: String) -> [String: Any] {
    return [
      "code": "METHOD_NOT_IMPLEMENTED",
      "message": "Method '\(method)' not implemented",
      "details": ["method": method, "platform": "iOS"],
    ]
  }
}
