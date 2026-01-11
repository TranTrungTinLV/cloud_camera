import Foundation
import ThingSmartBaseKit
import ThingSmartHomeKit

/// Service xử lý Home management với Tuya SDK
/// Theo tài liệu: https://developer.tuya.com/en/docs/app-development/iOS_family?id=Kaixeor409hck
class TuyaHomeService {
  static let shared = TuyaHomeService()

  private let homeManager: ThingSmartHomeManager
  private var currentHome: ThingSmartHome?
  private init() {
    homeManager = ThingSmartHomeManager()
    currentHome = nil
  }
  // MARK: Get Current UID user
  func getCurrentUserUid() -> String? {
    return ThingSmartUser.sharedInstance().uid
  }

  // MARK: - Home Creation and Management

  /// Tạo home mới
  /// - Parameters:
  ///   - homeName: Tên của home
  ///   - geoName: Địa chỉ của home
  ///   - rooms: Danh sách tên phòng cho home
  ///   - latitude: Vĩ độ của home
  ///   - longitude: Kinh độ của home
  ///   - completion: Callback trả về homeId hoặc error
  func createHome(
    homeName: String,
    geoName: String,
    rooms: [String],
    latitude: Double,
    longitude: Double,
    completion: @escaping (Result<Int64, TuyaError>) -> Void
  ) {
    homeManager.addHome(
      withName: homeName,
      geoName: geoName,
      rooms: rooms,
      latitude: latitude,
      longitude: longitude,
      success: { homeId in
        completion(.success(Int64(homeId)))
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Failed to create home"
        completion(.failure(.createHomeFailed(message)))
      }
    )
  }

  /// Lấy `homeId` đầu tiên nếu đã có home; nếu chưa có thì tạo một home mặc định và trả về `homeId`
  /// - Parameter completion: Callback trả về `homeId` hoặc error
  func getOrCreateFirstHomeId(completion: @escaping (Result<Int64, TuyaError>) -> Void) {
    homeManager.getHomeList(
      success: { homes in
        if let homes = homes, let firstHome = homes.first {
          completion(.success(Int64(firstHome.homeId)))
          return
        }

        // Không có home nào -> tạo home mặc định
        self.createHome(
          homeName: "My Home",
          geoName: "Default",
          rooms: [],
          latitude: 0.0,
          longitude: 0.0,
          completion: completion
        )
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Failed to get home list"
        completion(.failure(.getHomeListFailed(message)))
      }
    )
  }

  /// Lấy danh sách homes với devices details
  /// - Parameter completion: Callback trả về danh sách homes với devices hoặc error
  func getHomeListWithDevices(completion: @escaping (Result<[[String: Any]], TuyaError>) -> Void) {
    // ✅ Luôn fetch từ server để đảm bảo có dữ liệu mới nhất
    self.fetchHomesFromServer(completion: completion)
  }
  private func processHomesData(
    _ homes: [ThingSmartHomeModel],
    completion: @escaping (Result<[[String: Any]], TuyaError>) -> Void
  ) {
    guard !homes.isEmpty else {
      completion(.success([]))
      return
    }

    var homeListWithDevices: [[String: Any]] = []
    let group = DispatchGroup()
    var errorOccurred: TuyaError?

    for homeModel in homes {
      // ✅ Kiểm tra cache trước khi fetch
      // if !homeManager.hasHomeCache(homeModel.homeId) {
      group.enter()

      let home = ThingSmartHome(homeId: homeModel.homeId)
      home?.getDataWithSuccess(
        { _ in
          let homeData = self.convertHomeToDict(home!)
          homeListWithDevices.append(homeData)
          group.leave()
        },
        failure: { error in
          if errorOccurred == nil {
            let message = error?.localizedDescription ?? "Failed to get home details"
            errorOccurred = .getHomeDetailFailed(message)
          }
          group.leave()
        })
    }

    group.notify(queue: .main) {
      if let error = errorOccurred {
        completion(.failure(error))
      } else {
        completion(.success(homeListWithDevices))
      }
    }
  }

