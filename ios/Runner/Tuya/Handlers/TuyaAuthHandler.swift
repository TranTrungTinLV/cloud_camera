import Flutter
import Foundation
import ThingSmartBaseKit

/// Handler xử lý Flutter method calls cho authentication
/// Tách biệt logic xử lý Flutter channel và business logic
class TuyaAuthHandler {
  static let channelName = "tuya_auth"

  private let authService = TuyaAuthService.shared

  // MARK: - Flutter Plugin Registration

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: registrar.messenger())
    let handler = TuyaAuthHandler()

    channel.setMethodCallHandler { (call, result) in
      handler.handleMethodCall(call, result: result)
    }
  }

  // MARK: - Method Call Handler

  private func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = (call.arguments as? [String: Any]) ?? [:]

    switch call.method {
    case "sendVerifyCode":
      handleSendVerifyCode(args: args, result: result)
    case "verifyCode":
      handleVerifyCode(args: args, result: result)
    case "registerWithEmail":
      handleRegisterWithEmail(args: args, result: result)
    case "tuya_login":
      handleLogin(args: args, result: result)
    case "check_session":
      handleCheckSession(result: result)
    case "reset_password":
      handleResetPassword(args: args, result: result)
    case "logout":
      handleLogout(result: result)
    case "cancel_account":
      handleCancelAccount(result: result)
    case "loginFacebook":
      handleLoginFacebook(args: args, result: result)
    case "loginGoogle":
      handleLoginGoogle(args: args, result: result)
    case "loginApple":
      handleLoginApple(args: args, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - Individual Method Handlers

  private func handleSendVerifyCode(args: [String: Any], result: @escaping FlutterResult) {
    guard let email = args["email"] as? String,
      let countryCode = args["countryCode"] as? String,
      let type = args["type"] as? Int
    else {
      result(TuyaErrorHandler.invalidArgumentsError("Thiếu tham số: email, countryCode, type"))
      return
    }

    authService.sendVerifyCode(
      account: email,
      region: "",
      countryCode: countryCode,
      type: type
    ) { authResult in
      switch authResult {
      case .success:
        result(["success": true])
      case .failure(let error):
        let errorData = TuyaErrorHandler.createFlutterError(code: "SEND_CODE_ERROR", error: error)
        result(
          FlutterError(
            code: errorData["code"] as! String, message: errorData["message"] as? String,
            details: errorData["details"]))
      }
    }
  }

  private func handleVerifyCode(args: [String: Any], result: @escaping FlutterResult) {
    guard let email = args["email"] as? String,
      let countryCode = args["countryCode"] as? String,
      let code = args["code"] as? String,
      let type = args["type"] as? Int
    else {
      result(
        TuyaErrorHandler.invalidArgumentsError("Thiếu tham số: email, countryCode, code, type"))
      return
    }

    authService.checkCode(
      userName: email,
      region: nil,
      countryCode: countryCode,
      code: code,
      type: type
    ) { authResult in
      switch authResult {
      case .success(let isValid):
        if isValid {
          result("success")  // Trả về "success" giống Android
        } else {
          result(FlutterError(code: "VERIFY_FAILED", message: "Wrong OTP code", details: nil))
        }
      case .failure(let error):
        result(
          FlutterError(code: "VERIFY_FAILED", message: error.localizedDescription, details: nil))
      }
    }
  }
  // MARK: - Handler Register with Email
  private func handleRegisterWithEmail(args: [String: Any], result: @escaping FlutterResult) {
    guard let email = args["email"] as? String,
      let password = args["password"] as? String,
      let code = args["code"] as? String,
      let countryCode = args["countryCode"] as? String,
      let method = args["method"] as? String
    else {
      result(TuyaErrorHandler.invalidArgumentsError("Thiếu tham số register"))
      return
    }

    let callback: (Result<Void, TuyaError>) -> Void = { authResult in
      switch authResult {
      case .success:
        result(["success": true])
      case .failure(let error):
        let errorData = TuyaErrorHandler.createFlutterError(code: "REGISTER_FAILED", error: error)
        result(
          FlutterError(
            code: errorData["code"] as! String,
            message: errorData["message"] as? String,
            details: errorData["details"]
          )
        )
      }
    }

    if method == "email" {
      authService.registerEmail(
        email: email,
        password: password,
        code: code,
        countryCode: countryCode,
        completion: callback
      )
    } else if method == "phone" {
      authService.registerPhone(
        phone: email,
        password: password,
        code: code,
        countryCode: countryCode,
        completion: callback
      )
    } else {
      result(
        FlutterError(
          code: "INVALID_METHOD",
          message: "Phương thức không hợp lệ",
          details: method
        ))
    }
  }

  private func handleLogin(args: [String: Any], result: @escaping FlutterResult) {
    guard let account = args["account"] as? String,
      let password = args["password"] as? String,
      let countryCode = args["countryCode"] as? String,
      let method = args["method"] as? String
    else {
      result(TuyaErrorHandler.invalidArgumentsError("Thiếu tham số login"))
      return
    }
    // MARK: - Handler Login
    let handleLoginResult: (Result<Void, TuyaError>) -> Void = { authResult in
      switch authResult {
      case .success:
        let userInfo = self.authService.getCurrentUserInfo()
        result([
          "success": true,
          "uid": userInfo["uid"] ?? "",
          "username": userInfo["username"] ?? "",
          "phone": userInfo["phone"] ?? "",
          "sid": userInfo["sid"] ?? "",
        ])
      case .failure(let error):
        let errorCode = method == "email" ? "LOGIN_EMAIL_ERROR" : "LOGIN_PHONE_ERROR"
        let errorData = TuyaErrorHandler.createFlutterError(code: errorCode, error: error)
        result(
          FlutterError(
            code: errorData["code"] as! String,
            message: errorData["message"] as? String,
            details: errorData["details"]
          )
        )
      }
    }

    if method == "email" {
      authService.loginEmail(
        email: account,
        password: password,
        countryCode: countryCode,
        completion: handleLoginResult
      )
    } else if method == "phone" {
      authService.loginPhone(
        phone: account,
        password: password,
        countryCode: countryCode,
        completion: handleLoginResult
      )
    } else {
      result(
        FlutterError(
          code: "INVALID_METHOD",
          message: "Phương thức không hợp lệ",
          details: method
        ))
    }
  }
  // MARK: - Handler handleCheckSession
  private func handleCheckSession(result: @escaping FlutterResult) {
    let userInfo = authService.getCurrentUserInfo()
    result(userInfo)
  }
  // MARK: - Handler Logout
  private func handleLogout(result: @escaping FlutterResult) {
    print("vào đâyyyyy")
    authService.logout { authResult in
      switch authResult {
      case .success:
        result([
          "success": true,
          "message": "Yêu cầu hủy tài khoản thành công. Tài khoản sẽ bị xóa vĩnh viễn sau 1 tuần.",
        ])
      case .failure(let error):
        let errorData = TuyaErrorHandler.createFlutterError(
          code: "CANCEL_ACCOUNT_FAILED", error: error)
        result(
          FlutterError(
            code: errorData["code"] as! String,
            message: errorData["message"] as? String,
            details: errorData["details"]
          )
        )
      }
    }

  }
  // MARK: - Handler cancel Account

  private func handleCancelAccount(result: @escaping FlutterResult) {
    authService.cancelAccount { authResult in
      switch authResult {
      case .success:
        result([
          "success": true,
          "message": "Yêu cầu hủy tài khoản thành công. Tài khoản sẽ bị xóa vĩnh viễn sau 1 tuần.",
        ])
      case .failure(let error):
        let errorData = TuyaErrorHandler.createFlutterError(
          code: "CANCEL_ACCOUNT_FAILED", error: error)
        result(
          FlutterError(
            code: errorData["code"] as! String,
            message: errorData["message"] as? String,
            details: errorData["details"]
          )
        )
      }
    }
  }
  private func handleResetPassword(args: [String: Any], result: @escaping FlutterResult) {
    guard let email = args["email"] as? String,
      let newPassword = args["newPassword"] as? String,
      let code = args["emailCode"] as? String,
      let countryCode = args["countryCode"] as? String
    else {
      result(TuyaErrorHandler.invalidArgumentsError("Thiếu tham số reset password"))
      return
    }

    authService.resetPasswordByEmail(
      email: email,
      newPassword: newPassword,
      code: code,
      countryCode: countryCode
    ) { authResult in
      switch authResult {
      case .success:
        result(["success": true])
      case .failure(let error):
        let errorData = TuyaErrorHandler.createFlutterError(
          code: "RESET_PASSWORD_FAILED", error: error)
        result(
          FlutterError(
            code: errorData["code"] as! String,
            message: errorData["message"] as? String,
            details: errorData["details"]
          )
        )
      }
    }
  }

  // MARK: - Handler Facebook Login
  private func handleLoginFacebook(args: [String: Any], result: @escaping FlutterResult) {
    guard let countryCode = args["countryCode"] as? String,
      let token = args["token"] as? String
    else {
      result(TuyaErrorHandler.invalidArgumentsError("Thiếu tham số: countryCode, token"))
      return
    }

    authService.loginByFacebook(
      countryCode: countryCode,
      token: token
    ) { authResult in
      switch authResult {
      case .success:
        let userInfo = self.authService.getCurrentUserInfo()
        result([
          "success": true,
          "uid": userInfo["uid"] ?? "",
          "username": userInfo["username"] ?? "",
          "phone": userInfo["phone"] ?? "",
          "sid": userInfo["sid"] ?? "",
        ])
      case .failure(let error):
        let errorData = TuyaErrorHandler.createFlutterError(
          code: "FACEBOOK_LOGIN_ERROR", error: error)
        result(
          FlutterError(
            code: errorData["code"] as! String,
            message: errorData["message"] as? String,
            details: errorData["details"]
          )
        )
      }
    }
  }

  // MARK: - Handler Google Login
  private func handleLoginGoogle(args: [String: Any], result: @escaping FlutterResult) {
    guard let countryCode = args["countryCode"] as? String,
      let idToken = args["idToken"] as? String
    else {
      result(TuyaErrorHandler.invalidArgumentsError("Thiếu tham số: countryCode, idToken"))
      return
    }

    authService.loginByGoogle(
      countryCode: countryCode,
      idToken: idToken
    ) { authResult in
      switch authResult {
      case .success:
        let userInfo = self.authService.getCurrentUserInfo()
        result([
          "success": true,
          "uid": userInfo["uid"] ?? "",
          "username": userInfo["username"] ?? "",
          "phone": userInfo["phone"] ?? "",
          "sid": userInfo["sid"] ?? "",
        ])
      case .failure(let error):
        let errorData = TuyaErrorHandler.createFlutterError(
          code: "GOOGLE_LOGIN_ERROR", error: error)
        result(
          FlutterError(
            code: errorData["code"] as! String,
            message: errorData["message"] as? String,
            details: errorData["details"]
          )
        )
      }
    }
  }

  // MARK: - Handler Apple Login
  private func handleLoginApple(args: [String: Any], result: @escaping FlutterResult) {
    guard let countryCode = args["countryCode"] as? String,
      let idToken = args["idToken"] as? String,
      let extraInfo = args["extraInfo"] as? [String: Any]
    else {
      result(
        TuyaErrorHandler.invalidArgumentsError("Thiếu tham số: countryCode, idToken, extraInfo"))
      return
    }

    authService.loginByApple(
      countryCode: countryCode,
      idToken: idToken,
      extraInfo: extraInfo
    ) { authResult in
      switch authResult {
      case .success:
        let userInfo = self.authService.getCurrentUserInfo()
        result([
          "success": true,
          "uid": userInfo["uid"] ?? "",
          "username": userInfo["username"] ?? "",
          "phone": userInfo["phone"] ?? "",
          "sid": userInfo["sid"] ?? "",
        ])
      case .failure(let error):
        let errorData = TuyaErrorHandler.createFlutterError(
          code: "APPLE_LOGIN_ERROR", error: error)
        result(
          FlutterError(
            code: errorData["code"] as! String,
            message: errorData["message"] as? String,
            details: errorData["details"]
          )
        )
      }
    }
  }
}
