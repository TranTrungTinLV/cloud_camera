import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/home_management/presentation/bloc/room_bloc.dart';
import 'package:camera_app/src/widgets/alert/custom_top_alert.dart';
import 'package:camera_app/src/widgets/loaddings/standalone_loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../domain/entities/room_entity.dart';
import '../widgets/device_not_in_room_list.dart';
import '../widgets/room_device_list.dart';
import '../widgets/room_info_section.dart';

class RoomSettingScreen extends StatefulWidget {
  final RoomEntity room;
  final int homeId;
  const RoomSettingScreen({super.key, required this.room, required this.homeId});

  @override
  State<RoomSettingScreen> createState() => _RoomSettingScreenState();
}

class _RoomSettingScreenState extends State<RoomSettingScreen> {
  late RoomEntity _currentRoom;
  bool _isInitialLoadTriggered = false;

  // Cache device data để không cần rebuild
  List<dynamic>? _cachedSelectedDevices;
  List<dynamic>? _cachedUnselectedDevices;
  Set<String>? _cachedProcessingDeviceIds;
  dynamic _cachedHome;

  @override
  void initState() {
    super.initState();
    _currentRoom = widget.room;

    // CHỈ load một lần trong initState
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_isInitialLoadTriggered) {
        _isInitialLoadTriggered = true;
        final roomBloc = context.read<RoomBloc>();
        if (!roomBloc.isClosed) {
          roomBloc.add(RoomDevicesRequested(widget.homeId, _currentRoom.roomId));
        }
      }
    });
  }

  void _onRoomNameUpdated(String newRoomName) {
    if (newRoomName.isNotEmpty) {
      context.read<RoomBloc>().add(
        UpdateRoomNameRequested(
          homeId: widget.homeId.toString(),
          roomId: _currentRoom.roomId,
          newRoomName: newRoomName,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = S.of(context)!;
    return BlocListener<RoomBloc, RoomState>(
      listener: (context, state) {
        if (state is RoomDevicesError) {
          // Show alert ở listener (ngoài build phase) để tránh setState trong build của Overlay
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) TopAlertManager.showError(context, localization.error_add_device_to_room);
          });
        }

        // CHỈ update tên room, KHÔNG reload data
        if (state is UpdateRoomNameSuccess) {
          // Update tên room locally
          setState(() {
            _currentRoom = _currentRoom.copyWith(name: state.newRoomName);
          });
          // Hiển thị thông báo thành công
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) TopAlertManager.showSuccess(context, localization.room_name_updated_successfully);
          });
        }

        // Hiển thị lỗi nếu update thất bại
        if (state is UpdateRoomNameFailure) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) TopAlertManager.showError(context, localization.room_name_update_failed);
          });
        }
      },
      child: PopScope(
        onPopInvoked: (didPop) {
          if (didPop) {
            final roomBloc = context.read<RoomBloc>();
            roomBloc.add(RoomDataRefreshRequested());
          }
        },
        child: BlocBuilder<RoomBloc, RoomState>(
          builder: (context, state) {
            return Scaffold(
              backgroundColor: AppTheme.getBackgroundColor(context),
              appBar: AppBar(
                title: Text(localization.room_setting),
                leading: IconButton(
                  icon: Icon(Icons.arrow_back, color: AppTheme.getTextColor(context)),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
                backgroundColor: AppTheme.getTopBarBackgroundColor(context),
                elevation: 0,
                centerTitle: false,
                titleTextStyle: TextStyle(
                  color: AppTheme.getTextColor(context),
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                ),
                iconTheme: IconThemeData(color: AppTheme.getTextColor(context)),
              ),
              body: Builder(
                builder: (context) {
                  // Chỉ hiển thị loading khi đang load devices lần đầu
                  if (state is RoomDevicesLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  // Hiển thị nội dung khi đã load xong devices
                  else if (state is RoomDevicesLoaded) {
                    final selectedDevices = state.devicesInRoom;
                    final unselectedDevices = state.devicesNotInRoom;
                    final processingDeviceIds = state.processingDeviceIds;

                    // Cache data để dùng khi update room name
                    _cachedSelectedDevices = selectedDevices;
                    _cachedUnselectedDevices = unselectedDevices;
                    _cachedProcessingDeviceIds = processingDeviceIds;
                    _cachedHome = state.home;

                    return _buildContent(
                      selectedDevices,
                      unselectedDevices,
                      processingDeviceIds,
                      state.home,
                      localization,
                    );
                  }
                  // QUAN TRỌNG: Với các state update room name, vẫn hiển thị nội dung
                  // KHÔNG reload data, chỉ cần UI đã được update trong listener
                  else if (state is UpdateRoomNameSuccess ||
                      state is UpdateRoomNameFailure ||
                      state is UpdateRoomNameLoading) {
                    // Sử dụng cached data để hiển thị
                    if (_cachedSelectedDevices != null && _cachedUnselectedDevices != null) {
                      return _buildContent(
                        _cachedSelectedDevices!,
                        _cachedUnselectedDevices!,
                        _cachedProcessingDeviceIds ?? {},
                        _cachedHome,
                        localization,
                      );
                    }
                    return const Center(child: CircularProgressIndicator());
                  }
                  // Xử lý lỗi khi load devices
                  else if (state is RoomDevicesError) {
                    // Chỉ show alert ở BlocListener phía trên.
                    // Tại builder, giữ UI bằng dữ liệu cache nếu có; nếu không, hiển thị loading tối giản.
                    if (_cachedSelectedDevices != null && _cachedUnselectedDevices != null) {
                      return _buildContent(
                        _cachedSelectedDevices!,
                        _cachedUnselectedDevices!,
                        _cachedProcessingDeviceIds ?? {},
                        _cachedHome,
                        localization,
                      );
                    }
                    return StandaloneLoadingWidget.fullScreen();
                  }
                  // Default loading state
                  else {
                    return StandaloneLoadingWidget.fullScreen();
                  }
                },
              ),
            );
          },
        ),
      ),
    );
  }

  // Helper method để build nội dung
  Widget _buildContent(
    dynamic selectedDevices,
    dynamic unselectedDevices,
    dynamic processingDeviceIds,
    dynamic home,
    S localization,
  ) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 20.h),
          RoomInfoSection(
            room: _currentRoom, // Luôn dùng _currentRoom đã được update
            localizations: localization,
            home: home,
            onRoomNameUpdated: _onRoomNameUpdated,
          ),
          SizedBox(height: 20.h),
          RoomDeviceList(
            devices: selectedDevices,
            processingDeviceIds: processingDeviceIds,
            onAddDevice: (device) {
              context.read<RoomBloc>().add(
                RemoveDeviceFromRoomRequested(_currentRoom.roomId, device.devId, widget.homeId.toString()),
              );
            },
          ),
          SizedBox(height: 20.h),
          DeviceNotInRoomList(
            devices: unselectedDevices,
            processingDeviceIds: processingDeviceIds,
            localization: localization,
            onAddDevice: (device) {
              context.read<RoomBloc>().add(
                AddDeviceToRoomRequested(_currentRoom.roomId, device.devId, widget.homeId.toString()),
              );
            },
          ),
        ],
      ),
    );
  }
}