  private func fetchHomesFromServer(
    completion: @escaping (Result<[[String: Any]], TuyaError>) -> Void
  ) {
    homeManager.getHomeList(
      success: { [weak self] homes in
        guard let self = self, let homes = homes else {
          completion(.success([]))
          return
        }
        self.processHomesData(homes, completion: completion)
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Failed to get home list"
        completion(.failure(.getHomeListFailed(message)))
      }
    )
  }

  // ✅ Đơn giản hóa convertHomeToDict để tránh compiler timeout
  private func convertHomeToDict(_ home: ThingSmartHome) -> [String: Any] {
    var homeData: [String: Any] = [:]

    // Basic home info
    if let homeModel = home.homeModel {
      homeData["homeId"] = homeModel.homeId
      homeData["name"] = homeModel.name ?? ""
      homeData["geoName"] = homeModel.geoName ?? ""
      homeData["latitude"] = homeModel.latitude
      homeData["longitude"] = homeModel.longitude
    }
    // ✅ Merge deviceList + sharedDeviceList thành 1
    let ownedDevices = convertDeviceList(home.deviceList).map { dict -> [String: Any] in
      var copy = dict
      copy["isShared"] = false
      return copy
    }
    let sharedDevices = convertDeviceList(home.sharedDeviceList).map { dict -> [String: Any] in
      var copy = dict
      copy["isShared"] = true
      return copy
    }

    // Device list - chính chủ
    homeData["deviceList"] = ownedDevices + sharedDevices

    // Room list
    homeData["roomList"] = convertRoomList(home.roomList)

    // Group list
    homeData["groupList"] = convertGroupList(home.groupList)

    // ✅ Shared devices
    //        homeData["sharedDeviceList"] = convertDeviceList(home.sharedDeviceList)
    // Shared groups
    //        homeData["sharedGroupList"] = convertGroupList(home.sharedGroupList)

    return homeData
  }

  // ✅ Tách các helper functions để đơn giản hóa
  private func convertDeviceList(_ deviceList: [Any]?) -> [[String: Any]] {
    guard let deviceList = deviceList as? [ThingSmartDeviceModel] else {
      return []
    }

    return deviceList.map { device in
      return self.convertDeviceToDict(device)
    }
  }

  private func convertRoomList(_ roomList: [Any]?) -> [[String: Any]] {
    guard let roomList = roomList as? [ThingSmartRoomModel] else {
      return []
    }

    return roomList.map { room in
      return [
        "roomId": room.roomId,
        "name": room.name ?? "",
      ]
    }
  }

  private func convertGroupList(_ groupList: [Any]?) -> [[String: Any]] {
    guard let groupList = groupList as? [ThingSmartGroupModel] else {
      return []
    }

    return groupList.map { group in
      return [
        "groupId": group.groupId ?? "",
        "name": group.name ?? "",
        "productId": group.productId ?? "",
      ]
    }
  }

  // MARK: - Home Management

  /// Xóa home
  /// - Parameters:
  ///   - homeId: ID của home cần xóa
  ///   - completion: Callback kết quả
  //  func deleteHome(
  //    homeId: Int64,
  //    completion: @escaping (Result<Void, TuyaError>) -> Void
  //  ) {
  //    let home = ThingSmartHome(homeId: homeId)
  //    guard let home = home else {
  //      completion(.failure(.invalidArguments("Invalid homeId: \(homeId)")))
  //      return
  //    }
  //
  //    home.dismissHome(
  //      success: {
  //        completion(.success(()))
  //      },
  //      failure: { error in
  //        let message = error?.localizedDescription ?? "Failed to delete home"
  //        completion(.failure(.deleteHomeFailed(message)))
  //      }
  //    )
  //  }

  // MARK: - Utility Methods

  /// Kiểm tra homeId có hợp lệ không
  /// - Parameter homeId: ID cần kiểm tra
  /// - Returns: True nếu hợp lệ
  func isValidHomeId(_ homeId: Int64) -> Bool {
    return homeId > 0
  }

  // MARK: - Device Management Methods

