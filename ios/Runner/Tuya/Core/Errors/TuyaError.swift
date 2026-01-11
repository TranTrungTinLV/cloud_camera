import Foundation

// MARK: - Tuya Error Types
// Tập hợp tất cả các loại lỗi sử dụng trong ứng dụng Tuya

/// Các lỗi liên quan đến chức năng phát lại video từ SD card
enum PlaybackError: Error, LocalizedError {
  /// Không tìm thấy camera instance
  case cameraNotFound

  /// Tham số truyền vào không hợp lệ
  case invalidParameters

  /// Lỗi từ camera SDK với mã lỗi cụ thể
  case cameraError(stepCode: Int, errorCode: Int)

  /// Lỗi không xác định được nguyên nhân
  case unknown

  /// Mô tả lỗi dành cho người dùng cuối
  var errorDescription: String? {
    switch self {
    case .cameraNotFound:
      return "Không tìm thấy camera instance"
    case .invalidParameters:
      return "Tham số không hợp lệ"
    case .cameraError(let stepCode, let errorCode):
      return "Lỗi camera tại bước \(stepCode), mã lỗi: \(errorCode)"
    case .unknown:
      return "Đã xảy ra lỗi không xác định"
    }
  }

  /// Mã lỗi để debug và log
  var debugCode: String {
    switch self {
    case .cameraNotFound:
      return "CAMERA_NOT_FOUND"
    case .invalidParameters:
      return "INVALID_PARAMETERS"
    case .cameraError(let stepCode, let errorCode):
      return "CAMERA_ERROR_\(stepCode)_\(errorCode)"
    case .unknown:
      return "UNKNOWN_ERROR"
    }
  }
}

/// Các lỗi liên quan đến xác thực người dùng
enum AuthError: Error, LocalizedError {
  /// Token xác thực không hợp lệ hoặc hết hạn
  case invalidToken

  /// Phiên đăng nhập đã hết hạn
  case sessionExpired

  /// Không có quyền truy cập chức năng
  case unauthorized

  /// Quá trình đăng nhập thất bại
  case loginFailed(message: String)

  /// Mô tả lỗi cho người dùng
  var errorDescription: String? {
    switch self {
    case .invalidToken:
      return "Token xác thực không hợp lệ"
    case .sessionExpired:
      return "Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại"
    case .unauthorized:
      return "Không có quyền truy cập chức năng này"
    case .loginFailed(let message):
      return "Đăng nhập thất bại1: \(message)"
    }
  }
}

/// Các lỗi liên quan đến kết nối thiết bị
enum PairingError: Error, LocalizedError {
  /// Không tìm thấy thiết bị trong phạm vi
  case deviceNotFound

  /// Kết nối với thiết bị thất bại
  case connectionFailed

  /// Hết thời gian chờ kết nối
  case timeout

  /// Thiết bị đã được liên kết với tài khoản khác
  case deviceAlreadyBound

  /// Lỗi liên quan đến Bluetooth
  case bluetoothError(message: String)

  /// Mô tả lỗi cho người dùng
  var errorDescription: String? {
    switch self {
    case .deviceNotFound:
      return "Không tìm thấy thiết bị, vui lòng kiểm tra và thử lại"
    case .connectionFailed:
      return "Kết nối thiết bị thất bại"
    case .timeout:
      return "Hết thời gian chờ kết nối thiết bị"
    case .deviceAlreadyBound:
      return "Thiết bị đã được kết nối với tài khoản khác"
    case .bluetoothError(let message):
      return "Lỗi Bluetooth: \(message)"
    }
  }
}

/// Các lỗi liên quan đến video streaming trực tiếp
enum VideoStreamError: Error, LocalizedError {
  /// Không thể khởi động video stream
  case startStreamFailed

  /// Kết nối video stream bị ngắt
  case streamDisconnected

  /// Lỗi codec xử lý video
  case codecError

  /// Băng thông mạng không đủ để stream
  case insufficientBandwidth

  /// Mô tả lỗi cho người dùng
  var errorDescription: String? {
    switch self {
    case .startStreamFailed:
      return "Không thể bắt đầu video stream"
    case .streamDisconnected:
      return "Kết nối video bị ngắt"
    case .codecError:
      return "Lỗi codec video"
    case .insufficientBandwidth:
      return "Băng thông mạng không đủ để stream video"
    }
  }
}

/// Các lỗi chung của hệ thống
enum SystemError: Error, LocalizedError {
  /// Lỗi kết nối mạng
  case networkError(message: String)

  /// Hết dung lượng lưu trữ trên thiết bị
  case storageError

