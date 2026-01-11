/// -------------------------------------------------------------------------
/// 📁 DeviceShareLinkHandler.swift
///
/// ✅ Mục đích:
/// Handler để tạo và quản lý liên kết chia sẻ thiết bị (share link / share code)
/// qua Flutter method channel
/// -------------------------------------------------------------------------

import Flutter
import Foundation
import ThingSmartBusinessExtensionKit  // SDK Tuya
import UIKit

class DeviceShareLinkHandler: NSObject, FlutterPlugin {
  private var channel: FlutterMethodChannel?

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "device_share_link_channel",
      binaryMessenger: registrar.messenger()
    )
    let instance = DeviceShareLinkHandler()
    instance.channel = channel
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "createShareInfo":
      createShareInfo(call: call, result: result)
    case "handleShareLink":
      handleShareLink(call: call, result: result)
    case "checkLink":
      validateShareCode(call: call, result: result)
    case "parseLink":
      getShareCodeInfo(call: call, result: result)
    case "validateShareCode":
      validateShareCode(call: call, result: result)
    case "getShareCodeInfo":
      getShareCodeInfo(call: call, result: result)
    case "acceptShare":
      acceptShare(call: call, result: result)
    case "removeReceiver":
      removeReceiver(call: call, result: result)
    case "getReceivers":
      getReceivers(call: call, result: result)
    // case "getShareReceivedUserList":
    //   getShareReceivedUserList(call: call, result: result)
    case "querySharedCount":
      querySharedCount(call: call, result: result)
    case "isSupportDeviceShare":
      isSupportDeviceShare(call: call, result: result)
    case "getSharerInfoDetail":
      getSharerInfoDetail(call: call, result: result)
    case "renameReceivedShareNickName":
      renameReceivedShareNickName(call: call, result: result)
    case "getSharerName":
      getSharerName(call: call, result: result)
    case "deleteSharedContact":
      deleteSharedContact(call: call, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - Methods

  private func createShareInfo(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let resId = args["resId"] as? String,
      let resTypeString = args["resType"] as? String,
      let spaceId = args["spaceId"] as? Int64,
      let shareTypeString = args["shareType"] as? String,
      let shareCount = args["shareCount"] as? Int32
    else {
      print("❗️createShareInfo: Invalid arguments. call.arguments = \(call.arguments ?? "nil")")
      DispatchQueue.main.async {
        result(
          FlutterError(
            code: "INVALID_ARGUMENTS",
            message: "Missing required arguments for createShareInfo",
            details: nil
          )
        )
      }
      return
    }

    let resType = convertResType(resTypeString)
    let shareType = convertShareType(shareTypeString)

    // Bước mới: kiểm tra supportShare
    ThingDeviceShareManager.supportShare(
      resId,
      resType: resType,
      success: { [weak self] supported in
        guard self != nil else { return }

        DispatchQueue.main.async {
          if supported {
            // Nếu được phép thì tiếp tục
            ThingDeviceShareManager.createShareInfo(
              resId,
              resType: resType,
              spaceId: spaceId,
              shareType: shareType,
              shareCount: shareCount,
              success: { shareInfo in
                DispatchQueue.main.async {
                  let dict: [String: Any] = [
                    "content": shareInfo.content ?? "",
                    "code": shareInfo.code ?? "",
                    "shortUrl": shareInfo.shortUrl ?? "",
                  ]
                  print("✅ createShareInfo success: \(dict)")
                  result(dict)
                }
              },
              failure: { error in
                DispatchQueue.main.async {
                  print("❌ createShareInfo failed: \(error.localizedDescription)")
                  result(
                    FlutterError(
                      code: "CREATE_SHARE_FAILED",
                      message: error.localizedDescription,
                      details: nil
                    )
                  )
                }
              }
            )
          } else {
            // Thiết bị / nhóm không hỗ trợ chia sẻ
            print("⚠️ supportShare = false for resId = \(resId)")
            result(
              FlutterError(
                code: "NOT_SUPPORTED",
                message: "Device or group does not support sharing",
                details: nil
              )
            )
          }
        }
      },
      failure: { error in
        // Lỗi gọi supportShare
        DispatchQueue.main.async {
          print("❌ supportShare error: \(error.localizedDescription)")
          result(
            FlutterError(
              code: "SUPPORT_SHARE_CHECK_FAILED",
              message: error.localizedDescription,
              details: nil
            )
          )
        }
      })
  }

  // MARK: - Get receivers (SAFE)
  private func getReceivers(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let resId = args["resId"] as? String,
      let resTypeString = args["resType"] as? String
    else {
      DispatchQueue.main.async {
        result(
          FlutterError(
            code: "INVALID_ARGUMENTS",
            message: "Missing resId, resType, page, or pageSize",
            details: nil))
      }
      return
    }

    let resType: ThingShareResType = (resTypeString.lowercased() == "group") ? .group : .device

    ThingDeviceShareManager.receivers(
      resId,
      resType: resType,
      page: Int32(1),
      pageSize: Int32(20),
      success: { [weak self] members in
        guard self != nil else { return }

        DispatchQueue.main.async {
          guard let rawList = members as? [AnyObject] else {
            result(
              FlutterError(
                code: "CAST_FAILED",
                message: "Unable to cast members list",
                details: nil))
            return
          }

          let out: [[String: Any]] = rawList.compactMap { m in
            // Helper to safely extract values with KVO safety
            func intVal(_ key: String) -> Int {
              guard m.responds(to: NSSelectorFromString(key)) else { return 0 }
              return (m.value(forKey: key) as? NSNumber)?.intValue ?? 0
            }
            func int64Val(_ key: String) -> Int64 {
              guard m.responds(to: NSSelectorFromString(key)) else { return 0 }
              return (m.value(forKey: key) as? NSNumber)?.int64Value ?? 0
            }
            func strVal(_ key: String) -> String {
              guard m.responds(to: NSSelectorFromString(key)) else { return "" }
              return (m.value(forKey: key) as? String) ?? ""
            }

            // Dò các key có thể chứa memberId
            let memberId: Int64 = {
              let keys = ["memberId", "shareMemberId", "receiverId"]
              for key in keys {
                let val = int64Val(key)
                if val != 0 { return val }
              }
              return 0
            }()

            return [
              "memberId": memberId,
              "uid": strVal("uid"),
              "account": strVal("account"),
              "userName": strVal("userName"),
              "nickName": strVal("nickName"),
              "iconUrl": strVal("iconUrl"),
              "shareMode": intVal("shareMode"),
              "shareTime": int64Val("shareTime"),
              "endTime": int64Val("endTime"),
            ]
          }

          result(out)
        }
      },
      failure: { error in
        DispatchQueue.main.async {
          result(
            FlutterError(
              code: "GET_RECEIVERS_FAILED",
              message: error.localizedDescription,
              details: nil))
        }
      }
    )
  }
  private func removeReceiver(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let resId = args["resId"] as? String,
      let memberIdAny = args["memberId"]
    else {
      DispatchQueue.main.async {
        print("Thiếu tham số truyền vào:::: ")
        result(
          FlutterError(
            code: "INVALID_ARGS",
            message: "memberId, resId, resType required",
            details: nil))
      }
      return
    }

    // Handle resType as either Int or String
    let resType: ThingShareResType
    if let resTypeInt = args["resType"] as? Int {
      resType = (resTypeInt == 2) ? .group : .device
      print("resType (Int):::: \(resTypeInt) -> \(resType)")
    } else if let resTypeString = args["resType"] as? String {
      resType = (resTypeString.lowercased() == "group") ? .group : .device
      print("resType (String):::: \(resTypeString) -> \(resType)")
    } else {
      DispatchQueue.main.async {
        result(
          FlutterError(
            code: "INVALID_ARGS",
            message: "resType must be Int or String",
            details: nil))
      }
      return
    }

    print("resId:::: \(resId)")
    print("memberIdAny:::: \(memberIdAny)")

    let memberId: Int64
    if let v = memberIdAny as? Int64 {
      memberId = v
    } else if let v = memberIdAny as? Int {
      memberId = Int64(v)
    } else if let v = memberIdAny as? NSNumber {
      memberId = v.int64Value
    } else {
      DispatchQueue.main.async {
        result(
          FlutterError(
            code: "INVALID_MEMBER_ID",
            message: "memberId must be an integer",
            details: nil))
      }
      return
    }

    ThingDeviceShareManager.removeReceiver(
      Int(memberId),
      resId: resId,
      resType: resType,
      success: {

        DispatchQueue.main.async {
          result(true)
        }
      },
      failure: { error in
        print("[removeReceiver] ❌ failure callback from ThingDeviceShareManager, error:", error)
        DispatchQueue.main.async {
          result(
            FlutterError(
              code: "REMOVE_FAILED",
              message: "Failed to remove receiver",
              details: error.localizedDescription))
        }
      })

  }
  // MARK: - Helper methods (cần implement)
  private func convertResType(_ type: String) -> ThingShareResType {
    return type.lowercased() == "group" ? .group : .device
  }

  private func convertShareType(_ type: String) -> ThingDeviceShareType {
    switch type.lowercased() {
    case "email":
      return .email
    case "message", "sms":  // nếu SDK dùng tên .message hoặc .sms
      return .message
    case "wechat":
      return .wechat
    case "copy":
      return .copy
    case "more":
      return .more
    case "contact":
      return .contact
    default:
      return .copy
    }
  }

  // Placeholder implementations cho các methods còn thiếu
  private func handleShareLink(call: FlutterMethodCall, result: @escaping FlutterResult) {
    result(FlutterMethodNotImplemented)
  }

  /// Validate share code (check if code is still valid)
  /// Equivalent to Android's parseShortLinkAvailability
  /// - Parameters:
  ///   - call: Flutter method call with 'code' argument
  ///   - result: Flutter result callback with Boolean
  private func validateShareCode(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let code = args["code"] as? String
    else {
      print("❗️validateShareCode: Invalid arguments. call.arguments = \(call.arguments ?? "nil")")
      DispatchQueue.main.async {
        result(
          FlutterError(
            code: "INVALID_ARGUMENTS",
            message: "Missing required 'code' argument for validateShareCode",
            details: nil
          )
        )
      }
      return
    }

    print("🔄 validateShareCode: Validating share code: \(code)")

    ThingDeviceShareManager.validate(
      code,
      success: { [weak self] valid in
        guard self != nil else { return }

        DispatchQueue.main.async {
          print("✅ validateShareCode: Code is \(valid ? "valid" : "invalid")")
          result(valid)
        }
      },
      failure: { error in
        DispatchQueue.main.async {
          print("❌ validateShareCode failed: \(error.localizedDescription)")
          result(
            FlutterError(
              code: "VALIDATE_CODE_FAILED",
              message: error.localizedDescription,
              details: nil
            )
          )
        }
      }
    )
  }

  /// Get share code information (device details)
  /// Equivalent to Android's parseSharedDeviceLinkResult
  /// - Parameters:
  ///   - call: Flutter method call with 'code' argument
  ///   - result: Flutter result callback with device info map
  private func getShareCodeInfo(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let code = args["code"] as? String
    else {
      print("❗️getShareCodeInfo: Invalid arguments. call.arguments = \(call.arguments ?? "nil")")
      DispatchQueue.main.async {
        result(
          FlutterError(
            code: "INVALID_ARGUMENTS",
            message: "Missing required 'code' argument for getShareCodeInfo",
            details: nil
          )
        )
      }
      return
    }

    print("🔄 getShareCodeInfo: Getting info for share code: \(code)")

    ThingDeviceShareManager.shareCodeInfo(
      code,
      success: { [weak self] info in
        guard self != nil else { return }

        DispatchQueue.main.async {
          // info is not Optional in this callback

          // Map to match Android's response format
          let dict: [String: Any] = [
            "resId": info.resId ?? "",
            "resType": info.resType.rawValue,
            "resName": info.resName ?? "",
            "nickName": info.nickName ?? "",
          ]

          print("✅ getShareCodeInfo success: \(dict)")
          result(dict)
        }
      },
      failure: { error in
        DispatchQueue.main.async {
          print("❌ getShareCodeInfo failed: \(error.localizedDescription)")
          result(
            FlutterError(
              code: "GET_SHARE_INFO_FAILED",
              message: error.localizedDescription,
              details: nil
            )
          )
        }
      }
    )
  }

  /// Accept share invite using share code
  /// - Parameters:
  ///   - call: Flutter method call with 'code' argument
  ///   - result: Flutter result callback
  private func acceptShare(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let code = args["code"] as? String
    else {
      print("❗️acceptShare: Invalid arguments. call.arguments = \(call.arguments ?? "nil")")
      DispatchQueue.main.async {
        result(
          FlutterError(
            code: "INVALID_ARGUMENTS",
            message: "Missing required 'code' argument for acceptShare",
            details: nil
          )
        )
      }
      return
    }

    print("🔄 acceptShare: Attempting to accept share with code: \(code)")

    ThingDeviceShareManager.accept(
      code,
      success: { [weak self] in
        guard self != nil else { return }

        DispatchQueue.main.async {
          print("✅ acceptShare: Successfully accepted share invite with code: \(code)")
          result(true)
        }
      },
      failure: { error in
        DispatchQueue.main.async {
          print("❌ acceptShare failed: \(error.localizedDescription)")
          result(
            FlutterError(
              code: "ACCEPT_SHARE_FAILED",
              message: error.localizedDescription,
              details: nil
            )
          )
        }
      }
    )
  }

  // MARK: - Get Share Received User List
  // private func getShareReceivedUserList(call: FlutterMethodCall, result: @escaping FlutterResult) {
  //   ThingDeviceShareManager.sharers({ [weak self] sharers in
  //     guard self != nil else { return }

  //     DispatchQueue.main.async {
  //       guard let sharerList = sharers else {
  //         result([])
  //         return
  //       }

  //       let out: [[String: Any]] = sharerList.compactMap { sharer in
  //         return [
  //           "memberId": sharer.memberId,
  //           "homeId": sharer.homeId,
  //           "userName": sharer.userName ?? "",
  //           "remarkName": sharer.remarkName ?? "",
  //           "mobile": sharer.mobile ?? "",
  //           "userAccount": sharer.userAccount ?? "",
  //           "iconUrl": sharer.iconUrl ?? "",
  //           "headPic": sharer.headPic ?? ""
  //         ]
  //       }

  //       print("✅ getShareReceivedUserList: \(out.count) users")
  //       result(out)
  //     }
  //   }, failure: { error in
  //     DispatchQueue.main.async {
  //       print("❌ getShareReceivedUserList failed: \(error.localizedDescription)")
  //       result(FlutterError(
  //         code: "GET_SHARE_RECEIVED_USERS_FAILED",
  //         message: error.localizedDescription,
  //         details: nil
  //       ))
  //     }
  //   })
  // }

  // MARK: - Query Shared Count
  private func querySharedCount(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let resId = args["resId"] as? String,
      let sharedType = args["sharedType"] as? Int
    else {
      DispatchQueue.main.async {
        result(
          FlutterError(
            code: "INVALID_ARGUMENTS",
            message: "Missing resId or sharedType",
            details: nil
          ))
      }
      return
    }

    let resType: ThingShareResType = (sharedType == 2) ? .group : .device

    ThingDeviceShareManager.remainingShareTimes(
      resId,
      resType: resType,
      success: { count in
        DispatchQueue.main.async {
          print("✅ querySharedCount: \(count)")
          result(count)
        }
      },
      failure: { error in
        DispatchQueue.main.async {
          print("❌ querySharedCount failed: \(error.localizedDescription)")
          result(
            FlutterError(
              code: "QUERY_SHARED_COUNT_FAILED",
              message: error.localizedDescription,
              details: nil
            ))
        }
      }
    )
  }

  // MARK: - Is Support Device Share
  private func isSupportDeviceShare(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let resId = args["resId"] as? String,
      let resType = args["resType"] as? Int
    else {
      DispatchQueue.main.async {
        result(false)
      }
      return
    }

    let shareResType: ThingShareResType = (resType == 2) ? .group : .device

    ThingDeviceShareManager.supportShare(
      resId,
      resType: shareResType,
      success: { supported in
        DispatchQueue.main.async {
          print("✅ isSupportDeviceShare: \(supported)")
          result(supported)
        }
      },
      failure: { error in
        DispatchQueue.main.async {
          print("❌ isSupportDeviceShare failed: \(error.localizedDescription)")
          result(false)
        }
      }
    )
  }

  // MARK: - Get Sharer Info Detail
  private func getSharerInfoDetail(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let memberId = args["memberId"] as? Int
    else {
      DispatchQueue.main.async {
        result(
          FlutterError(
            code: "INVALID_ARGUMENTS",
            message: "Missing memberId",
            details: nil
          ))
      }
      return
    }

    ThingDeviceShareManager.sharerDetail(
      memberId,
      success: { [weak self] detail in
        guard self != nil else { return }

        DispatchQueue.main.async {
          // detail is not Optional in callback
          let devices: [[String: Any]] =
            detail.devices.compactMap { device in
              return [
                "devId": device.devId ?? "",
                "name": device.name ?? "",
                "iconUrl": device.iconUrl ?? "",
              ]
            } ?? []

          let userInfo: [String: Any] = [
            "mobile": detail.mobile ?? "",
            "remarkName": detail.remarkName ?? "",
            "devices": devices,
          ]

          print("✅ getSharerInfoDetail: \(userInfo)")
          result(userInfo)
        }
      },
      failure: { error in
        DispatchQueue.main.async {
          print("❌ getSharerInfoDetail failed: \(error.localizedDescription)")
          result(
            FlutterError(
              code: "GET_SHARER_INFO_FAILED",
              message: error.localizedDescription,
              details: nil
            ))
        }
      }
    )
  }

  // MARK: - Rename Received Share Nick Name
  private func renameReceivedShareNickName(call: FlutterMethodCall, result: @escaping FlutterResult)
  {
    guard let args = call.arguments as? [String: Any],
      let memberId = args["memberId"] as? Int,
      let name = args["name"] as? String
    else {
      DispatchQueue.main.async {
        result(
          FlutterError(
            code: "INVALID_ARGUMENTS",
            message: "Missing memberId or name",
            details: nil
          ))
      }
      return
    }

    ThingDeviceShareManager.updateSharer(
      memberId,
      name: name,
      success: {
        DispatchQueue.main.async {
          print("✅ renameReceivedShareNickName success")
          result(true)
        }
      },
      failure: { error in
        DispatchQueue.main.async {
          print("❌ renameReceivedShareNickName failed: \(error.localizedDescription)")
          result(
            FlutterError(
              code: "RENAME_FAILED",
              message: error.localizedDescription,
              details: nil
            ))
        }
      }
    )
  }

  // MARK: - Get Sharer Name
  private func getSharerName(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let resId = args["resId"] as? String,
      let resType = args["resType"] as? Int
    else {
      DispatchQueue.main.async {
        result("")
      }
      return
    }

    let shareResType: ThingShareResType = (resType == 2) ? .group : .device

    ThingDeviceShareManager.sharerName(
      resId,
      resType: shareResType,
      success: { name in
        DispatchQueue.main.async {
          print("✅ getSharerName: \(name ?? "")")
          result(name ?? "")
        }
      },
      failure: { error in
        DispatchQueue.main.async {
          print("❌ getSharerName failed: \(error.localizedDescription)")
          result("")
        }
      }
    )
  }

  // MARK: - Delete Shared Contact
  private func deleteSharedContact(call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
      let uid = args["uid"] as? String
    else {
      DispatchQueue.main.async {
        result(
          FlutterError(
            code: "INVALID_ARGUMENTS",
            message: "Missing uid",
            details: nil
          ))
      }
      return
    }

    // iOS likely uses memberId instead of uid for this operation
    // Try to get memberId from the uid or use removeSharer
    guard let memberId = Int(uid) else {
      DispatchQueue.main.async {
        result(
          FlutterError(
            code: "INVALID_UID",
            message: "uid must be convertible to Int (memberId)",
            details: nil
          ))
      }
      return
    }

    ThingDeviceShareManager.removeSharer(
      memberId,
      success: {
        DispatchQueue.main.async {
          print("✅ deleteSharedContact success for uid: \(uid)")
          result(true)
        }
      },
      failure: { error in
        DispatchQueue.main.async {
          print("❌ deleteSharedContact failed: \(error.localizedDescription)")
          result(
            FlutterError(
              code: "DELETE_CONTACT_FAILED",
              message: error.localizedDescription,
              details: nil
            ))
        }
      }
    )
  }

}
