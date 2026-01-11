import Foundation

#if canImport(ThingSmartBaseKit)
  import ThingSmartBaseKit
  import ThingSmartDeviceKit

  /// Service xử lý logic business cho alert messages
  class TuyaAlertMessageService: NSObject {

    // MARK: - Properties
    private let messageManager: ThingSmartMessage

    // Shared reusable camera message instance creator
    private func createCameraMessage(deviceId: String) -> ThingSmartCameraMessage? {
      return ThingSmartCameraMessage(deviceId: deviceId, timeZone: .current)
    }

    override init() {
      self.messageManager = ThingSmartMessage()
      super.init()
    }

    // MARK: - Public Methods

    /// Lấy tất cả messages với pagination
    /// - Parameters:
    ///   - offset: Vị trí bắt đầu
    ///   - limit: Số lượng messages tối đa
    ///   - completion: Callback trả về kết quả
    func getAllMessages(
      offset: Int,
      limit: Int,
      completion: @escaping ([[String: Any]]?, Error?) -> Void
    ) {
//      print("get messageList: offset\(offset) -- limit:: \(limit) ")
      // Kiểm tra user đã login chưa
      guard ThingSmartUser.sharedInstance().isLogin else {
        let error = NSError(
          domain: "TuyaAlertMessageService",
          code: -1,
          userInfo: [NSLocalizedDescriptionKey: "User not logged in"]
        )
        completion(nil, error)
        return
      }

      // Lấy tất cả messages từ Tuya message center
      messageManager.getList(
        limit,
        offset: offset,
        success: { [weak self] messageList in
//          print("get messageList: \(messageList)")
          let messages = self?.convertMessageListToDict(messageList ?? []) ?? []
          completion(messages, nil)
        },
        failure: { error in
          print("❌ Failed to get messages: \(error?.localizedDescription ?? "unknown")")
          let nsError = NSError(
            domain: "TuyaAlertMessageService",
            code: -2,
            userInfo: [
              NSLocalizedDescriptionKey: error?.localizedDescription ?? "Failed to get messages"
            ]
          )
          completion(nil, nsError)
        }
      )
    }

    /// Query các ngày có alert trong tháng
    /// - Parameters:
    ///   - year: Năm
    ///   - month: Tháng
    ///   - deviceId: Tuỳ chọn - lọc theo thiết bị
    ///   - completion: Callback trả về mảng ngày (1...31)
    func queryAlertDays(
      deviceId: String,
      year: Int,
      month: Int,
      completion: @escaping ([Int]?, Error?) -> Void
    ) {

      // Tạo cameraMessage cho đúng device và timezone
      guard let cameraMessage = createCameraMessage(deviceId: deviceId) else {
        completion([], nil)
        return
      }

      cameraMessage.messageDays(
        forYear: year,
        month: month,
        success: { result in
          guard let result = result else {
            completion([], nil)
            return
          }

          var days: [Int] = []
          for dateStr in result {
            if let dayInt = Int(dateStr) {
              days.append(dayInt)
            }
          }

          let sortedDays = days.sorted()
          completion(sortedDays, nil)
        },
        failure: { error in
          completion(nil, error)
        }
      )
    }

    /// Lấy danh sách alert cho một ngày cụ thể
    /// - Parameters:
    ///   - startTime: Thời gian bắt đầu (timestamp)
    ///   - deviceId: Device ID
    ///   - msgCodes: Danh sách mã message types
    ///   - completion: Callback trả về kết quả
    func getAlertListForDay(
      startTime: Int,
      deviceId: String,
      msgCodes: [String],
      completion: @escaping ([[String: Any]]?, Error?) -> Void
    ) {
      // Tính endTime = cuối ngày
      let startDate = Date(timeIntervalSince1970: TimeInterval(startTime))
      var calendar = Calendar.current
      calendar.timeZone = .current

      // Lấy thời điểm đầu ngày hôm sau
      guard let nextDay = calendar.date(byAdding: .day, value: 1, to: startDate) else {
        completion([], nil)
        return
      }

      let endTime = Int(nextDay.timeIntervalSince1970) - 1  // 23:59:59

      print("📅 getAlertListForDay: start=\(startTime), end=\(endTime)")

      let cameraMessage = ThingSmartCameraMessage(deviceId: deviceId, timeZone: .current)

      cameraMessage?.messages(
        withMessageCodes: msgCodes,
        offset: 0,
        limit: 100,
        startTime: startTime,
        endTime: endTime,
        customParams: [:],
        success: { [weak self] result in
          guard let self = self else {
            completion([], nil)
            return
          }

          // Process messages với encryption key nếu cần
          self.processMessagesWithEncryption(result ?? []) { processedMessages in
            completion(processedMessages, nil)
          }
        },
        failure: { error in
          print("❌ getAlertListForDay failed: \(error?.localizedDescription ?? "unknown")")
          completion(nil, error)
        }
      )
    }

    //MARK: tính thời gian
    private func startAndEndOfDay(year: Int, month: Int, day: Int) -> (Int, Int) {
      var calendar = Calendar.current
      calendar.timeZone = .current

      var components = DateComponents()
      components.year = year
      components.month = month
      components.day = day

      let startDate = calendar.date(from: components)!
      let startTimestamp = Int(startDate.timeIntervalSince1970)

      let endDate = calendar.date(byAdding: .day, value: 1, to: startDate)!
      let endTimestamp = Int(endDate.timeIntervalSince1970)

      return (startTimestamp, endTimestamp)
    }

    /// Lấy danh sách các loại alert classifications
    /// - Parameter completion: Callback trả về kết quả
    func getAlertClassifications(completion: @escaping ([[String: Any]]?, Error?) -> Void) {
      print("🏷️ TuyaAlertMessageService: getAlertClassifications")

      // Trả về danh sách các loại alert classifications phổ biến từ Tuya
      let classifications = [
        [
          "code": "ipc_motion",
          "name": "Motion Detection",
          "description": "Motion detected in camera view",
        ],
        [
          "code": "ipc_human",
          "name": "Human Detection",
          "description": "Human detected in camera view",
        ],
        [
          "code": "ipc_bang",
          "name": "Sound Detection",
          "description": "Sound detected by camera",
        ],
        [
          "code": "ipc_cry",
          "name": "Cry Detection",
          "description": "Cry sound detected",
        ],
        [
          "code": "ipc_face",
          "name": "Face Detection",
          "description": "Face detected in camera view",
        ],
        [
          "code": "ipc_linger",
          "name": "Loitering Detection",
          "description": "Person loitering detected",
        ],
        [
          "code": "doorbell_bell",
          "name": "Doorbell Ring",
          "description": "Doorbell button pressed",
        ],
        [
          "code": "pir",
          "name": "PIR Motion",
          "description": "PIR sensor motion detected",
        ],
      ]

      completion(classifications, nil)
    }

    /// Xóa danh sách messages theo message IDs
    /// - Parameters:
    ///   - messageIds: Danh sách message IDs cần xóa
    ///   - completion: Callback trả về kết quả (success: true/false, error nếu có)
    func deleteMessageByIds(
      messageIds: [String],
      completion: @escaping (Bool, Error?) -> Void
    ) {
      print("🗑️ TuyaAlertMessageService: deleteMessageByIds count=\(messageIds.count)")

      // Kiểm tra user đã login chưa
      guard ThingSmartUser.sharedInstance().isLogin else {
        let error = NSError(
          domain: "TuyaAlertMessageService",
          code: -1,
          userInfo: [NSLocalizedDescriptionKey: "User not logged in"]
        )
        completion(false, error)
        return
      }

      // Kiểm tra danh sách messageIds không rỗng
      guard !messageIds.isEmpty else {
        let error = NSError(
          domain: "TuyaAlertMessageService",
          code: -3,
          userInfo: [NSLocalizedDescriptionKey: "Message IDs list is empty"]
        )
        completion(false, error)
        return
      }

      // Gọi API xóa messages từ Tuya SDK
      messageManager.delete(
        messageIds,
        success: {
          print("✅ Delete messages success")
          completion(true, nil)
        },
        failure: { error in
          print("❌ Delete messages failed: \(error?.localizedDescription ?? "unknown")")
          let nsError = NSError(
            domain: "TuyaAlertMessageService",
            code: -4,
            userInfo: [
              NSLocalizedDescriptionKey: error?.localizedDescription ?? "Failed to delete messages"
            ]
          )
          completion(false, nsError)
        }
      )
    }

    /// Xóa hàng loạt messages (bulk delete) - tương tự deleteMessageByIds
    /// - Parameters:
    ///   - messageIds: Danh sách message IDs cần xóa
    ///   - completion: Callback trả về kết quả (success: true/false, error nếu có)
    func bulkDeleteMessages(
      messageIds: [String],
      completion: @escaping (Bool, Error?) -> Void
    ) {
      print("🗑️ TuyaAlertMessageService: bulkDeleteMessages count=\(messageIds.count)")

      // Kiểm tra user đã login chưa
      guard ThingSmartUser.sharedInstance().isLogin else {
        let error = NSError(
          domain: "TuyaAlertMessageService",
          code: -1,
          userInfo: [NSLocalizedDescriptionKey: "User not logged in"]
        )
        completion(false, error)
        return
      }

      // Kiểm tra danh sách messageIds không rỗng
      guard !messageIds.isEmpty else {
        let error = NSError(
          domain: "TuyaAlertMessageService",
          code: -3,
          userInfo: [NSLocalizedDescriptionKey: "Message IDs list is empty"]
        )
        completion(false, error)
        return
      }

      // Gọi API xóa messages từ Tuya SDK (sử dụng cùng API như deleteMessageByIds)
      messageManager.delete(
        messageIds,
        success: {
          print("✅ bulkDeleteMessages success")
          completion(true, nil)
        },
        failure: { error in
          print("❌ bulkDeleteMessages failed: \(error?.localizedDescription ?? "unknown")")
          let nsError = NSError(
            domain: "TuyaAlertMessageService",
            code: -4,
            userInfo: [
              NSLocalizedDescriptionKey: error?.localizedDescription
                ?? "Failed to bulk delete messages"
            ]
          )
          completion(false, nsError)
        }
      )
    }

    // MARK: - Private Helper Methods

    /// Convert ThingSmartMessageListModel array to dictionary format
    private func convertMessageListToDict(_ messageList: [Any]) -> [[String: Any]] {
      return convertUniversalMessageListToDict(messageList)
    }

    /// Convert cả ThingSmartCameraMessageModel và ThingSmartMessageListModel array thành dictionary format
    private func convertUniversalMessageListToDict(_ messageList: [Any]) -> [[String: Any]] {
      return messageList.compactMap { message in

        if let cameraModel = message as? ThingSmartCameraMessageModel {
          let encryptKey = self.extractEncryptKeyFromExtendParams(
            cameraModel.extendParams as NSDictionary?)
          return convertCameraMessageModelToDict(cameraModel, encryptKey: encryptKey)
        } else if let messageModel = message as? ThingSmartMessageListModel {
          return convertMessageModelToDict(messageModel)
        }
        return nil
      }
    }

    /// Process messages and fetch encryption keys if needed
    private func processMessagesWithEncryption(
      _ messageList: [Any],
      completion: @escaping ([[String: Any]]) -> Void
    ) {
      // Không cần async processing vì SDK không có getEncryptKey method
      // Chỉ cần convert messages thông thường và để encryptKey từ extendParams hoặc empty
      let processedMessages = messageList.compactMap { message in
        if let cameraModel = message as? ThingSmartCameraMessageModel {
          // Thử extract encryptKey từ extendParams nếu có
          let encryptKey = self.extractEncryptKeyFromExtendParams(
            cameraModel.extendParams as NSDictionary?)
          return self.convertCameraMessageModelToDict(cameraModel, encryptKey: encryptKey)
        } else if let messageModel = message as? ThingSmartMessageListModel {
          return self.convertMessageModelToDict(messageModel)
        }
        return nil
      }
      completion(processedMessages)
    }

    /// Extract encrypt key from extendParams if exists
    private func extractEncryptKeyFromExtendParams(_ extendParams: NSDictionary?) -> String? {
      guard let params = extendParams else { return nil }

      // Thử các key có thể chứa encrypt key
      if let encryptKey = params["encryptKey"] as? String {
        return encryptKey
      }

      if let encryptKey = params["encrypt_key"] as? String {
        return encryptKey
      }

      if let encryptKey = params["secretKey"] as? String {
        return encryptKey
      }

      return nil
    }

    /// Convert single ThingSmartMessageListModel to dictionary
    private func convertMessageModelToDict(_ messageModel: ThingSmartMessageListModel) -> [String:
      Any]
    {
      let devName = ThingSmartDevice(deviceId: messageModel.msgSrcId)?.deviceModel.name ?? ""

      // Convert attachment list
      var attachments: [[String: Any]] = []
      for attachment in messageModel.attachPicList {
        let attachmentDict: [String: Any] = [
          "url": attachment.url,
          "thumbUrl": attachment.thumbUrl,
          "isVideo": attachment.isVideo,
        ]
        attachments.append(attachmentDict)
      }

      // Get rotation info if available
      var rotationAngle: Int = 0
      if let extendParams = messageModel.extendParams {
        switch extendParams.rotate {
        case .up:
          rotationAngle = 0
        case .right:
          rotationAngle = 90
        case .down:
          rotationAngle = 180
        case .left:
          rotationAngle = 270
        default:
          rotationAngle = 0
        }
      }
      let messageDict: [String: Any] = [
        "id": messageModel.msgId,
        "msgType": messageModel.msgType,
        "msgTypeContent": messageModel.msgTypeContent,
        "msgCode": messageModel.msgCode,
        "msgContent": messageModel.msgContent,
        "msgSrcId": messageModel.msgSrcId,
        "actionURL": messageModel.actionURL,
        "icon": messageModel.icon,
        "attachPics": messageModel.attachPics,
        "attachVideos": [],  // TODO: Extract from attachments if needed
        "attachAudios": [],  // TODO: Extract from attachments if needed
        "alarmType": messageModel.alarmType,
        "homeId": messageModel.homeID,
        "homeName": messageModel.homeName,
        "hasNotRead": messageModel.hasNotRead,
        "isExpirePics": false,  // TODO: Get from message model if available
        "isExpireVideos": false,  // TODO: Get from message model if available
        "encryptKey": "",  // TODO: Get from message model if available
        "extendParams": "",  // TODO: Serialize extendParams if needed
        "imageRotate": rotationAngle,
        "time": messageModel.time,
        "dateTime": messageModel.dateTime,
        "devId": messageModel.msgSrcId,
        "devName": devName,
        "devIcon": messageModel.icon,
        "roomId": 0,  // TODO: Get from message model if available
        "roomName": "",  // TODO: Get from message model if available
        "title": messageModel.msgContent,
        "attachments": attachments,
      ]

      return messageDict
    }

    /// Convert single ThingSmartCameraMessageModel to dictionary with optional encryptKey
    private func convertCameraMessageModelToDict(
      _ messageModel: ThingSmartCameraMessageModel,
      encryptKey: String?
    ) -> [String: Any] {

      // Convert attachment list for camera messages
      var attachments: [[String: Any]] = []

      // Handle attachPic (single picture path)
      if let attachPic = messageModel.attachPic, !attachPic.isEmpty {
        let attachmentDict: [String: Any] = [
          "url": attachPic,
          "thumbUrl": attachPic,
          "isVideo": false,
        ]
        attachments.append(attachmentDict)
      }

      // Handle attachVideos (array of video URLs)
      if let attachVideos = messageModel.attachVideos as? [String] {
        for videoUrl in attachVideos {
          if !videoUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let attachmentDict: [String: Any] = [
              "url": videoUrl,
              "thumbUrl": "",
              "isVideo": true,
            ]
            attachments.append(attachmentDict)
          }
        }
      }

      // Handle attachAudios (array of audio URLs)
      if let attachAudios = messageModel.attachAudios as? [String] {
        for audioUrl in attachAudios {
          if !audioUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            let attachmentDict: [String: Any] = [
              "url": audioUrl,
              "thumbUrl": "",
              "isVideo": false,
              "isAudio": true,
            ]
            attachments.append(attachmentDict)
          }
        }
      }

      // Convert extendParams to string if it exists
      var extendParamsString = ""
      if let extendParams = messageModel.extendParams {
        if let jsonData = try? JSONSerialization.data(withJSONObject: extendParams),
          let jsonString = String(data: jsonData, encoding: .utf8)
        {
          extendParamsString = jsonString
        }
      }

      let messageDict: [String: Any] = [
        "id": messageModel.msgId ?? "",
        "msgType": "",  // Không có trong model
        "msgTypeContent": messageModel.msgTypeContent ?? "",
        "msgCode": messageModel.msgCode ?? "",
        "msgContent": messageModel.msgContent ?? "",
        "msgSrcId": messageModel.msgSrcId ?? "",
        "actionURL": "",  // Không có trong model
        "icon": "",  // Không có trong model
        "attachPics": messageModel.attachPic ?? "",  // Sử dụng attachPic thay vì attachPics
        "attachVideos": messageModel.attachVideos ?? [],
        "attachAudios": messageModel.attachAudios ?? [],
        "alarmType": "",  // Không có trong model
        "homeId": "",  // Không có trong model
        "homeName": "",  // Không có trong model
        "hasNotRead": false,  // Không có trong model
        "isExpirePics": false,  // Không có trong model
        "isExpireVideos": false,  // Không có trong model
        "encryptKey": encryptKey ?? "",  // Sử dụng encryptKey được truyền vào
        "extendParams": extendParamsString,
        "imageRotate": 0,  // Không có trong model
        "time": messageModel.time,
        "dateTime": messageModel.dateTime ?? "",
        "devId": messageModel.msgSrcId ?? "",
        "devName": ThingSmartDevice(deviceId: messageModel.msgSrcId ?? "")?.deviceModel.name ?? "",
        "devIcon": "",  // Không có trong model
        "roomId": 0,  // Không có trong model
        "roomName": "",  // Không có trong model
        "title": messageModel.msgTitle ?? "",
        "attachments": attachments,
        "isNeedPullEncryKey": messageModel.isNeedPullEncryKey,
        "sourceIds": messageModel.sourceIds ?? [],
        "isEncryption": true,
      ]

      return messageDict
    }
  }
#else
  /// Fallback stubs for environments where ThingSmartBaseKit is not available (lint/build tools)
  class TuyaAlertMessageService: NSObject {
    func getAllMessages(
      offset: Int, limit: Int, completion: @escaping ([[String: Any]]?, Error?) -> Void
    ) {
      completion([], nil)
    }

    func getMessagesByDeviceId(
      deviceId: String, offset: Int, limit: Int,
      completion: @escaping ([String: Any]?, Error?) -> Void
    ) {
      completion(["messages": []], nil)
    }

    func queryAlertDays(
      year: Int, month: Int, deviceId: String? = nil, completion: @escaping ([Int]?, Error?) -> Void
    ) {
      completion([], nil)
    }

    func getAlertListForDay(
      startTime: Int, deviceId: String, msgCodes: [String],
      completion: @escaping ([[String: Any]]?, Error?) -> Void
    ) {
      completion([], nil)
    }

    func getAlertClassifications(completion: @escaping ([[String: Any]]?, Error?) -> Void) {
      completion([], nil)
    }

    func getVideoUrl(messageId: String, completion: @escaping (String?, Error?) -> Void) {
      completion(nil, nil)
    }
  }
#endif