  /// Không có quyền truy cập camera/microphone
  case permissionDenied(permission: String)

  /// Lỗi phân tích cú pháp dữ liệu
  case parseError

  /// Mô tả lỗi cho người dùng
  var errorDescription: String? {
    switch self {
    case .networkError(let message):
      return "Lỗi kết nối mạng: \(message)"
    case .storageError:
      return "Không đủ dung lượng lưu trữ"
    case .permissionDenied(let permission):
      return "Cần cấp quyền \(permission) để sử dụng chức năng này"
    case .parseError:
      return "Lỗi xử lý dữ liệu"
    }
  }
}

// MARK: - Error Extensions
// Extension để xử lý lỗi một cách thống nhất trong toàn bộ ứng dụng

extension Error {
  /// Chuyển đổi Swift Error thành FlutterError để gửi về Flutter
  /// - Returns: Tuple chứa mã lỗi, thông báo và chi tiết
  func toFlutterError() -> (code: String, message: String, details: Any?) {
    switch self {
    case let playbackError as PlaybackError:
      return (playbackError.debugCode, playbackError.localizedDescription, nil)

    case let authError as AuthError:
      return ("AUTH_ERROR", authError.localizedDescription, nil)

    case let pairingError as PairingError:
      return ("PAIRING_ERROR", pairingError.localizedDescription, nil)

    case let videoError as VideoStreamError:
      return ("VIDEO_ERROR", videoError.localizedDescription, nil)

    case let systemError as SystemError:
      return ("SYSTEM_ERROR", systemError.localizedDescription, nil)

    default:
      return ("UNKNOWN_ERROR", self.localizedDescription, nil)
    }
  }

  /// Ghi log lỗi với format thống nhất cho debug
  /// - Parameter context: Ngữ cảnh xảy ra lỗi để dễ dàng trace
  func logError(context: String = "") {
    let errorInfo = self.toFlutterError()
    print(
      "❌ [TuyaError] \(context.isEmpty ? "" : "[\(context)] ")\(errorInfo.code): \(errorInfo.message)"
    )
  }
}

// MARK: - Tuya Error Types
enum TuyaError: Error, LocalizedError {
  // Auth Errors
  case sendCodeFailed(String)
  case registerFailed(String)
  case loginFailed(String)
  case logoutFailed(String)
  case cancelAccountFailed(String)
  case verifyCodeFailed(String)
  case resetPasswordFailed(String)

  // Device Errors
  case getTokenFailed(String)
  case pairingFailed(String)
  case deviceNotFound(String)
  case getDeviceDetailFailed(String)
  case invalidArguments(String)
  case getDeviceListFailed(String)
  case updateDeviceFailed(String)
  case deleteDeviceFailed(String)
  case homeNotFound(String)

  // User Errors
  case updateNicknameFailed(String)
  case userNotLoggedIn(String)
  case getUserInfoFailed(String)

  // Home Errors
  case createHomeFailed(String)
  case updateHomeFailed(String)
  case deleteHomeFailed(String)
  case getHomeListFailed(String)
  case getHomeDetailFailed(String)
  case getWeatherFailed(String)
  case invalidHomeId(String)
  case deviceOperationFailed(String)
  case getRoomListFailed(String)
  case addDevToHomeFailed(String)
  // Camera Errors
  case cameraInitFailed(String)
  case notConnected(String)
  case connectionFailed(String)
  case streamFailed(String)
  case invalidParameter(String)
  case removeRoomFailed(String)
  case updateRoomNameFailed(String)
  case removeDeviceFromHomeFailed(String)
  case getWifiSignalFailed(String)

  // Notifications Errors
  case getPushStatusFailed(String)
  case setPushStatusFailed(String)
  case getDevicePushStatusFailed(String)
  case setDevicePushStatusFailed(String)
  case getFamilyPushStatusFailed(String)
  case setFamilyPushStatusFailed(String)
  case getNoticePushStatusFailed(String)
  case setNoticePushStatusFailed(String)

  // General Errors
  case unknown(String)
  case networkError(String)
  case jsonError(String)

