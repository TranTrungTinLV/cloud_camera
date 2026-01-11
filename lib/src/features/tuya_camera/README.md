# Tuya Camera Feature

Feature quản lý thiết bị camera Tuya với Clean Architecture.

## Cấu trúc

```
tuya_camera/
├── domain/
│   ├── entities/
│   │   └── tuya_camera_entity.dart
│   ├── repositories/
│   │   └── tuya_camera_repository.dart
│   ├── usecases/
│   │   ├── get_device_by_id_usecase.dart
│   │   └── get_all_devices_usecase.dart
│   └── services/
│       └── tuya_camera_service.dart
├── data/
│   ├── models/
│   │   └── tuya_camera_model.dart
│   ├── repositories/
│   │   └── tuya_camera_repository_impl.dart
│   └── datasources/
│       └── tuya_camera_remote_datasource.dart
├── presentation/
│   └── bloc/
│       ├── tuya_camera_bloc.dart
│       ├── tuya_camera_event.dart
│       └── tuya_camera_state.dart
├── di/
│   └── tuya_camera_di.dart
└── README.md
```

## Cách sử dụng

### 1. Khởi tạo Dependency Injection

```dart
// Trong main.dart hoặc app initialization
TuyaCameraDI.init();
```

### 2. Sử dụng trong các feature khác

```dart
import 'package:your_app/src/features/tuya_camera/di/tuya_camera_di.dart';

class SomeOtherFeature {
  final TuyaCameraService _tuyaCameraService = TuyaCameraDI.service;

  Future<void> getDeviceInfo(String devId) async {
    // Lấy thông tin chi tiết thiết bị
    final device = await _tuyaCameraService.getDeviceById(devId);

    if (device != null) {
      print('Device name: ${device.name}');
      print('Device online: ${device.isOnline}');
      print('Device DPS: ${device.dps}');
    }
  }

  Future<void> checkDeviceStatus(String devId) async {
    // Kiểm tra thiết bị có online không
    final isOnline = await _tuyaCameraService.isDeviceOnline(devId);
    print('Device online: $isOnline');
  }

  Future<void> getDeviceDps(String devId) async {
    // Lấy thông tin DPS của thiết bị
    final dps = await _tuyaCameraService.getDeviceDps(devId);
    print('Device DPS: $dps');
  }
}
```

### 3. Sử dụng Bloc trong UI

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:your_app/src/features/tuya_camera/di/tuya_camera_di.dart';
import 'package:your_app/src/features/tuya_camera/presentation/bloc/tuya_camera_bloc.dart';

class CameraListScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TuyaCameraDI.bloc..add(GetAllDevicesEvent()),
      child: BlocBuilder<TuyaCameraBloc, TuyaCameraState>(
        builder: (context, state) {
          if (state is TuyaCameraLoading) {
            return CircularProgressIndicator();
          } else if (state is TuyaCameraLoaded) {
            return ListView.builder(
              itemCount: state.devices.length,
              itemBuilder: (context, index) {
                final device = state.devices[index];
                return ListTile(
                  title: Text(device.name),
                  subtitle: Text(device.isOnline ? 'Online' : 'Offline'),
                  onTap: () {
                    context.read<TuyaCameraBloc>().add(
                      GetDeviceByIdEvent(device.devId),
                    );
                  },
                );
              },
            );
          } else if (state is TuyaCameraError) {
            return Text('Error: ${state.message}');
          }
          return Container();
        },
      ),
    );
  }
}
```

### 4. Lấy thông tin chi tiết thiết bị

```dart
// Sử dụng UseCase trực tiếp
final getDeviceByIdUseCase = TuyaCameraDI.getDeviceByIdUseCase;
final device = await getDeviceByIdUseCase('device_id_123');

