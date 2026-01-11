# Device Sharing Documentation

## Tổng quan

Module chia sẻ thiết bị cung cấp các chức năng để chia sẻ và quản lý thiết bị Tuya với người dùng khác. Module này được thiết kế theo Clean Architecture với các layer rõ ràng.

## Cấu trúc Architecture

```
DeviceSharingHandler (Business Logic Layer)
    ↓
DeviceSharingService (Data Layer)
    ↓
ThingSmartHomeDeviceShare (Tuya SDK)
```

## Các chức năng chính

### 1. Chia sẻ thiết bị

#### Chia sẻ một hoặc nhiều thiết bị với người dùng cụ thể

```swift
let handler = DeviceSharingHandler.shared

handler.shareDevices(
    homeId: 123456789,
    countryCode: "VN",
    userAccount: "user@example.com",
    deviceIds: ["device1", "device2", "device3"]
) { result in
    switch result {
    case .success(let memberModel):
        print("Chia sẻ thành công: \(memberModel.memberId)")
    case .failure(let error):
        print("Lỗi: \(error.localizedDescription)")
    }
}
```

#### Thêm thiết bị vào chia sẻ hiện có

```swift
handler.addDevicesToExistingShare(
    memberId: 123,
    deviceIds: ["device4", "device5"]
) { result in
    switch result {
    case .success:
        print("Thêm thiết bị thành công")
    case .failure(let error):
        print("Lỗi: \(error.localizedDescription)")
    }
}
```

### 2. Quản lý lời mời chia sẻ

#### Gửi lời mời chia sẻ thiết bị

```swift
handler.inviteShare(
    countryCode: "VN",
    userAccount: "friend@example.com",
    deviceId: "camera_device_001"
) { result in
    switch result {
    case .success(let shareId):
        print("Gửi lời mời thành công, Share ID: \(shareId)")
    case .failure(let error):
        print("Lỗi: \(error.localizedDescription)")
    }
}
```

#### Xác nhận lời mời chia sẻ

```swift
handler.confirmInviteShare(shareId: 456) { result in
    switch result {
    case .success:
        print("Xác nhận lời mời thành công")
    case .failure(let error):
        print("Lỗi: \(error.localizedDescription)")
    }
}
```

### 3. Truy vấn danh sách

#### Lấy danh sách người dùng đã nhận lời mời chia sẻ

```swift
handler.getReceiveMemberList { result in
    switch result {
    case .success(let memberList):
        print("Số lượng thành viên: \(memberList.count)")
        for member in memberList {
            print("Member ID: \(member.memberId)")
            print("Name: \(member.nickName ?? "N/A")")
        }
    case .failure(let error):
        print("Lỗi: \(error.localizedDescription)")
    }
}
```

#### Lấy danh sách thành viên chia sẻ thiết bị

```swift
let spaceId: Int64 = 123456789

handler.getShareMemberList(spaceId: spaceId) { result in
    switch result {
    case .success(let memberList):
        print("Số lượng thành viên: \(memberList.count)")
        for member in memberList {
            print("Member ID: \(member.memberId)")
            print("Name: \(member.nickName ?? "N/A")")
        }
    case .failure(let error):
        print("Lỗi: \(error.localizedDescription)")
    }
}
```

#### Lấy chi tiết thành viên chia sẻ thiết bị

```swift
let memberId = 123

handler.getShareMemberDetail(memberId: memberId) { result in
    switch result {
    case .success(let detailModel):
        print("Member ID: \(detailModel.memberId)")
        print("Nickname: \(detailModel.nickName ?? "N/A")")
        print("Device Count: \(detailModel.deviceList?.count ?? 0)")
    case .failure(let error):
        print("Lỗi: \(error.localizedDescription)")
    }
}
```

#### Lấy chi tiết thành viên nhận chia sẻ thiết bị

```swift
let memberId = 456

handler.getReceiveMemberDetail(memberId: memberId) { result in
    switch result {
    case .success(let detailModel):
        print("Member ID: \(detailModel.memberId)")
        print("Nickname: \(detailModel.nickName ?? "N/A")")
        print("Device Count: \(detailModel.deviceList?.count ?? 0)")
    case .failure(let error):
        print("Lỗi: \(error.localizedDescription)")
    }
}
```

#### Lấy danh sách người dùng chia sẻ một thiết bị cụ thể

```swift
let deviceId = "camera_device_001"

handler.getDeviceShareMemberList(deviceId: deviceId) { result in
    switch result {
    case .success(let memberList):
        print("Số lượng thành viên: \(memberList.count)")
        for member in memberList {
            print("Member ID: \(member.memberId)")
            print("Name: \(member.nickName ?? "N/A")")
        }
    case .failure(let error):
        print("Lỗi: \(error.localizedDescription)")
    }
}
```

### 4. Xóa chia sẻ

#### Xóa người dùng đã gửi lời mời chia sẻ

```swift
handler.removeShareMember(memberId: 123) { result in
    switch result {
    case .success:
        print("Xóa người dùng chia sẻ thành công")
    case .failure(let error):
        print("Lỗi: \(error.localizedDescription)")
    }
}
```

#### Xóa người dùng đã nhận lời mời chia sẻ

```swift
handler.removeReceiveShareMember(memberId: 456) { result in
    switch result {
    case .success:
        print("Xóa người dùng nhận chia sẻ thành công")
    case .failure(let error):
        print("Lỗi: \(error.localizedDescription)")
    }
}
```

#### Xóa thiết bị cụ thể khỏi chia sẻ

```swift
handler.removeDeviceShare(
    memberId: 123,
    deviceId: "camera_device_001"
) { result in
    switch result {
    case .success:
        print("Xóa thiết bị khỏi chia sẻ thành công")
    case .failure(let error):
        print("Lỗi: \(error.localizedDescription)")
    }
}
```

