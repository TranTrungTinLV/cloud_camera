# Cloud Storage Feature

Feature này cung cấp một cách clean và maintainable để giao tiếp với Native Platform (iOS/Android) thông qua Platform Channels cho chức năng Cloud Storage.

## 📁 Cấu trúc thư mục

```
cloud_storage/
├── data/
│   ├── datasources/
│   │   └── cloud_storage_datasource.dart       # Platform Channel calls
│   ├── models/
│   │   └── cloud_storage_model.dart            # Data models
│   └── repositories/
│       └── cloud_storage_repository_impl.dart  # Repository implementation
├── di/
│   └── cloud_storage_injection.dart            # Dependency injection
├── domain/
│   ├── entities/
│   │   └── cloud_storage_entity.dart           # Domain entities
│   ├── repositories/
│   │   └── cloud_storage_repository.dart       # Repository interface
│   └── usecases/
│       ├── open_purchase_page_usecase.dart     # Use case: mở purchase page
│       └── listen_cloud_storage_events_usecase.dart # Use case: lắng nghe events
├── presentation/
│   └── bloc/
│       ├── cloud_storage_bloc.dart             # Bloc logic
│       ├── cloud_storage_event.dart            # Events
│       └── cloud_storage_state.dart            # States
├── cloud_storage.dart                          # Export file
└── README.md
```

## 🚀 Cách sử dụng

### 1. Import feature

```dart
import 'package:camera_app/src/features/cloud_storage/cloud_storage.dart';
import 'package:camera_app/src/features/cloud_storage/di/cloud_storage_injection.dart';
```

### 2. Khởi tạo Bloc

```dart
class _YourWidgetState extends State<YourWidget> {
  late CloudStorageBloc _cloudStorageBloc;

  @override
  void initState() {
    super.initState();
    // Tạo bloc mới
    _cloudStorageBloc = CloudStorageInjection.createBloc();

    // Bắt đầu lắng nghe events
    _cloudStorageBloc.add(const StartListeningCloudStorageEventsEvent());
  }

  @override
  void dispose() {
    _cloudStorageBloc.close();
    super.dispose();
  }
}
```

### 3. Mở trang mua Cloud Storage

```dart
void _openPurchasePage() {
  _cloudStorageBloc.add(OpenPurchasePageEvent(
    deviceId: 'your_device_id',
    homeId: 123456789,
    language: 'zh', // hoặc 'en'
  ));
}
```

### 4. Lắng nghe States

```dart
BlocListener<CloudStorageBloc, CloudStorageState>(
  bloc: _cloudStorageBloc,
  listener: (context, state) {
    if (state is OpeningPurchasePage) {
      // Đang mở purchase page
      print("Opening purchase page...");
    } else if (state is PurchasePageOpened) {
      // Mở thành công
      print("Purchase page opened: ${state.message}");
    } else if (state is PurchasePageError) {
      // Lỗi
      print("Error: ${state.errorMessage}");
    } else if (state is CloudStorageEventReceived) {
      // Nhận được event từ native
      final event = state.event;
      if (event.isPurchasePageOpened) {
        print("Native sent: purchase page opened");
      } else if (event.isError) {
        print("Native sent error: ${event.message}");
      }
    }
  },
  child: YourWidget(),
)
```

## 📦 Các thành phần chính

### Entities & Models

**CloudStorageEntity**: Entity đại diện cho request mở Cloud Storage
- `deviceId`: ID của thiết bị
- `homeId`: ID của home
- `language`: Ngôn ngữ (zh/en)

**CloudStorageResultEntity**: Entity đại diện cho kết quả
- `success`: Thành công hay không
- `message`: Thông báo
- `error`: Lỗi nếu có

**CloudStorageEventEntity**: Entity đại diện cho event từ Native
- `eventType`: Loại event
- `deviceId`: ID thiết bị
- `message`: Thông báo

### Use Cases

**OpenPurchasePageUseCase**: Mở trang mua Cloud Storage
- Input: deviceId, homeId, language
- Output: CloudStorageResultEntity

**ListenCloudStorageEventsUseCase**: Lắng nghe các event từ Native
- Output: Stream<CloudStorageEventEntity>

### Bloc Events

- `OpenPurchasePageEvent`: Mở trang mua Cloud Storage
- `StartListeningCloudStorageEventsEvent`: Bắt đầu lắng nghe events
- `StopListeningCloudStorageEventsEvent`: Dừng lắng nghe events

### Bloc States

- `CloudStorageInitial`: Khởi tạo
- `OpeningPurchasePage`: Đang mở purchase page
- `PurchasePageOpened`: Đã mở thành công
- `PurchasePageError`: Lỗi khi mở
- `ListeningCloudStorageEvents`: Đang lắng nghe events
- `CloudStorageEventReceived`: Nhận được event từ Native
- `CloudStorageEventError`: Lỗi khi lắng nghe events

## 🔧 Native Platform Integration

### Method Channel: `tuya_cloud_storage`

**Method**: `openPurchasePage`
- Parameters:
  ```json
  {
    "deviceId": "string",
    "homeId": 123456789,
    "language": "zh"
  }
  ```

### Event Channel: `tuya_cloud_storage_event`

**Events từ Native**:
```json
{
  "event": "purchase_page_opened",
  "deviceId": "string"
}
```
hoặc
```json
{
  "event": "error",
  "message": "error message"
}
```

## ✨ Ưu điểm

1. **Clean Architecture**: Tách biệt rõ ràng giữa domain, data và presentation layers
2. **Testable**: Dễ dàng test với mock repositories và use cases
3. **Reusable**: Có thể sử dụng ở nhiều nơi trong app
4. **Maintainable**: Code được tổ chức tốt, dễ bảo trì
5. **Type-safe**: Sử dụng entities và models với type checking
6. **Error handling**: Xử lý lỗi tốt với states rõ ràng

## 📝 Ví dụ hoàn chỉnh

Xem file `lib/src/features/playback/presentation/widgets/playback_empty_screen.dart` để xem ví dụ sử dụng đầy đủ trong StorageScreen.

## 🧪 Testing

Để test feature này:

```dart
// Reset singletons trước mỗi test
CloudStorageInjection.reset();

// Mock repository
final mockRepository = MockCloudStorageRepository();

// Tạo use cases với mock
final openPurchasePageUseCase = OpenPurchasePageUseCase(mockRepository);
final listenEventsUseCase = ListenCloudStorageEventsUseCase(mockRepository);

// Tạo bloc với mock use cases
final bloc = CloudStorageBloc(
  openPurchasePageUseCase: openPurchasePageUseCase,
  listenCloudStorageEventsUseCase: listenEventsUseCase,
);
```

