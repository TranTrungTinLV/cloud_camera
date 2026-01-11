# Camera App

Ứng dụng camera di động được phát triển bằng Flutter, sử dụng Clean Architecture và BLoC pattern.

## 🚀 Tính năng

## 🏗 Kiến trúc

Project sử dụng Clean Architecture với các layer:

### Presentation Layer
- Screens
- Widgets
- BLoC (Business Logic Component)
  - Events
  - States
  - Bloc

### Domain Layer
- Entities
- Use Cases
- Repository Interfaces

### Data Layer
- Repositories Implementation
- Data Sources
  - Local
  - Remote (API)

## 🧪 Testing

### Unit Tests
- Test cases cho các use cases
- Test cases cho các repositories
- Test cases cho các blocs

### Widget Tests
- Test cases cho các widgets
- Test cases cho các screens

### Integration Tests
- Test cases cho luồng người dùng
- Test cases cho tương tác giữa các components

### sau khi viết test xong chạy "flutter pub run build_runner build"
### Cấu trúc thư mục test
```
test/
├── auth/                    # Test cases cho xác thực
│   ├── login_test.dart      # Test đăng nhập
│   └── register_test.dart   # Test đăng ký
├── camera/                  # Test cases cho camera
│   ├── capture_test.dart    # Test chụp ảnh
│   └── settings_test.dart   # Test cài đặt camera
├── gallery/                 # Test cases cho gallery
│   ├── list_test.dart       # Test danh sách ảnh
│   └── actions_test.dart    # Test các thao tác với ảnh
└── widget_test.dart         # Test widget mặc định
```

### Chạy test
```bash
# Chạy tất cả test
flutter test

# Chạy test theo file
flutter test test/auth/login_test.dart

# Chạy test theo tag
flutter test --tags=@auth
flutter test --tags=@camera
flutter test --tags=@gallery

# Chạy test theo tên
flutter test --plain-name "Test Đăng Nhập"
```

## 📦 Cài đặt

1. Clone repository:
```bash
git clone https://github.com/QuocHuy-hash/camera-app
```

2. Cài đặt dependencies:
```bash
flutter pub get
```

3. Chạy ứng dụng:
```bash
flutter run
```

## 🔧 Cấu hình

### Yêu cầu hệ thống
- Flutter SDK >= 3.0.0
- Dart SDK >= 2.17.0
- Android Studio / VS Code
- Android SDK >= 21
- iOS >= 11.0

### Biến môi trường
Tạo file `.env` trong thư mục gốc:
```
API_URL=your_api_url
API_KEY=your_api_key
```

## 📱 Screenshots



## 📄 License

Project này được cấp phép theo MIT License - xem file [LICENSE](LICENSE) để biết thêm chi tiết.

## 👥 Tác giả
- Họ tên - Quốc Huy(https://github.com/quochuy)
- Email - huyhq@magiwan.com

- Họ tên - Trần Tín
- Email - tintt@magiwan.vn
<!-- - Họ tên - [@your-username](https://github.com/quochuy)
- Email - your.email@example.com -->

## 🙏 Cảm ơn

- [Flutter](https://flutter.dev)
- [BLoC](https://bloclibrary.dev)
- [Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