  /// Lấy thông tin chi tiết một device theo ID
  /// - Parameters:
  ///   - devId: Device ID cần tìm
  ///   - completion: Callback trả về device data hoặc error
  func getDeviceById(
    devId: String, completion: @escaping (Result<[String: Any], TuyaError>) -> Void
  ) {
//    print("🔍 [TuyaHomeService] getDeviceById called for devId: \(devId)")

    homeManager.getHomeList(
      success: { homes in
        //        print("🔍 [TuyaHomeService] Found \(homes?.count ?? 0) homes")
        guard let homes = homes, !homes.isEmpty else {
          print("❌ [TuyaHomeService] No homes found")
          completion(.failure(.getDeviceDetailFailed("No homes found")))
          return
        }

        let dispatchGroup = DispatchGroup()
        var foundDevice: [String: Any]?
        var hasError = false

        for (index, homeModel) in homes.enumerated() {
          dispatchGroup.enter()

          let home = ThingSmartHome(homeId: homeModel.homeId)
          home?.getDataWithSuccess(
            { homeModel in
              let allDeviceArrays: [[ThingSmartDeviceModel]] = [
                home?.deviceList as? [ThingSmartDeviceModel] ?? [],
                home?.sharedDeviceList as? [ThingSmartDeviceModel] ?? [],
                home?.localDeviceList as? [ThingSmartDeviceModel] ?? [],
              ]

              // Tìm device trong danh sách devices của home này
              outerLoop: for deviceArray in allDeviceArrays {
                for device in deviceArray {
                  if device.devId == devId {
                    // tìm thấy rồi
                    foundDevice = self.convertDeviceToDict(device)
                    break outerLoop
                  }
                }
              }
              dispatchGroup.leave()
            },
            failure: { error in
              print(
                "❌ [TuyaHomeService] Failed to get home data: \(error?.localizedDescription ?? "unknown")"
              )
              if !hasError {
                hasError = true
                let message = error?.localizedDescription ?? "Failed to get device detail"
                completion(.failure(.getDeviceDetailFailed(message)))
              }
              dispatchGroup.leave()
            })
        }

        dispatchGroup.notify(queue: .main) {
          if !hasError {
            if let deviceData = foundDevice {
              completion(.success(deviceData))
            } else {
              print("❌ [TuyaHomeService] Device with ID \(devId) not found in any home")
              completion(.failure(.getDeviceDetailFailed("Device with ID \(devId) not found")))
            }
          }
        }
      },
      failure: { error in
        print(
          "❌ [TuyaHomeService] Failed to get home list: \(error?.localizedDescription ?? "unknown")"
        )
        let message = error?.localizedDescription ?? "Failed to get home list"
        completion(.failure(.getHomeListFailed(message)))
      }
    )
  }

  /// Lấy danh sách phòng (room) của home hiện tại (homeId mặc định hoặc đang xài)
  /// - Parameter completion: Callback trả về mảng room (roomId, name) hoặc error
  /// Lấy danh sách phòng (room) của home hiện tại (ưu tiên home đầu tiên nếu chưa có currentHome)
  func getRoomListInCurrentHome(completion: @escaping (Result<[String: Any], TuyaError>) -> Void) {
    homeManager.getHomeList(
      success: { homes in
        guard let homes = homes, !homes.isEmpty else {
          completion(.failure(.homeNotFound("Không tìm thấy home nào trong tài khoản")))
          return
        }

        // Lấy homeId đầu tiên (hoặc bạn có thể chọn homeId mặc định)
        let homeId = homes[0].homeId
        guard let home = ThingSmartHome(homeId: homeId) else {
          completion(.failure(.homeNotFound("Không khởi tạo được home")))
          return
        }

        home.getDataWithSuccess(
          { _ in
            let rooms = home.roomList as? [ThingSmartRoomModel] ?? []
            let roomDicts: [[String: Any]] = rooms.map { room in
              [
                "roomId": room.roomId,
                "name": room.name ?? "",
              ]
            }
            // Trả về cả thông tin home và danh sách room
            let result: [String: Any] = [
              "home": [
                "homeId": home.homeId,
                "name": home.homeModel?.name ?? "",
                "geoName": home.homeModel?.geoName ?? "",
                "latitude": home.homeModel?.latitude ?? 0.0,
                "longitude": home.homeModel?.longitude ?? 0.0,
              ],
              "rooms": roomDicts,
            ]
            completion(.success(result))
          },
          failure: { error in
            let message = error?.localizedDescription ?? "Lỗi lấy danh sách phòng"
            completion(.failure(.getRoomListFailed(message)))
          }
        )
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Lỗi lấy danh sách home"
        completion(.failure(.getHomeListFailed(message)))
      }
    )
  }