  var errorDescription: String? {
    switch self {
    // Auth Errors
    case .sendCodeFailed(let message):
      return "Gửi mã xác nhận thất bại: \(message)"
    case .registerFailed(let message):
      return "Đăng ký thất bại: \(message)"
    case .loginFailed(let message):
      return "Đăng nhập thất bại: \(message)"
    case .logoutFailed(let message):
      return "Đăng xuất thất bại: \(message)"
    case .cancelAccountFailed(let message):
      return "Xoá tài khoản thất bại: \(message)"
    case .verifyCodeFailed(let message):
      return "Xác thực mã thất bại: \(message)"
    case .resetPasswordFailed(let message):
      return "Đặt lại mật khẩu thất bại: \(message)"

    // Device Errors
    case .getTokenFailed(let message):
      return "Lấy token thất bại: \(message)"
    case .pairingFailed(let message):
      return "Ghép nối thiết bị thất bại: \(message)"
    case .deviceNotFound(let message):
      return "Không tìm thấy thiết bị: \(message)"
    case .getDeviceDetailFailed(let message):
      return "Lấy chi tiết thiết bị thất bại: \(message)"
    case .invalidArguments(let message):
      return "Tham số không hợp lệ: \(message)"
    case .getDeviceListFailed(let message):
      return "Lấy danh sách thiết bị thất bại: \(message)"
    case .updateDeviceFailed(let message):
      return "Cập nhật thiết bị thất bại: \(message)"
    case .deleteDeviceFailed(let message):
      return "Xóa thiết bị thất bại: \(message)"
    case .homeNotFound(let message):
      return "Không tìm thấy home: \(message)"

    // User Errors
    case .updateNicknameFailed(let message):
      return "Cập nhật tên hiển thị thất bại: \(message)"
    case .userNotLoggedIn(let message):
      return "Người dùng chưa đăng nhập: \(message)"
    case .getUserInfoFailed(let message):
      return "Lấy thông tin người dùng thất bại: \(message)"

    // Home Errors
    case .createHomeFailed(let message):
      return "Tạo home thất bại: \(message)"
    case .updateHomeFailed(let message):
      return "Cập nhật home thất bại: \(message)"
    case .deleteHomeFailed(let message):
      return "Xóa home thất bại: \(message)"
    case .getHomeListFailed(let message):
      return "Lấy danh sách home thất bại: \(message)"
    case .getHomeDetailFailed(let message):
      return "Lấy chi tiết home thất bại: \(message)"
    case .getWeatherFailed(let message):
      return "Lấy thông tin thời tiết thất bại: \(message)"
    case .addDevToHomeFailed(let message):
      return "Thêm thiết bị vào Room thất bại: \(message)"
    // Camera Errors
    case .cameraInitFailed(let message):
      return "Khởi tạo camera thất bại: \(message)"
    case .notConnected(let message):
      return "Camera chưa kết nối: \(message)"
    case .connectionFailed(let message):
      return "Kết nối camera thất bại: \(message)"
    case .streamFailed(let message):
      return "Stream thất bại: \(message)"
    case .invalidParameter(let message):
      return "Tham số không hợp lệ: \(message)"
    case .removeRoomFailed(let message):
      return "Xóa phòng thất bại: \(message)"
    case .updateRoomNameFailed(let message):
      return "Cập nhật tên phòng thất bại"

    // Notifications Errors
    case .getPushStatusFailed(let message):
      return "Lấy trạng thái push notification thất bại: \(message)"
    case .setPushStatusFailed(let message):
      return "Cập nhật trạng thái push notification thất bại: \(message)"
    case .getDevicePushStatusFailed(let message):
      return "Lấy trạng thái push notification thiết bị thất bại: \(message)"
    case .setDevicePushStatusFailed(let message):
      return "Cập nhật trạng thái push notification thiết bị thất bại: \(message)"
    case .getFamilyPushStatusFailed(let message):
      return "Lấy trạng thái push notification gia đình thất bại: \(message)"
    case .setFamilyPushStatusFailed(let message):
      return "Cập nhật trạng thái push notification gia đình thất bại: \(message)"
    case .getNoticePushStatusFailed(let message):
      return "Lấy trạng thái push notification thông báo thất bại: \(message)"
    case .setNoticePushStatusFailed(let message):
      return "Cập nhật trạng thái push notification thông báo thất bại: \(message)"

    // General Errors
    case .unknown(let message):
      return "Lỗi không xác định: \(message)"
    case .networkError(let message):
      return "Lỗi mạng: \(message)"
    case .jsonError(let message):
      return "Lỗi xử lý JSON: \(message)"
    case .invalidHomeId(let message):
      return "invalidHomeId: \(message)"
    case .deviceOperationFailed(let message):
      return "Lỗi xử lý JSON: \(message)"
    case .getRoomListFailed(let message):
      return "Lỗi xử lý JSON: \(message)"
    case .removeDeviceFromHomeFailed(let message):
      return "Lỗi xử lý JSON: \(message)"
    case .getWifiSignalFailed(let message):
      return "Lấy cường độ tín hiệu WiFi thất bại: \(message)"

    }
  }

