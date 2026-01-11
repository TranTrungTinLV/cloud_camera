import Flutter
import Foundation
import ThingSmartBaseKit

/// Handler cho channel "tuya_alert_message"
@objc class TuyaAlertMessageHandler: NSObject, FlutterPlugin {
  static let channelName = "tuya_alert_message"

  private let alertService: TuyaAlertMessageService
  private let imageDecryptService: ImageDecryptService

  // MARK: - Flutter Plugin Registration
  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: channelName,
      binaryMessenger: registrar.messenger()
    )
    let instance = TuyaAlertMessageHandler()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  override init() {
    self.alertService = TuyaAlertMessageService()
    self.imageDecryptService = ImageDecryptService.shared
    super.init()
  }

  // MARK: - Method Call Handler
  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getAllMessages":
      handleGetAllMessages(call: call, result: result)
    case "queryAlertDays":
      handleQueryAlertDays(call: call, result: result)
    case "getAlertListForDay":
      handleGetAlertListForDay(call: call, result: result)
    case "getAlertClassifications":
      handleGetAlertClassifications(result: result)
    case "deleteMessageByIds":
      handleDeleteMessageByIds(call: call, result: result)
    case "bulkDeleteMessages":
      handleBulkDeleteMessages(call: call, result: result)

    // 🔑 Giải mã ảnh
    case "downloadAndDecryptToFile":
      handleDownloadAndDecryptToFile(call: call, result: result)
    case "downloadAndDecryptToBytes":
      handleDownloadAndDecryptToBytes(call: call, result: result)

    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - Alert APIs (giữ nguyên code cũ của bạn)
  private func handleGetAllMessages(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any] else {
      result(FlutterError(code: "INVALID_ARGS", message: "Invalid arguments", details: nil))
      return
    }

    let offset = args["offset"] as? Int ?? 0
    let limit = args["limit"] as? Int ?? 30

    alertService.getAllMessages(offset: offset, limit: limit) { messages, error in
      if let error = error {
        result(
          FlutterError(
            code: "GET_MESSAGES_FAILED", message: error.localizedDescription, details: nil))
      } else {
        result(messages)
      }
    }
  }

  private func handleQueryAlertDays(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let devId = args["devId"] as? String
    else {
      result(FlutterError(code: "INVALID_ARGS", message: "Invalid arguments", details: nil))
      return
    }

    let year = args["year"] as? Int ?? 2025
    let month = args["month"] as? Int ?? 1

    alertService.queryAlertDays(deviceId: devId, year: year, month: month) { days, error in
      if let error = error {
        result(
          FlutterError(
            code: "QUERY_ALERT_DAYS_FAILED", message: error.localizedDescription, details: nil))
      } else {
        result(days ?? [])
      }
    }
  }

  private func handleGetAlertListForDay(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let devId = args["devId"] as? String,
      let startTime = args["startTime"] as? Int
    else {
      result(FlutterError(code: "INVALID_ARGS", message: "Invalid arguments", details: nil))
      return
    }

    let msgCodes = args["msgCodes"] as? [String] ?? ["ipc_motion", "ipc_human", "ipc_bang"]

    alertService.getAlertListForDay(startTime: startTime, deviceId: devId, msgCodes: msgCodes) {
      alerts, error in
      if let error = error {
        result(
          FlutterError(
            code: "GET_ALERT_LIST_FAILED", message: error.localizedDescription, details: nil))
      } else {
        result(alerts)
      }
    }
  }

  private func handleGetAlertClassifications(result: @escaping FlutterResult) {
    alertService.getAlertClassifications { classifications, error in
      if let error = error {
        result(
          FlutterError(
            code: "GET_ALERT_CLASSIFICATIONS_FAILED", message: error.localizedDescription,
            details: nil))
      } else {
        result(classifications)
      }
    }
  }

  /// Xử lý xóa messages theo danh sách message IDs
  private func handleDeleteMessageByIds(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any] else {
      result(FlutterError(code: "INVALID_ARGS", message: "Missing arguments", details: nil))
      return
    }

    guard let messageIds = args["ids"] as? [String] else {
      result(
        FlutterError(
          code: "INVALID_ARGS", message: "Missing or invalid ids parameter", details: nil))
      return
    }

    // Kiểm tra array không rỗng
    guard !messageIds.isEmpty else {
      result(FlutterError(code: "EMPTY_IDS", message: "ids cannot be empty", details: nil))
      return
    }

    alertService.deleteMessageByIds(messageIds: messageIds) { success, error in
      if let error = error {
        result(
          FlutterError(
            code: "DELETE_MESSAGES_FAILED", message: error.localizedDescription, details: nil))
      } else {
        result(success)
      }
    }
  }

  /// Xử lý xóa hàng loạt messages (bulk delete)
  private func handleBulkDeleteMessages(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any] else {
      result(FlutterError(code: "INVALID_ARGS", message: "Missing arguments", details: nil))
      return
    }

    guard let messageIds = args["ids"] as? [String] else {
      result(
        FlutterError(
          code: "INVALID_ARGS", message: "Missing or invalid ids parameter", details: nil))
      return
    }

    // Kiểm tra array không rỗng
    guard !messageIds.isEmpty else {
      result(FlutterError(code: "EMPTY_IDS", message: "ids cannot be empty", details: nil))
      return
    }

    print("🗑️ TuyaAlertMessageHandler: bulkDeleteMessages count=\(messageIds.count)")

    alertService.bulkDeleteMessages(messageIds: messageIds) { success, error in
      if let error = error {
        print("❌ bulkDeleteMessages failed: \(error.localizedDescription)")
        result(
          FlutterError(
            code: "BULK_DELETE_FAILED", message: error.localizedDescription, details: nil))
      } else {
        print("✅ bulkDeleteMessages success")
        result(success)
      }
    }
  }

  // MARK: - Image Decryption
  private func handleDownloadAndDecryptToFile(
    call: FlutterMethodCall, result: @escaping FlutterResult
  ) {
    guard let args = call.arguments as? [String: Any],
      let url = args["url"] as? String
    else {
      result(FlutterError(code: "INVALID_ARGS", message: "Missing url parameter", details: nil))
      return
    }

    let key = args["key"] as? String
    imageDecryptService.downloadAndDecryptToFile(url: url, key: key) { decryptResult in
      switch decryptResult {
      case .success(let filePath):
        result(filePath)
      case .failure(let error):
        result(
          FlutterError(
            code: "DECRYPT_TO_FILE_FAILED", message: error.localizedDescription, details: nil))
      }
    }
  }

  private func handleDownloadAndDecryptToBytes(
    call: FlutterMethodCall, result: @escaping FlutterResult
  ) {
    guard let args = call.arguments as? [String: Any],
      let url = args["url"] as? String
    else {
      result(FlutterError(code: "INVALID_ARGS", message: "Missing url parameter", details: nil))
      return
    }

    let key = args["key"] as? String
    imageDecryptService.downloadAndDecryptToBytes(url: url, key: key) { decryptResult in
      switch decryptResult {
      case .success(let data):
        result(FlutterStandardTypedData(bytes: data))
      case .failure(let error):
        result(
          FlutterError(
            code: "DECRYPT_TO_BYTES_FAILED", message: error.localizedDescription, details: nil))
      }
    }
  }
}