  //MARK: Lấy danh sách thiết bị trong phòng và chưa thuộc phòng
  func getDevicesOfRoom(
    homeId: Int64, roomId: Int64,
    completion: @escaping (
      Result<(devicesInRoom: [[String: Any]], devicesNotInRoom: [[String: Any]]), TuyaError>
    ) -> Void
  ) {
    guard let home = ThingSmartHome(homeId: homeId) else {
      completion(.failure(.homeNotFound("Không khởi tạo được home")))
      return
    }

    home.getDataWithSuccess(
      { _ in

        let allDevices = home.deviceList as? [ThingSmartDeviceModel] ?? []

        let allRooms = home.roomList as? [ThingSmartRoomModel] ?? []
        //        // // In ra tất cả roomId để so sánh
        //         for room in allRooms {
        //           print("Room ID: \(room.roomId), Room Name: \(room.name ?? "No name")")
        //         }

        // Tìm room theo roomId
        guard let room = allRooms.first(where: { $0.roomId == roomId }) else {
          completion(.failure(.getRoomListFailed("Không tìm thấy room với ID: \(roomId)")))
          return
        }

        // Lọc thiết bị thuộc phòng này
        let devicesInRoom = allDevices.filter { $0.roomId == room.roomId }
        let devicesInRoomIds = Set(devicesInRoom.map { $0.devId ?? "" })
        // Thiết bị chưa thuộc phòng này = thiết bị home - thiết bị phòng
        let devicesNotInRoom = allDevices.filter { !devicesInRoomIds.contains($0.devId ?? "") }
        let devicesInRoomArr = devicesInRoom.map { self.convertDeviceToDict($0) }
        let devicesNotInRoomArr = devicesNotInRoom.map { self.convertDeviceToDict($0) }
        print("devicesInRoom:::  \(roomId) là \(devicesInRoom) ")
        print("devicesNotInRoom:::  \(roomId) là \(devicesNotInRoom) ")
        completion(
          .success((devicesInRoom: devicesInRoomArr, devicesNotInRoom: devicesNotInRoomArr)))
      },
      failure: { error in
        completion(
          .failure(.getHomeDetailFailed(error?.localizedDescription ?? "Lỗi lấy dữ liệu home")))
      }
    )
  }
  /// Tạo phòng (room) mới trong home hiện tại (homeId mặc định hoặc đang xài)
  /// - Parameters:
  ///   - roomName: Tên phòng cần tạo
  ///   - completion: Callback trả về roomId, name hoặc error
  func addRoomToCurrentHome(
    roomName: String, completion: @escaping (Result<[String: Any], TuyaError>) -> Void
  ) {
    homeManager.getHomeList(
      success: { homes in
        guard let homes = homes, !homes.isEmpty else {
          completion(.failure(.homeNotFound("Không tìm thấy home nào trong tài khoản")))
          return
        }
        let homeId = homes[0].homeId
        guard let home = ThingSmartHome(homeId: homeId) else {
          completion(.failure(.homeNotFound("Không khởi tạo được home")))
          return
        }
        home.getDataWithSuccess(
          { _ in
            home.addRoom(
              withName: roomName,
              completion: { roomModel in
                print("Thêm phòng thành công: \(roomModel.roomId) - \(roomModel.name ?? "")")
                let roomDict: [String: Any] = [
                  "roomId": roomModel.roomId,
                  "name": roomModel.name ?? "",
                ]
                completion(.success(roomDict))
              },
              failure: { error in
                let message = error?.localizedDescription ?? "Lỗi tạo phòng mới"
                print("Lỗi khi thêm phòng: \(message)")
                completion(.failure(.createHomeFailed(message)))
              })
          },
          failure: { error in
            let message = error?.localizedDescription ?? "Lỗi lấy dữ liệu home"
            completion(.failure(.getHomeDetailFailed(message)))
          }
        )
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Lỗi lấy danh sách home"
        completion(.failure(.getHomeListFailed(message)))
      }
    )
  }