// Hoặc sử dụng Service
final tuyaCameraService = TuyaCameraDI.service;
final device = await tuyaCameraService.getDeviceById('device_id_123');
```

## API Reference

### TuyaCameraService

#### `getDeviceById(String devId)`
Lấy thông tin chi tiết thiết bị camera theo devId.

**Parameters:**
- `devId` (String): ID của thiết bị cần lấy thông tin

**Returns:**
- `Future<TuyaCameraEntity?>`: Thông tin thiết bị hoặc null nếu không tìm thấy

#### `getAllDevices()`
Lấy danh sách tất cả thiết bị camera.

**Returns:**
- `Future<List<TuyaCameraEntity>>`: Danh sách thiết bị

#### `isDeviceOnline(String devId)`
Kiểm tra thiết bị có online không.

**Parameters:**
- `devId` (String): ID của thiết bị cần kiểm tra

**Returns:**
- `Future<bool>`: true nếu thiết bị online, false nếu offline hoặc không tìm thấy

#### `getDeviceDps(String devId)`
Lấy thông tin DPS của thiết bị.

**Parameters:**
- `devId` (String): ID của thiết bị

**Returns:**
- `Future<Map<String, dynamic>>`: Thông tin DPS hoặc empty map nếu không tìm thấy

#### `getDeviceDpCodes(String devId)`
Lấy thông tin DP Codes của thiết bị.

**Parameters:**
- `devId` (String): ID của thiết bị

**Returns:**
- `Future<Map<String, dynamic>?>`: Thông tin DP Codes hoặc null nếu không tìm thấy

### TuyaCameraEntity

Entity chứa thông tin chi tiết của thiết bị camera Tuya.

**Properties:**
- `devId` (String): ID của thiết bị
- `name` (String): Tên thiết bị
- `iconUrl` (String): URL icon của thiết bị
- `isOnline` (bool): Trạng thái online
- `isCloudOnline` (bool?): Trạng thái online qua cloud
- `isLocalOnline` (bool?): Trạng thái online local
- `dps` (Map<String, dynamic>?): Thông tin DPS
- `dpCodes` (Map<String, dynamic>?): Thông tin DP Codes
- `productId` (String?): ID sản phẩm
- `category` (String?): Danh mục thiết bị
- `ip` (String?): IP của thiết bị
- `mac` (String?): MAC address của thiết bị
- Và nhiều thuộc tính khác...

## Clean Architecture Flow

```
UI → Bloc → UseCase → Repository Interface → Repository Impl → DataSource
```

1. **UI**: Gửi event đến Bloc
2. **Bloc**: Xử lý event và gọi UseCase
3. **UseCase**: Chứa business logic và gọi Repository
4. **Repository Interface**: Định nghĩa contract
5. **Repository Impl**: Implement logic và gọi DataSource
6. **DataSource**: Gọi Tuya SDK hoặc API

## Tích hợp với Native Code

Feature này đã được tích hợp với code native iOS hiện có:

### Native iOS Components

1. **TuyaDeviceInfoService.swift** - Service để lấy thông tin thiết bị từ Tuya SDK
2. **TuyaDeviceInfoHandler.swift** - Handler để xử lý Flutter method calls
3. **AppDelegate.swift** - Đã đăng ký handler mới

### Method Channel

- **Channel Name**: `tuya_device_info`
- **Methods**:
  - `getDeviceById` - Lấy thông tin chi tiết thiết bị
  - `getAllDevices` - Lấy danh sách tất cả thiết bị
  - `getCameraDevices` - Lấy danh sách camera
  - `updateDeviceName` - Cập nhật tên thiết bị
  - `deleteDevice` - Xóa thiết bị
  - `isDeviceOnline` - Kiểm tra trạng thái online
  - `getDeviceDps` - Lấy thông tin DPS
  - `getDeviceDpCodes` - Lấy thông tin DP Codes

### Test Integration

Sử dụng `TuyaCameraTestWidget` để test tích hợp:

```dart
// Trong main.dart hoặc test screen
MaterialApp(
  home: TuyaCameraTestWidget(),
)
```

## Lưu ý

- ✅ Đã tích hợp với Tuya SDK native
- ✅ Sử dụng homeId động từ user session
- ✅ Error handling đầy đủ
- ✅ Logging chi tiết cho debug
- Đảm bảo khởi tạo `TuyaCameraDI.init()` trước khi sử dụng
- Dispose dependencies khi không cần thiết: `TuyaCameraDI.dispose()`
