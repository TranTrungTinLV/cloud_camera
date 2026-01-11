//
//  DeviceSharingExample.swift
//  Runner
//
//  Created by Hoang Quoc Huy on 6/8/25.
//

import Foundation
import ThingSmartDeviceKit

/// Ví dụ sử dụng các chức năng chia sẻ thiết bị
class DeviceSharingExample {

  private let sharingHandler = DeviceSharingHandler.shared

  // MARK: - Device Sharing Examples

  /// Ví dụ chia sẻ thiết bị với người dùng khác
  func exampleShareDevices() {
    let homeId: Int64 = 123_456_789
    let countryCode = "VN"
    let userAccount = "user@example.com"
    let deviceIds = ["device1", "device2", "device3"]

    sharingHandler.shareDevices(
      homeId: homeId,
      countryCode: countryCode,
      userAccount: userAccount,
      deviceIds: deviceIds
    ) { result in
      switch result {
      case .success(let memberModel):
        print("✅ Chia sẻ thiết bị thành công!")
        print("Member ID: \(memberModel.memberId)")
        print("Member Name: \(memberModel.nickName ?? "N/A")")
      case .failure(let error):
        print("❌ Chia sẻ thiết bị thất bại: \(error.localizedDescription)")
      }
    }
  }

  /// Ví dụ thêm thiết bị vào chia sẻ hiện có
  func exampleAddDevicesToExistingShare() {
    let memberId = 123
    let deviceIds = ["device4", "device5"]

    sharingHandler.addDevicesToExistingShare(
      memberId: memberId,
      deviceIds: deviceIds
    ) { result in
      switch result {
      case .success:
        print("✅ Thêm thiết bị vào chia sẻ thành công!")
      case .failure(let error):
        print("❌ Thêm thiết bị thất bại: \(error.localizedDescription)")
      }
    }
  }

  // MARK: - Query Examples

  /// Ví dụ lấy danh sách người dùng đã nhận lời mời chia sẻ
  func exampleGetReceiveMemberList() {
    sharingHandler.getReceiveMemberList { result in
      switch result {
      case .success(let memberList):
        print("✅ Lấy danh sách người nhận thành công!")
        print("Số lượng thành viên: \(memberList.count)")

        for member in memberList {
          print("- Member ID: \(member.memberId)")
          print("  Name: \(member.nickName ?? "N/A")")
          print("  Avatar: \(member.avatarUrl ?? "N/A")")
        }
      case .failure(let error):
        print("❌ Lấy danh sách thất bại: \(error.localizedDescription)")
      }
    }
  }

  /// Ví dụ lấy danh sách thành viên chia sẻ thiết bị
  func exampleGetShareMemberList() {
    let spaceId: Int64 = 123_456_789

    sharingHandler.getShareMemberList(spaceId: spaceId) { result in
      switch result {
      case .success(let memberList):
        print("✅ Lấy danh sách thành viên chia sẻ thành công!")
        print("Số lượng thành viên: \(memberList.count)")

        for member in memberList {
          print("- Member ID: \(member.memberId)")
          print("  Name: \(member.nickName ?? "N/A")")
          print("  Avatar: \(member.avatarUrl ?? "N/A")")
        }
      case .failure(let error):
        print("❌ Lấy danh sách thất bại: \(error.localizedDescription)")
      }
    }
  }

  /// Ví dụ lấy chi tiết thành viên chia sẻ thiết bị
  func exampleGetShareMemberDetail() {
    let memberId = 123

    sharingHandler.getShareMemberDetail(memberId: memberId) { result in
      switch result {
      case .success(let detailModel):
        print("✅ Lấy chi tiết thành viên chia sẻ thành công!")
        print("Member ID: \(detailModel.memberId)")
        print("Nickname: \(detailModel.nickName ?? "N/A")")
        print("Avatar: \(detailModel.avatarUrl ?? "N/A")")
        print("Device Count: \(detailModel.deviceList?.count ?? 0)")
      case .failure(let error):
        print("❌ Lấy chi tiết thất bại: \(error.localizedDescription)")
      }
    }
  }

