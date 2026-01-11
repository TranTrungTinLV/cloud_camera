# Tuya SDK iOS Integration - Cấu trúc mới

## Tổng quan

Thư mục này chứa integration code cho Tuya SDK trên iOS, được cấu trúc theo mô hình Clean Architecture để dễ dàng maintain và mở rộng.

## Cấu trúc thư mục

```
ios/Runner/Tuya/
├── Core/                           # Core components
│   ├── Errors/                     # Error definitions
│   │   └── TuyaError.swift        # Tập trung tất cả error types
│   └── Utils/                     # Utilities
│       └── TuyaErrorHandler.swift # Error handling utilities
├── Services/                      # Business logic layer
│   ├── Auth/                      # Authentication services
│   │   └── TuyaAuthService.swift  # Auth operations
│   ├── Device/                    # Device management services
│   │   └── TuyaDeviceService.swift # Device pairing operations
│   ├── Home/                      # Home management services
│   │   └── TuyaHomeService.swift  # Home operations
│   └── User/                      # User management services
│       └── TuyaUserService.swift  # User profile operations
├── Handlers/                      # Flutter channel handlers
│   ├── TuyaAuthHandler.swift      # Auth channel handler
│   ├── TuyaDevicePairingHandler.swift # Device pairing handler
│   ├── TuyaHomeHandler.swift      # Home management handler
│   └── TuyaUserProfileHandler.swift # User profile handler
├── Extensions/                    # Extensions & utilities
│   └── TuyaServiceExtensions.swift # Common extensions
└── README.md                      # Tài liệu này
```

## Kiến trúc

### 1. Services Layer (Business Logic)
- **TuyaAuthService**: Xử lý authentication (login, register, verify code)
- **TuyaUserService**: Quản lý user profile và session
- **TuyaDeviceService**: Xử lý device pairing và management
- **TuyaHomeService**: Quản lý home và weather information

### 2. Handlers Layer (Flutter Integration)
- **TuyaAuthHandler**: Xử lý Flutter method calls cho auth
- **TuyaUserProfileHandler**: Xử lý Flutter method calls cho user profile
- **TuyaDevicePairingHandler**: Xử lý Flutter method calls cho device pairing
- **TuyaHomeHandler**: Xử lý Flutter method calls cho home management

### 3. Core Layer (Shared Components)
- **TuyaError**: Enum định nghĩa tất cả error types
- **TuyaErrorHandler**: Utilities để convert errors cho Flutter

### 4. Extensions Layer (Utilities)
- **TuyaServiceExtensions**: Extensions và utilities chung

## Nguyên tắc thiết kế

### Separation of Concerns
- **Services**: Chỉ chứa business logic, không biết về Flutter
- **Handlers**: Chỉ xử lý Flutter communication, delegate business logic cho Services
- **Core**: Shared components được tái sử dụng

### Dependency Rule
```
Handlers → Services → Core
```
- Handlers depend on Services
- Services depend on Core
- Core không depend on ai

### Error Handling
- Tất cả errors được định nghĩa trong `TuyaError` enum
- Sử dụng `Result<Success, TuyaError>` pattern
- `TuyaErrorHandler` convert errors cho Flutter

## Cách sử dụng

### 1. Đăng ký handlers trong AppDelegate.swift:

```swift
import Flutter

@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    let controller : FlutterViewController = window?.rootViewController as! FlutterViewController

    // Đăng ký Tuya handlers
    TuyaAuthHandler.register(with: registrar(forPlugin: "TuyaAuth")!)
    TuyaUserProfileHandler.register(with: registrar(forPlugin: "TuyaUserProfile")!)
    TuyaDevicePairingHandler.register(with: registrar(forPlugin: "TuyaDevicePairing")!)
    TuyaHomeHandler.register(with: registrar(forPlugin: "TuyaHome")!)

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

### 2. Sử dụng Services trực tiếp:

```swift
// Authentication
TuyaAuthService.shared.loginEmail(
  email: "user@example.com",
  password: "password",
  countryCode: "84"
) { result in
  switch result {
  case .success:
    print("Login success")
  case .failure(let error):
    print("Login failed: \(error)")
  }
}

// User management
TuyaUserService.shared.updateNickname("New Name") { result in
  // Handle result
}

// Home management
TuyaHomeService.shared.createHome(
  homeName: "My Home",
  geoName: "Ho Chi Minh City",
  rooms: ["Living Room", "Bedroom"],
  latitude: 10.8231,
  longitude: 106.6297
) { result in
  switch result {
  case .success(let homeId):
    print("Home created with ID: \(homeId)")
    // Now you can use this homeId to get token for device pairing
  case .failure(let error):
    print("Failed to create home: \(error)")
  }
}

// Device pairing (requires homeId from home creation)
TuyaDeviceService.shared.getToken(homeId: homeId) { result in
  // Handle result
}
```

## Channel Names

- **Authentication**: `tuya_auth`
- **User Profile**: `tuya_user_profile`
- **Device Pairing**: `tuya_device_pairing`
- **Home Management**: `tuya_home`

## Error Codes

Tất cả error codes được định nghĩa trong `TuyaError.swift`:

- `SEND_CODE_FAILED`: Gửi mã xác nhận thất bại
- `LOGIN_FAILED`: Đăng nhập thất bại
- `REGISTER_FAILED`: Đăng ký thất bại
- `UPDATE_NICKNAME_FAILED`: Cập nhật nickname thất bại
- `GET_TOKEN_FAILED`: Lấy token thất bại
- `PAIRING_FAILED`: Ghép nối thiết bị thất bại
- `CREATE_HOME_FAILED`: Tạo home thất bại
- `GET_HOME_LIST_FAILED`: Lấy danh sách home thất bại
- `GET_HOME_DETAIL_FAILED`: Lấy chi tiết home thất bại
- `UPDATE_HOME_FAILED`: Cập nhật home thất bại
- `DELETE_HOME_FAILED`: Xóa home thất bại
- `GET_WEATHER_FAILED`: Lấy thông tin thời tiết thất bại
- ... (xem đầy đủ trong TuyaError.swift)

## Lưu ý

1. **Thread Safety**: Tất cả callback từ Tuya SDK được gọi trên main thread
2. **Memory Management**: Sử dụng weak references để tránh retain cycles
3. **Error Handling**: Luôn handle cả success và failure cases
4. **Logging**: Sử dụng `TuyaLogger` để log operations

## Migration từ cấu trúc cũ

### Thay đổi chính:
1. **TuyaChannelHandler** → **TuyaAuthHandler**
2. **TuyaAuthService** → **Services/Auth/TuyaAuthService**
3. Tách biệt error handling vào `TuyaError` và `TuyaErrorHandler`
4. Thêm validation và logging utilities

### Compatibility:
- Tất cả method names và parameters giữ nguyên
- Channel names không thay đổi
- Response format tương thích

## Troubleshooting

### Build errors:
1. Đảm bảo tất cả files được add vào Xcode project
2. Check import statements
3. Verify Tuya SDK dependencies

### Runtime errors:
1. Check console logs với prefix "Tuya SDK"
2. Verify channel names match giữa iOS và Flutter
3. Check parameter validation

## Changelog

### v2.0.0 (Current)
- Restructured codebase theo Clean Architecture
- Separated concerns giữa Services và Handlers
- Centralized error handling
- Added comprehensive logging
- Improved code documentation
- Added utilities và extensions