  //MARK: Xóa phòng (room) khỏi home hiện tại
  /// - Parameters:
  ///   - roomId: ID của phòng cần xóa
  ///   - completion: Callback trả về kết quả thành công hoặc error
  func removeRoomFromHome(
    roomId: Int64,
    completion: @escaping (Result<String, TuyaError>) -> Void
  ) {
    homeManager.getHomeList(
      success: { homes in
        guard let homes = homes, !homes.isEmpty else {
          completion(.failure(.homeNotFound("Không tìm thấy home nào trong tài khoản")))
          return
        }
        let homeId = homes[0].homeId
        guard let home = ThingSmartHome(homeId: homeId) else {
          completion(.failure(.homeNotFound("Không khởi tạo được home")))
          return
        }
        home.getDataWithSuccess(
          { _ in
            home.removeRoom(
              withRoomId: roomId,
              success: {
                print("Xóa phòng thành công: roomId = \(roomId)")
                completion(.success("Xóa phòng thành công"))
              },
              failure: { error in
                let message = error?.localizedDescription ?? "Lỗi xóa phòng"
                print("Lỗi khi xóa phòng: \(message)")
                completion(.failure(.removeRoomFailed(message)))
              }
            )
          },
          failure: { error in
            let message = error?.localizedDescription ?? "Lỗi lấy dữ liệu home"
            completion(.failure(.getHomeDetailFailed(message)))
          }
        )
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Lỗi lấy danh sách home"
        completion(.failure(.getHomeListFailed(message)))
      }
    )
  }
  // MARK: - Helper Methods

  /// Chuyển đổi ThingSmartDeviceModel thành Dictionary với đầy đủ dps data
  /// Tương tự như modelToDict trong Android
  private func convertDeviceToDict(_ device: ThingSmartDeviceModel) -> [String: Any] {

    // // 🔍 LOG CHI TIẾT THÔNG TIN THIẾT BỊ
    // print("\n" + String(repeating: "=", count: 60))
    // print("DEVICE INFORMATION (convertDeviceToDict)")
    // print(String(repeating: "=", count: 60))
    // print("Device ID: \(device.devId ?? "N/A")")
    // print("Name: \(device.name ?? "N/A")")
    // print("Product ID: \(device.productId ?? "N/A")")
    // print("Category: \(device.category ?? "N/A") / Code: \(device.categoryCode ?? "N/A")")
    // print("IP: \(device.ip ?? "N/A")")
    // print("MAC: \(device.mac ?? "N/A")")
    // print("UUID: \(device.uuid ?? "N/A")")
    // print("\n--- VERSION INFO ---")
    // print("Firmware (verSw): \(device.verSw ?? "NOT AVAILABLE")")
    // print("Product Ver: \(device.productVer ?? "N/A")")
    // print("\n--- STATUS ---")
    // print("Online: \(device.isOnline)")
    // print("Cloud Online: \(device.isCloudOnline)")
    // print("Local Online: \(device.isLocalOnline)")
    // print("Shared: \(device.isShare)")
    // print("\n--- DPS DATA ---")
    // let dps = device.dps ?? [:]
    // print("Total DPS: \(dps.count)")
    // if !dps.isEmpty {
    //   dps.forEach { print("  DP[\($0.key)]: \($0.value)") }
    // }
    // print(String(repeating: "=", count: 60) + "\n")

    var deviceDict: [String: Any] = [:]

    // Basic device info
    deviceDict["devId"] = device.devId ?? ""
    deviceDict["name"] = device.name ?? ""
    deviceDict["iconUrl"] = device.iconUrl ?? ""
    deviceDict["isOnline"] = device.isOnline
    deviceDict["isCloudOnline"] = device.isCloudOnline
    deviceDict["isLocalOnline"] = device.isLocalOnline
    deviceDict["isShare"] = device.isShare

    // ✅ QUAN TRỌNG: Thêm dps data
    let rawDps = device.dps ?? [:]
    let rawDpCodes = device.dpCodes ?? [:]

    deviceDict["dps"] = rawDps
    deviceDict["dpCodes"] = rawDpCodes

    // Additional device properties
    deviceDict["productId"] = device.productId ?? ""
    deviceDict["gwType"] = device.gwType ?? ""
    deviceDict["pv"] = device.pv ?? ""
    deviceDict["verSw"] = device.verSw ?? ""  // 🆕 Firmware version
    deviceDict["latitude"] = device.latitude ?? 0.0
    deviceDict["longitude"] = device.longitude ?? 0.0
    deviceDict["localKey"] = device.localKey ?? ""
    deviceDict["uuid"] = device.uuid ?? ""
    deviceDict["homeId"] = device.homeId ?? ""
    deviceDict["timezoneId"] = device.timezoneId ?? ""
    deviceDict["nodeId"] = device.nodeId ?? ""
    deviceDict["parentId"] = device.parentId ?? ""
    deviceDict["roomId"] = device.roomId ?? ""
    deviceDict["devKey"] = device.devKey ?? ""
    deviceDict["homeDisplayOrder"] = device.homeDisplayOrder
    deviceDict["sharedTime"] = device.sharedTime
    deviceDict["accessType"] = device.accessType
    deviceDict["schema"] = device.schema ?? ""
    deviceDict["category"] = device.category ?? ""
    deviceDict["categoryCode"] = device.categoryCode ?? ""
    deviceDict["cadv"] = device.cadv ?? ""
    deviceDict["productVer"] = device.productVer ?? ""
    deviceDict["uiName"] = device.uiName ?? ""
    deviceDict["uiId"] = device.ui ?? ""
    deviceDict["ip"] = device.ip ?? ""
    deviceDict["mac"] = device.mac ?? ""

    return deviceDict
  }