  /// Ví dụ lấy chi tiết thành viên nhận chia sẻ thiết bị
  func exampleGetReceiveMemberDetail() {
    let memberId = 456

    sharingHandler.getReceiveMemberDetail(memberId: memberId) { result in
      switch result {
      case .success(let detailModel):
        print("✅ Lấy chi tiết thành viên nhận chia sẻ thành công!")
        print("Member ID: \(detailModel.memberId)")
        print("Nickname: \(detailModel.nickName ?? "N/A")")
        print("Avatar: \(detailModel.avatarUrl ?? "N/A")")
        print("Device Count: \(detailModel.deviceList?.count ?? 0)")
      case .failure(let error):
        print("❌ Lấy chi tiết thất bại: \(error.localizedDescription)")
      }
    }
  }

  /// Ví dụ lấy danh sách người dùng chia sẻ một thiết bị cụ thể
  func exampleGetDeviceShareMemberList() {
    let deviceId = "camera_device_001"

    sharingHandler.getDeviceShareMemberList(deviceId: deviceId) { result in
      switch result {
      case .success(let memberList):
        print("✅ Lấy danh sách người dùng chia sẻ thiết bị thành công!")
        print("Số lượng thành viên: \(memberList.count)")

        for member in memberList {
          print("- Member ID: \(member.memberId)")
          print("  Name: \(member.nickName ?? "N/A")")
          print("  Avatar: \(member.avatarUrl ?? "N/A")")
        }
      case .failure(let error):
        print("❌ Lấy danh sách thất bại: \(error.localizedDescription)")
      }
    }
  }

  // MARK: - Invitation Examples

  /// Ví dụ gửi lời mời chia sẻ thiết bị
  func exampleInviteShare() {
    let countryCode = "VN"
    let userAccount = "friend@example.com"
    let deviceId = "camera_device_001"

    sharingHandler.inviteShare(
      countryCode: countryCode,
      userAccount: userAccount,
      deviceId: deviceId
    ) { result in
      switch result {
      case .success(let shareId):
        print("✅ Gửi lời mời chia sẻ thành công!")
        print("Share ID: \(shareId)")
      case .failure(let error):
        print("❌ Gửi lời mời thất bại: \(error.localizedDescription)")
      }
    }
  }

  /// Ví dụ xác nhận lời mời chia sẻ
  func exampleConfirmInviteShare() {
    let shareId = 456

    sharingHandler.confirmInviteShare(shareId: shareId) { result in
      switch result {
      case .success:
        print("✅ Xác nhận lời mời chia sẻ thành công!")
      case .failure(let error):
        print("❌ Xác nhận lời mời thất bại: \(error.localizedDescription)")
      }
    }
  }

  // MARK: - Remove Examples

  /// Ví dụ xóa người dùng đã gửi lời mời chia sẻ
  func exampleRemoveShareMember() {
    let memberId = 123

    sharingHandler.removeShareMember(memberId: memberId) { result in
      switch result {
      case .success:
        print("✅ Xóa người dùng chia sẻ thành công!")
      case .failure(let error):
        print("❌ Xóa người dùng thất bại: \(error.localizedDescription)")
      }
    }
  }

  /// Ví dụ xóa người dùng đã nhận lời mời chia sẻ
  func exampleRemoveReceiveShareMember() {
    let memberId = 456

    sharingHandler.removeReceiveShareMember(memberId: memberId) { result in
      switch result {
      case .success:
        print("✅ Xóa người dùng nhận chia sẻ thành công!")
      case .failure(let error):
        print("❌ Xóa người dùng thất bại: \(error.localizedDescription)")
      }
    }
  }

  /// Ví dụ xóa thiết bị cụ thể khỏi chia sẻ
  func exampleRemoveDeviceShare() {
    let memberId = 123
    let deviceId = "camera_device_001"

    sharingHandler.removeDeviceShare(
      memberId: memberId,
      deviceId: deviceId
    ) { result in
      switch result {
      case .success:
        print("✅ Xóa thiết bị khỏi chia sẻ thành công!")
      case .failure(let error):
        print("❌ Xóa thiết bị thất bại: \(error.localizedDescription)")
      }
    }
  }

  // MARK: - Update Examples

  /// Ví dụ cập nhật tên người dùng đã gửi lời mời chia sẻ
  func exampleUpdateShareMemberName() {
    let memberId = 123
    let newName = "Nguyễn Văn A"

    sharingHandler.updateShareMemberName(
      memberId: memberId,
      name: newName
    ) { result in
      switch result {
      case .success:
        print("✅ Cập nhật tên người dùng chia sẻ thành công!")
      case .failure(let error):
        print("❌ Cập nhật tên thất bại: \(error.localizedDescription)")
      }
    }
  }