  var code: String {
    switch self {
    // Auth Errors
    case .sendCodeFailed: return "SEND_CODE_FAILED"
    case .registerFailed: return "REGISTER_FAILED"
    case .loginFailed: return "LOGIN_FAILED"
    case .logoutFailed: return "LOGOUT_FAILED"
    case .cancelAccountFailed: return "CANCEL ACCOUNT FAILED"
    case .verifyCodeFailed: return "VERIFY_CODE_FAILED"
    case .resetPasswordFailed: return "RESET_PASSWORD_FAILED"

    // Device Errors
    case .getTokenFailed: return "GET_TOKEN_FAILED"
    case .pairingFailed: return "PAIRING_FAILED"
    case .deviceNotFound: return "DEVICE_NOT_FOUND"
    case .getDeviceDetailFailed: return "GET_DEVICE_DETAIL_FAILED"
    case .invalidArguments: return "INVALID_ARGUMENTS"
    case .getDeviceListFailed: return "GET_DEVICE_LIST_FAILED"
    case .updateDeviceFailed: return "UPDATE_DEVICE_FAILED"
    case .deleteDeviceFailed: return "DELETE_DEVICE_FAILED"
    case .homeNotFound: return "HOME_NOT_FOUND"

    // User Errors
    case .updateNicknameFailed: return "UPDATE_NICKNAME_FAILED"
    case .userNotLoggedIn: return "USER_NOT_LOGGED_IN"
    case .getUserInfoFailed: return "GET_USER_INFO_FAILED"

    // Home Errors
    case .createHomeFailed: return "CREATE_HOME_FAILED"
    case .updateHomeFailed: return "UPDATE_HOME_FAILED"
    case .deleteHomeFailed: return "DELETE_HOME_FAILED"
    case .getHomeListFailed: return "GET_HOME_LIST_FAILED"
    case .getHomeDetailFailed: return "GET_HOME_DETAIL_FAILED"
    case .getWeatherFailed: return "GET_WEATHER_FAILED"
    case .removeRoomFailed: return "REMOVE_ROOM_FAILED"
    case .updateRoomNameFailed: return "UPDATE_ROOM_NAME_FAILED"
    case .addDevToHomeFailed: return "ADD DEVICE TO ROOM FAILED"
    case .removeDeviceFromHomeFailed: return "REMOVE DEVICE FROM HOME FAILED"
    case .getWifiSignalFailed: return "GET_WIFI_SIGNAL_FAILED"
    // Camera Errors
    case .cameraInitFailed: return "CAMERA_INIT_FAILED"
    case .notConnected: return "NOT_CONNECTED"
    case .connectionFailed: return "CONNECTION_FAILED"
    case .streamFailed: return "STREAM_FAILED"
    case .invalidParameter: return "INVALID_PARAMETER"

    // General Errors
    case .unknown: return "UNKNOWN_ERROR"
    case .networkError: return "NETWORK_ERROR"
    case .jsonError: return "JSON_ERROR"
    case .invalidHomeId(_):
      return "INVALID HOMEID"
    case .deviceOperationFailed(_):
      return "deviceOperationFailed"
    case .getRoomListFailed(_):
      return "getRoomListFailed"

    // Notifications Errors
    case .getPushStatusFailed: return "GET_PUSH_STATUS_FAILED"
    case .setPushStatusFailed: return "SET_PUSH_STATUS_FAILED"
    case .getDevicePushStatusFailed: return "GET_DEVICE_PUSH_STATUS_FAILED"
    case .setDevicePushStatusFailed: return "SET_DEVICE_PUSH_STATUS_FAILED"
    case .getFamilyPushStatusFailed: return "GET_FAMILY_PUSH_STATUS_FAILED"
    case .setFamilyPushStatusFailed: return "SET_FAMILY_PUSH_STATUS_FAILED"
    case .getNoticePushStatusFailed: return "GET_NOTICE_PUSH_STATUS_FAILED"
    case .setNoticePushStatusFailed: return "SET_NOTICE_PUSH_STATUS_FAILED"
    }
  }
}

// MARK: - Legacy Support
typealias TuyaAuthError = TuyaError

// MARK: - Common Error Handler
extension TuyaError {
  /// Hàm xử lý lỗi dùng chung cho các handler, trả về FlutterError qua result
  static func handleError(error: TuyaError, result: @escaping FlutterResult) {
    let code = error.code
    let message = error.errorDescription
    result(
      FlutterError(
        code: code,
        message: message,
        details: nil
      )
    )
  }
}