### 5. Cập nhật thông tin

#### Cập nhật tên người dùng đã gửi lời mời chia sẻ

```swift
handler.updateShareMemberName(
    memberId: 123,
    name: "Nguyễn Văn A"
) { result in
    switch result {
    case .success:
        print("Cập nhật tên thành công")
    case .failure(let error):
        print("Lỗi: \(error.localizedDescription)")
    }
}
```

#### Cập nhật tên người dùng đã nhận lời mời chia sẻ

```swift
handler.updateReceiveShareMemberName(
    memberId: 456,
    name: "Trần Thị B"
) { result in
    switch result {
    case .success:
        print("Cập nhật tên thành công")
    case .failure(let error):
        print("Lỗi: \(error.localizedDescription)")
    }
}
```

### 6. Group Share

#### Lấy danh sách người dùng chia sẻ thiết bị theo group ID

```swift
let groupId = "group_001"

handler.getGroupShareMemberList(groupId: groupId) { result in
    switch result {
    case .success(let memberList):
        print("Số lượng thành viên: \(memberList.count)")
        for member in memberList {
            print("Member ID: \(member.memberId)")
            print("Name: \(member.nickName ?? "N/A")")
        }
    case .failure(let error):
        print("Lỗi: \(error.localizedDescription)")
    }
}
```

#### Chia sẻ group với người dùng khác

```swift
let spaceId: Int64 = 123456789
let countryCode = "VN"
let userAccount = "friend@example.com"
let groupId = "group_001"

handler.addGroupShareToMember(
    spaceId: spaceId,
    countryCode: countryCode,
    userAccount: userAccount,
    groupId: groupId
) { result in
    switch result {
    case .success(let result):
        print("Chia sẻ group thành công!")
        print("Result: \(result)")
    case .failure(let error):
        print("Lỗi: \(error.localizedDescription)")
    }
}
```

#### Xóa group chia sẻ khỏi thành viên

```swift
let relationId = 123
let groupId = "group_001"

handler.removeGroupShare(
    relationId: relationId,
    groupId: groupId
) { result in
    switch result {
    case .success:
        print("Xóa group chia sẻ thành công!")
    case .failure(let error):
        print("Lỗi: \(error.localizedDescription)")
    }
}
```

## Error Handling

Module sử dụng enum `DeviceSharingError` để xử lý các lỗi:

```swift
enum DeviceSharingError: Error, LocalizedError {
    case invalidCountryCode
    case invalidUserAccount
    case invalidDeviceId
    case invalidName
    case emptyDeviceList
    case sharingFailed(Error)
    case invitationFailed(Error)
    case confirmationFailed(Error)
    case queryFailed(Error)
    case removalFailed(Error)
    case updateFailed(Error)
}
```

## Validation Rules

### Input Validation

1. **Country Code**: Không được để trống
2. **User Account**: Không được để trống
3. **Device ID**: Không được để trống
4. **Device List**: Không được để trống
5. **Name**: Không được để trống

### Business Rules

1. Mỗi thiết bị có thể được chia sẻ với tối đa 20 người dùng
2. Người dùng nhận chia sẻ có thể điều khiển thiết bị bằng tài khoản ứng dụng của mình
3. Chỉ chủ sở hữu thiết bị mới có thể chia sẻ thiết bị

## Workflow hoàn chỉnh

### Workflow chia sẻ thiết bị:

1. **Chia sẻ thiết bị**: Sử dụng `shareDevices()` để chia sẻ thiết bị với người dùng
2. **Gửi lời mời**: Sử dụng `inviteShare()` để gửi lời mời chia sẻ
3. **Xác nhận lời mời**: Người nhận sử dụng `confirmInviteShare()` để xác nhận
4. **Quản lý chia sẻ**: Sử dụng các API query để xem danh sách
5. **Cập nhật thông tin**: Sử dụng các API update để cập nhật thông tin
6. **Xóa chia sẻ**: Sử dụng các API remove để xóa chia sẻ khi cần

## Best Practices

1. **Error Handling**: Luôn xử lý lỗi trong completion handler
2. **Validation**: Validate input trước khi gọi API
3. **UI Feedback**: Hiển thị loading state và error message cho user
4. **Retry Logic**: Implement retry logic cho các operation quan trọng
5. **Logging**: Log các operation để debug

## Testing

### Unit Tests

```swift
// Test chia sẻ thiết bị
func testShareDevices() {
    let expectation = XCTestExpectation(description: "Share devices")

    handler.shareDevices(
        homeId: 123456789,
        countryCode: "VN",
        userAccount: "test@example.com",
        deviceIds: ["device1"]
    ) { result in
        switch result {
        case .success(let memberModel):
            XCTAssertNotNil(memberModel)
        case .failure(let error):
            XCTFail("Should not fail: \(error)")
        }
        expectation.fulfill()
    }

    wait(for: [expectation], timeout: 10.0)
}
```

### Integration Tests

```swift
// Test workflow hoàn chỉnh
func testCompleteWorkflow() {
    let expectation = XCTestExpectation(description: "Complete workflow")

    // 1. Share devices
    handler.shareDevices(...) { result in
        // 2. Invite share
        handler.inviteShare(...) { result in
            // 3. Confirm invite
            handler.confirmInviteShare(...) { result in
                expectation.fulfill()
            }
        }
    }

    wait(for: [expectation], timeout: 30.0)
}
```

## Dependencies

- `ThingSmartDeviceKit`: Tuya SDK cho iOS
- `Foundation`: Framework cơ bản của iOS

## Requirements

- iOS 11.0+
- Xcode 12.0+
- Tuya SDK 3.0+
