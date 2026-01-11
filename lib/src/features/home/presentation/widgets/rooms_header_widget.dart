import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/home_management/domain/entities/room_entity.dart';
import 'package:camera_app/src/features/home_management/presentation/bloc/room_bloc.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'menu_popup_widget.dart';

/// Widget hiển thị header với danh sách phòng và nút PLAY
/// Cho phép lọc thiết bị theo phòng được chọn
class RoomsHeaderWidget extends StatefulWidget {
  final S? localization;
  final List<TuyaCameraModel> allDevices;
  final Function(List<TuyaCameraModel>) onDevicesFiltered;
  final VoidCallback? onGridModeToggle;
  final bool isGridMode;
  bool? isCustomize = true; // Chế độ tùy chỉnh luôn bật
  RoomsHeaderWidget({
    super.key,
    this.localization,
    required this.allDevices,
    required this.onDevicesFiltered,
    this.onGridModeToggle,
    this.isGridMode = false,
    this.isCustomize = true,
  });

  @override
  State<RoomsHeaderWidget> createState() => _RoomsHeaderWidgetState();
}

class _RoomsHeaderWidgetState extends State<RoomsHeaderWidget> {
  String? _selectedRoom;
  int? selectedRoomId;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    context.read<RoomBloc>().add(RoomRequested());
  }

  @override
  void dispose() {
    super.dispose();
  }

  /// Text hiển thị cho tab "Tất cả phòng"
  String get _allRoomsText => widget.localization?.all ?? "Tất cả";

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RoomBloc, RoomState>(listener: _handleBlocListener, builder: _buildContent);
  }

  /// Xử lý các thay đổi state từ RoomBloc
  void _handleBlocListener(BuildContext context, RoomState state) {
    if (state is RoomLoaded && !_isInitialized) {
      _initializeDefaultSelection();
    } else if (state is RoomDevicesLoaded) {
      _updateFilteredDevices(state);
    }
  }

  /// Khởi tạo lựa chọn mặc định (Tất cả phòng)
  void _initializeDefaultSelection() {
    setState(() {
      _isInitialized = true;
      _selectedRoom = _allRoomsText;
    });
  }

  /// Cập nhật danh sách thiết bị được lọc
  void _updateFilteredDevices(RoomDevicesLoaded state) {
    final filteredDevices =
        state.devicesInRoom.map((entity) {
          return widget.allDevices.firstWhere(
            (device) => device.devId == entity.devId,
            orElse: () => _createFallbackDevice(entity),
          );
        }).toList();

    widget.onDevicesFiltered(filteredDevices);
  }

  /// Tạo device dự phòng khi không tìm thấy trong danh sách
  TuyaCameraModel _createFallbackDevice(dynamic entity) {
    return TuyaCameraModel(
      devId: entity.devId,
      name: entity.name,
      iconUrl: entity.iconUrl,
      isOnline: entity.isOnline,
      thumbnailPath: entity.thumbnailPath,
    );
  }

  /// Build nội dung chính dựa trên state
  Widget _buildContent(BuildContext context, RoomState state) {
    return switch (state) {
      RoomLoading() => _buildHeader(isLoading: true),
      RoomDevicesLoading() => _buildHeader(rooms: state.rooms),
      RoomLoaded() => _buildHeader(rooms: state.rooms),
      RoomDevicesLoaded() => _buildHeader(rooms: state.rooms),
      RoomError() => _buildHeader(errorMessage: state.message),
      _ => _buildHeader(),
    };
  }

  /// Build header layout chung
  Widget _buildHeader({List<RoomEntity>? rooms, bool isLoading = false, String? errorMessage}) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        children: [Expanded(child: _buildRoomTabs(rooms, isLoading, errorMessage)), _buildPlayButton(context)],
      ),
    );
  }

  /// Build danh sách tabs phòng
  Widget _buildRoomTabs(List<RoomEntity>? rooms, bool isLoading, String? errorMessage) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _buildTab(_allRoomsText, roomId: null),
          if (isLoading) ...[SizedBox(width: 14.w), _buildTab(S.of(context)!.loading, isLoading: true)],
          if (errorMessage != null) ...[
            SizedBox(width: 14.w),
            _buildTab("${S.of(context)!.error_prefix} $errorMessage", isError: true),
          ],

          if (rooms != null) ..._buildRoomTabsList(rooms),
        ],
      ),
    );
  }

  /// Build danh sách tabs từ danh sách phòng
  List<Widget> _buildRoomTabsList(List<RoomEntity> rooms) {
    return rooms
        .map((room) => [SizedBox(width: 14.w), _buildTab(room.name, roomId: room.roomId)])
        .expand((widgets) => widgets)
        .toList();
  }

  /// Build nút PLAY
  Widget _buildPlayButton(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(Icons.menu, color: isDarkMode ? Colors.white : Colors.black, size: 24.sp),
          onPressed: _showMenuDialog,
          splashRadius: 20.sp,
          constraints: BoxConstraints(), // để tự điều chỉnh padding
          padding: EdgeInsets.zero,
        ),
      ],
    );
  }

  /// Hiển thị popup menu
  void _showMenuDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return MenuPopupWidget(
          onCustomizeTap: widget.isCustomize! ? _handleCustomizeTap : null,
          onGridTap: widget.isCustomize! ? _handleGridTap : null,
          onOrderDeviceTap: widget.isCustomize! ? _handleCustomizeTap : null,
          isGridMode: widget.isGridMode,
        );
      },
    );
  }

  /// Xử lý khi tap vào "Tùy chỉnh"
  void _handleCustomizeTap() async {
    Navigator.of(context).pop();
    await Navigator.pushNamed(context, "/customize_home_screen");
    // Refresh rooms khi quay về
    if (mounted) {
      context.read<RoomBloc>().add(RoomRequested());
    }
  }

  /// Xử lý khi tap vào "Phòng"
  void _handleGridTap() {
    Navigator.of(context).pop();
    // Gọi callback để toggle grid mode
    widget.onGridModeToggle?.call();
  }

  /// Build từng tab phòng
  Widget _buildTab(String title, {int? roomId, bool isLoading = false, bool isError = false}) {
    final isActive = _selectedRoom == title;
    final isInteractive = !isLoading && !isError;

    return GestureDetector(
      onTap: isInteractive ? () => _handleTabTap(title, roomId) : null,
      child: Container(
        decoration: BoxDecoration(
          border: isActive ? Border(bottom: BorderSide(color: AppTheme.lightPrimaryColor, width: 2.w)) : null,
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: _getTabTextColor(isActive, isError, isLoading),
          ),
        ),
      ),
    );
  }

  /// Xử lý khi tap vào tab
  void _handleTabTap(String title, int? roomId) {
    setState(() {
      _selectedRoom = title;
      selectedRoomId = roomId;
    });

    if (roomId != null) {
      _loadRoomDevices(roomId);
    } else {
      widget.onDevicesFiltered(widget.allDevices);
    }
  }

  /// Load thiết bị trong phòng
  void _loadRoomDevices(int roomId) {
    final currentState = context.read<RoomBloc>().state;
    final homeId = _getHomeIdFromState(currentState);

    if (homeId != null) {
      context.read<RoomBloc>().add(RoomDevicesRequested(homeId, roomId));
    }
  }

  /// Lấy homeId từ state hiện tại
  int? _getHomeIdFromState(RoomState state) {
    return switch (state) {
      RoomLoaded() => state.home?.homeId,
      RoomDevicesLoading() => state.home?.homeId,
      RoomDevicesLoaded() => state.home?.homeId,
      _ => null,
    };
  }

  /// Lấy màu text cho tab
  Color _getTabTextColor(bool isActive, bool isError, bool isLoading) {
    if (isActive) return AppTheme.lightPrimaryColor;
    if (isError) return Colors.red;
    if (isLoading) return Colors.grey;
    return Colors.grey[600] ?? Colors.grey;
  }
}
