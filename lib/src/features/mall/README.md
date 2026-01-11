# Mall Feature

Feature Mall tích hợp H5 Mall UI BizBundle của Tuya cho phép người dùng truy cập cửa hàng trong ứng dụng.

## 📁 Cấu trúc

```
lib/src/features/mall/
├── data/
│   ├── datasources/
│   │   └── mall_platform_data_source.dart    # Platform channel (MethodChannel)
│   ├── models/
│   │   └── mall_info_model.dart               # Data model
│   └── repositories/
│       └── mall_repository_impl.dart          # Repository implementation
├── domain/
│   ├── entities/
│   │   └── mall_info_entity.dart              # Domain entity
│   ├── repositories/
│   │   └── mall_repository.dart               # Repository interface
│   └── usecases/
│       ├── fetch_mall_info_usecase.dart       # Fetch mall info use case
│       └── open_mall_page_usecase.dart        # Open mall page use case
├── presentation/
│   ├── bloc/
│   │   ├── mall_bloc.dart                     # Bloc logic
│   │   ├── mall_event.dart                    # Events
│   │   └── mall_state.dart                    # States
│   └── views/
│       └── mall_screen.dart                   # UI screen
├── di/
│   └── mall_di.dart                           # Dependency injection
└── mall.dart                                  # Public exports

ios/Runner/Tuya/BizUI/
└── ThingMallManager.swift                      # iOS native handler
```

## 🚀 Sử dụng

### 1. Khởi tạo trong app

DI đã được tự động đăng ký trong `injection_container.dart`.

### 2. Sử dụng trong code

```dart
import 'package:camera_app/src/features/mall/mall.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Sử dụng trong route
BlocProvider(
  create: (context) => sl<MallBloc>()..add(FetchMallInfo()),
  child: const MallScreen(),
)
```

### 3. Mở Mall từ bất kỳ đâu

```dart
// Fetch thông tin mall
context.read<MallBloc>().add(FetchMallInfo());

// Mở trang chủ mall
context.read<MallBloc>().add(OpenMallHome());

// Mở trang đơn hàng
context.read<MallBloc>().add(OpenMallOrders());
```

## 🎯 Tính năng

- ✅ Kiểm tra mall có khả dụng cho user hiện tại
- ✅ Mở trang chủ Mall (native iOS view)
- ✅ Mở trang đơn hàng
- ✅ Cache thông tin mall
- ✅ Error handling đầy đủ
- ✅ Clean Architecture pattern
- ✅ Bloc state management

## 🔧 iOS Setup

Podfile đã có sẵn `ThingSmartMallBizBundle`. Chạy:

```bash
cd ios && pod install
```

## 📱 Platform Channel

Channel name: `com.magiwan.camera/mall`

### Methods:
- `fetchMallInfo()` - Lấy thông tin mall (enableMall, mallURL)
- `getCachedMallInfo()` - Lấy cache
- `presentMallPage(pageType)` - Mở mall page (home hoặc orders)
- `requestMallPageWithUrl(url)` - Mở với custom URL

### ⚠️ Lưu ý về API:
- ThingMallInfo chỉ có `enableMall()` và `mallURL()`
- KHÔNG có `ordersURL` riêng
- Để mở orders page: dùng `presentMallPage(MallPageType.orders)`

## ⚠️ Lưu ý

1. User phải đăng nhập trước khi sử dụng
2. Mall availability tùy thuộc vào region của user
3. Sau khi user thay đổi, cần check lại availability
4. Mall pages yêu cầu navigation controller

## 🔍 Troubleshooting

**Mall không hiển thị?**
- Kiểm tra user đã login chưa
- Kiểm tra region có support mall không
- Check logs từ native iOS

**Error khi mở mall?**
- Đảm bảo Tuya SDK đã init
- Kiểm tra pod install đã chạy
- Verify ThingSmartMallBizBundle version

## 📚 Tài liệu tham khảo

[Tuya H5 Mall UI BizBundle Documentation](https://developer.tuya.com/en/docs/app-development/ios-mall-ui-bizbundle)