  /// Hàm lấy home mặc định nếu currentHome chưa có (ví dụ lấy home đầu tiên trong danh sách)
  private func getDefaultHome() -> ThingSmartHome? {
    // Có thể lấy từ UserDefaults hoặc homeManager.getHomeList, ở đây ví dụ trả về nil
    return nil
  }

  func deleteHomesWithoutDevices(completion: @escaping (Result<Int, TuyaError>) -> Void) {
    homeManager.getHomeList(
      success: { homes in
        guard let homes = homes, !homes.isEmpty else {
          completion(.success(0))
          return
        }
        let dispatchGroup = DispatchGroup()
        var deletedCount = 0
        for homeModel in homes {
          guard let home = ThingSmartHome(homeId: homeModel.homeId) else { continue }
          dispatchGroup.enter()
          home.getDataWithSuccess(
            { _ in
              let devices = home.deviceList as? [ThingSmartDeviceModel] ?? []
              if devices.isEmpty {
                home.dismiss(
                  success: {
                    deletedCount += 1
                    dispatchGroup.leave()
                  },

                  failure: { _ in
                    dispatchGroup.leave()
                  })
              } else {
                dispatchGroup.leave()
              }
            },
            failure: { _ in
              dispatchGroup.leave()
            })
        }
        print("deletedCount:::: \(deletedCount)")
        dispatchGroup.notify(queue: .main) {
          completion(.success(deletedCount))
        }
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Lỗi lấy danh sách home"
        completion(.failure(.getHomeListFailed(message)))
      }
    )
  }

  func getRoomListOfHome(
    homeId: Int64, completion: @escaping (Result<[[String: Any]], TuyaError>) -> Void
  ) {
    guard let home = ThingSmartHome(homeId: homeId) else {
      completion(.failure(.homeNotFound("Không khởi tạo được home")))
      return
    }
    home.getDataWithSuccess(
      { _ in
        let rooms = home.roomList as? [ThingSmartRoomModel] ?? []
        let roomDicts = rooms.map { room in
          [
            "roomId": room.roomId,
            "name": room.name ?? "",
          ]
        }
        completion(.success(roomDicts))
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Lỗi lấy danh sách phòng"
        completion(.failure(.getRoomListFailed(message)))
      })
  }
  // MARK: - Thêm thiết bị vào phòng (room)
  func addDeviceToRoom(
    roomId: Int64,
    devId: String,
    homeId: String,
    completion: @escaping (Result<String, TuyaError>) -> Void
  ) {
    // Convert homeId to Int64 safely
    guard let homeIdInt64 = Int64(homeId) else {
      let error = TuyaError.invalidParameter("Invalid home ID format: \(homeId)")
      completion(.failure(error))
      return
    }
    guard let smartRoom = ThingSmartRoom(roomId: roomId, homeId: homeIdInt64) else {
      completion(.failure(.homeNotFound("Không khởi tạo được room với ID \(roomId)")))
      return
    }
    // Keep a strong reference to smartRoom to prevent deallocation
    // Using a simple retention mechanism if needed, but the closure capture [smartRoom] should suffice.
    // However, since it's hanging, we force retention via a temporary property or just rely on the closure capture being stricter?
    // Let's rely on the closure capture but ensure we are ON THE MAIN THREAD for the call itself too.

    DispatchQueue.main.async {
      smartRoom.addDevice(
        withDeviceId: devId,
        success: { [smartRoom] in
          // Capture smartRoom to keep it alive until this block executes
          print(
            "✅ [TuyaHomeService] Successfully added device \(devId) to room \(roomId) (Retained: \(smartRoom))"
          )
          completion(.success("Thêm thiết bị vào phòng thành công"))
        },
        failure: { [smartRoom] error in
          // Capture smartRoom to keep it alive
          let message = error?.localizedDescription ?? "Lỗi thêm thiết bị vào phòng"
          print("❌ [TuyaHomeService] Failed to add device: \(message) (Retained: \(smartRoom))")
          completion(.failure(.addDevToHomeFailed(message)))
        })
    }
  }

