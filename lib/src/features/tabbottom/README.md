# 📱 Tab Bottom Navigation Feature

## Tóm tắt
Feature quản lý bottom navigation với 4 tab chính: Home, Playback, Warning, Account.

## 🏗️ Kiến trúc Clean Architecture

```
lib/src/features/tabbottom/
├── presentation/
│   ├── views/
│   │   └── bottomNavigator.dart     # Main navigation screen
│   └── widgets/
│       ├── custom_app_bar_widget.dart         # Header component
│       ├── custom_bottom_nav_bar_widget.dart  # Bottom nav component
│       ├── tab_content_widget.dart            # Tab content manager
│       └── widgets.dart                       # Barrel export
├── tabbottom.dart                   # Feature barrel export
└── README.md                        # Documentation
```

## 📋 Components

### 1. BottomTabNavigationScreen
**Mục đích**: Main screen quản lý navigation state và điều phối các components.

**Responsibilities**:
- Quản lý current tab index
- Quản lý UI state (search visibility, layout mode)
- Lắng nghe user profile changes
- Điều phối giữa các widget components

### 2. CustomAppBarWidget
**Mục đích**: Header component với user info và action buttons.

**Features**:
- Hiển thị username/nickname
- Search toggle button
- Layout toggle button (grid/list)
- Popup menu với các options:
  - Quét QR code
  - Thiết bị Bluetooth
  - Thêm thiết bị thủ công
  - Tùy chỉnh giao diện
  - Theo dõi đa thiết bị

### 3. CustomBottomNavBarWidget
**Mục đích**: Bottom navigation với 4 tabs.

**Tabs**:
- 🏠 Home: Trang chủ
- 📹 Playback: Phát lại video
- ⚠️ Warning: Cảnh báo
- 👤 Account: Tài khoản

### 4. TabContentWidget
**Mục đích**: Quản lý nội dung hiển thị cho từng tab.

**Implementation**:
- Sử dụng `IndexedStack` để giữ state các tab
- Tab Home: Sử dụng HomeBloc và HomeScreen
- Tab Playback: Placeholder (coming soon)
- Tab Warning: WarningScreen
- Tab Account: InfoUserScreen

## 🔄 Data Flow

```
User Action → BottomTabNavigationScreen → Component Widget → Update State
     ↓                     ↓                      ↓              ↓
Navigate Tab → _onTabChanged → TabContentWidget → Show Content
Search Toggle → _onSearchToggle → CustomAppBarWidget → Update Icon
Layout Toggle → _onLayoutToggle → CustomizeHomeLayOutCubit → Update Layout
```

## 🚀 Usage

```dart
// Điều hướng đến màn hình với tab cụ thể
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => BottomTabNavigationScreen(initialIndex: 2), // Warning tab
  ),
);

// Import toàn bộ feature
import 'package:camera_app/src/features/tabbottom/tabbottom.dart';

// Hoặc import specific widgets
import 'package:camera_app/src/features/tabbottom/presentation/widgets/widgets.dart';
```

## 🎯 State Management

### Navigation State
- `_currentIndex`: Tab hiện tại được chọn
- `_onTabChanged(int index)`: Xử lý chuyển tab

### UI State
- `_isSearchVisible`: Hiển thị/ẩn search
- `_isGridLayout`: Layout mode (grid/list)

### User State
- `_user`: Thông tin user từ UserProfileBloc
- Lắng nghe `GetUserInfoSuccess` để cập nhật

## 🔧 Dependencies

- `flutter_bloc`: State management
- `flutter_screenutil`: Responsive design
- `CustomizeHomeLayOutCubit`: Layout state
- `UserProfileBloc`: User information
- Home feature: HomeBloc, HomeScreen
- Message feature: WarningScreen
- User Profile feature: InfoUserScreen

## 📝 Notes

- Sử dụng `IndexedStack` để preserve state giữa các tab
- AppBar và BottomNavBar được tách thành components riêng biệt
- Tuân thủ Clean Architecture pattern
- Responsive design với ScreenUtil
- Support localization với generated l10n