  /// Ví dụ cập nhật tên người dùng đã nhận lời mời chia sẻ
  func exampleUpdateReceiveShareMemberName() {
    let memberId = 456
    let newName = "Trần Thị B"

    sharingHandler.updateReceiveShareMemberName(
      memberId: memberId,
      name: newName
    ) { result in
      switch result {
      case .success:
        print("✅ Cập nhật tên người dùng nhận chia sẻ thành công!")
      case .failure(let error):
        print("❌ Cập nhật tên thất bại: \(error.localizedDescription)")
      }
    }
  }

  // MARK: - Group Share Examples

  /// Ví dụ lấy danh sách người dùng chia sẻ thiết bị theo group ID
  func exampleGetGroupShareMemberList() {
    let groupId = "group_001"

    sharingHandler.getGroupShareMemberList(groupId: groupId) { result in
      switch result {
      case .success(let memberList):
        print("✅ Lấy danh sách người dùng chia sẻ group thành công!")
        print("Số lượng thành viên: \(memberList.count)")

        for member in memberList {
          print("- Member ID: \(member.memberId)")
          print("  Name: \(member.nickName ?? "N/A")")
          print("  Avatar: \(member.avatarUrl ?? "N/A")")
        }
      case .failure(let error):
        print("❌ Lấy danh sách thất bại: \(error.localizedDescription)")
      }
    }
  }

  /// Ví dụ chia sẻ group với người dùng khác
  func exampleAddGroupShareToMember() {
    let spaceId: Int64 = 123_456_789
    let countryCode = "VN"
    let userAccount = "friend@example.com"
    let groupId = "group_001"

    sharingHandler.addGroupShareToMember(
      spaceId: spaceId,
      countryCode: countryCode,
      userAccount: userAccount,
      groupId: groupId
    ) { result in
      switch result {
      case .success(let result):
        print("✅ Chia sẻ group thành công!")
        print("Result: \(result)")
      case .failure(let error):
        print("❌ Chia sẻ group thất bại: \(error.localizedDescription)")
      }
    }
  }

  /// Ví dụ xóa group chia sẻ khỏi thành viên
  func exampleRemoveGroupShare() {
    let relationId = 123
    let groupId = "group_001"

    sharingHandler.removeGroupShare(
      relationId: relationId,
      groupId: groupId
    ) { result in
      switch result {
      case .success:
        print("✅ Xóa group chia sẻ thành công!")
      case .failure(let error):
        print("❌ Xóa group chia sẻ thất bại: \(error.localizedDescription)")
      }
    }
  }

  // MARK: - Complete Workflow Example

  /// Ví dụ workflow hoàn chỉnh: Chia sẻ thiết bị và quản lý
  func exampleCompleteWorkflow() {
    print("🚀 Bắt đầu workflow chia sẻ thiết bị...")

    // Bước 1: Chia sẻ thiết bị
    exampleShareDevices()

    // Bước 2: Gửi lời mời chia sẻ
    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
      self.exampleInviteShare()
    }

    // Bước 3: Xác nhận lời mời
    DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
      self.exampleConfirmInviteShare()
    }

    // Bước 4: Lấy danh sách thành viên
    DispatchQueue.main.asyncAfter(deadline: .now() + 6) {
      self.exampleGetShareMemberList()
    }

    // Bước 5: Lấy chi tiết thành viên
    DispatchQueue.main.asyncAfter(deadline: .now() + 8) {
      self.exampleGetShareMemberDetail()
    }

    // Bước 6: Cập nhật tên thành viên
    DispatchQueue.main.asyncAfter(deadline: .now() + 10) {
      self.exampleUpdateShareMemberName()
    }

    // Bước 7: Chia sẻ group
    DispatchQueue.main.asyncAfter(deadline: .now() + 12) {
      self.exampleAddGroupShareToMember()
    }

    // Bước 8: Xóa thiết bị khỏi chia sẻ
    DispatchQueue.main.asyncAfter(deadline: .now() + 14) {
      self.exampleRemoveDeviceShare()
    }
  }
}