  // MARK: - Xoá thiết bị khỏi phòng (room)
  func removeDeviceFromRoom(
    roomId: Int64,
    devId: String,
    homeId: String,
    completion: @escaping (Result<String, TuyaError>) -> Void
  ) {

    guard let homeIdInt64 = Int64(homeId) else {
      let error = TuyaError.invalidParameter("Invalid home ID format: \(homeId)")
      completion(.failure(error))
      return
    }
    guard let smartRoom = ThingSmartRoom(roomId: roomId, homeId: homeIdInt64) else {
      completion(.failure(.homeNotFound("Không khởi tạo được room với ID \(roomId)")))
      return
    }
    print("🔄 [TuyaHomeService] Removing device \(devId) from room \(roomId)")
    smartRoom.removeDevice(
      withDeviceId: devId,
      success: {
        print("✅ [TuyaHomeService] Successfully removed device \(devId) from room \(roomId)")
        completion(.success("Xoá thiết bị khỏi phòng thành công"))
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Lỗi xoá thiết bị khỏi phòng"
        print(
          "❌ [TuyaHomeService] Failed to remove device \(devId) from room \(roomId): \(message)")
        completion(.failure(.removeRoomFailed(message)))
      })

  }

  //MARK: Cập nhật tên phòng (room) trong home hiện tại
  /// - Parameters:
  ///   - homeId: ID của home chứa phòng cần đổi tên
  ///   - roomId: ID của phòng cần đổi tên
  ///   - newRoomName: Tên mới của phòng
  ///   - completion: Callback trả về kết quả thành công hoặc error
  func updateRoomName(
    homeId: String,
    roomId: Int64,
    roomName: String,
    completion: @escaping (Result<String, TuyaError>) -> Void
  ) {
    guard let homeIdInt64 = Int64(homeId) else {
      let error = TuyaError.invalidParameter("Invalid home ID format: \(homeId)")
      completion(.failure(error))
      return
    }
    // Khởi tạo đối tượng room từ roomId và homeId
    guard let room = ThingSmartRoom(roomId: roomId, homeId: homeIdInt64) else {
      completion(.failure(.homeNotFound("Không khởi tạo được room với ID \(roomId)")))
      return
    }
    //      if let uid = TuyaHomeService.shared.getCurrentUserUid() {
    //          print("✅ Current logged-in UID = \(uid)")
    //          // Gửi UID này cho Tuya support để họ check device log
    //      } else {
    //          print("❌ No user logged in")
    //      }
    print("🔄 [TuyaHomeService] Đang cập nhật tên phòng \(roomId) thành \(roomName)")

    room.updateName(
      roomName,
      success: {
        print("✅ [TuyaHomeService] Đã đổi tên phòng thành công: \(roomName)")
        completion(.success("Cập nhật tên phòng thành công"))
      },
      failure: { error in
        let message = error?.localizedDescription ?? "Lỗi đổi tên phòng"
        print("❌ [TuyaHomeService] Lỗi khi cập nhật tên phòng: \(message)")
        completion(.failure(.updateRoomNameFailed(message)))
      }
    )
  }
}
