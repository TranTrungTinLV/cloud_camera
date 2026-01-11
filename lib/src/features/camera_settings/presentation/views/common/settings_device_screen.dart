/// -------------------------------------------------------------------------
/// 📁 settings_device_screen.dart
///
/// ✅ Mục đích:
/// Màn hình chính để cấu hình các nhóm chức năng của thiết bị.
///
/// ✅ Flow:
/// - Hiển thị thông tin thiết bị (tên + hình ảnh)
/// - Hiển thị các nhóm cài đặt: Alarm Settings, Storage Settings, Device Settings
/// - Sử dụng widget_setting để render từng nhóm theo mock data.
/// - Có 2 nút dưới cùng: restart thiết bị và xoá thiết bị.
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/config/injection_container.dart';
import 'package:camera_app/src/core/enums/customButtonType.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/camera_settings/data/mock/setting_mock.dart';
import 'package:camera_app/src/features/camera_settings/data/models/setting_models.dart';
import 'package:camera_app/src/features/camera_settings/presentation/widgets/setting_widget.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/routes/app_routes.dart';
import 'package:camera_app/src/widgets/alert/custom_top_alert.dart';
import 'package:camera_app/src/widgets/appBar/custom_appbar_widget.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

class SettingDeviceScreen extends StatefulWidget {
  const SettingDeviceScreen({super.key});

  @override
  State<SettingDeviceScreen> createState() => _SettingDeviceScreenState();
}

class _SettingDeviceScreenState extends State<SettingDeviceScreen> with WidgetsBindingObserver {
  late TuyaCameraModel device;
  bool hasSDCard = false; // Flag để check có SD card hay không
  bool isCheckingSD = true; // Loading state khi đang check SD
  String? nightVisionValue; // Giá trị night vision từ DP 124
  bool isCheckingNightVision = true; // Loading state khi đang check night vision
  bool isCheckingPower = true;
  String? powerModeValue; // "0" | "1" | null

  // --- Thêm biến kiểm tra DP 147 ---
  bool isCheckingLowPower = true;
  double? wirelessLowpower;

  bool _isDeviceDataRefreshed = false; // ✅ Flag để tránh refresh nhiều lần
  bool _hasInitialized = false; // ✅ Flag để tránh gọi lại didChangeDependencies
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      // Refresh night vision khi app được resume
      debugPrint("📱 App resumed in settings, refreshing night vision value");
      _checkNightVisionStatus();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // ✅ Chỉ chạy một lần để tránh gọi lại khi rebuild
    if (_hasInitialized) return;

    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    if (args != null && args['device'] != null) {
      device = args['device'] as TuyaCameraModel;
      _hasInitialized = true;
      // ✅ Chỉ refresh device nếu dps trống hoặc thiếu dữ liệu quan trọng
      if (_shouldRefreshDeviceData()) {
        _refreshDeviceData();
      } else {
        _isDeviceDataRefreshed = true;
      }

      _checkSDCardStatus(); // Check SD card khi load device
      _checkNightVisionStatus(); // Check night vision khi load device
      _checkPowerModeStatus();
      _checkWirelessLowPowerStatus();
    }
  }

  List<SettingModels> filterSettingsByDps(List<SettingModels> settings, Map<String, dynamic> dps) {
    return settings.where((setting) {
      final dp = setting.dps;
      // Nếu dp == null hoặc rỗng => luôn hiển thị
      if (dp == null || dp.trim().isEmpty) return true;
      // Còn lại thì check dps có trong device không
      return dps.containsKey(dp);
    }).toList();
  }

  /// Kiểm tra xem có cần refresh device data hay không
  bool _shouldRefreshDeviceData() {
    // Nếu đã refresh rồi thì không cần refresh nữa
    if (_isDeviceDataRefreshed) return false;

    // Nếu dps trống thì cần refresh
    if (device.dps.isEmpty || device.dps.length < 5) {
      return true;
    }

    // Kiểm tra các DP quan trọng cho Settings Screen
    final criticalDps = ['110', '124', '146']; // SD status, Night vision, Power mode
    final missingDps = criticalDps.where((dp) => !device.dps.containsKey(dp)).toList();

    if (missingDps.isNotEmpty) {
      return true;
    }

    return false;
  }

  void _checkWirelessLowPowerStatus() {
    debugPrint("🔋 Checking low power threshold (DP 147) for device: ${device.devId}");

    if (device.dps.containsKey('145')) {
      final value = device.dps['145']?.toString() ?? '';
      _handleWirelessLowPowerResponse(value);
      return;
    }

    if (!device.isLowPowerDevice) {
      debugPrint("ℹ️ Skipping battery check for non-low-power device");
      setState(() => isCheckingLowPower = false);
      return;
    }

    setState(() => isCheckingLowPower = true);
    context.read<TuyaCameraBloc>().add(GetDpJsonValueEvent(devId: device.devId, dpCode: '145'));
  }

  void _handleWirelessLowPowerResponse(String value) {
    debugPrint("📥 Wireless low power (DP147) response: $value");
    setState(() {
      isCheckingLowPower = false;
      try {
        // Xử lý trường hợp firmware trả kiểu "20%" hoặc "30"
        wirelessLowpower = double.tryParse(value.replaceAll('%', '').trim()) ?? 20;
        debugPrint("luong pin $wirelessLowpower");
      } catch (_) {
        // wirelessLowpower = 20;
      }
    });
  }

  /// Làm mới dữ liệu device để đảm bảo có đầy đủ thông tin dps
  void _refreshDeviceData() {
    if (_isDeviceDataRefreshed) {
      return;
    }

    _isDeviceDataRefreshed = true; // Set flag để tránh gọi lại
    final bloc = context.read<TuyaCameraBloc>();
    bloc.add(GetDeviceByIdEvent(device.devId));
  }

  /// Kiểm tra xem thiết bị có SD card hay không
  void _checkSDCardStatus() {
    // ✅ Nếu đã có dữ liệu DP 110 trong device.dps, sử dụng luôn
    if (device.dps.containsKey('110')) {
      final sdStatus = device.dps['110']?.toString() ?? '';
      _handleSDCardResponse(sdStatus);
      return;
    }

    // Nếu chưa có thì mới gọi API
    final bloc = context.read<TuyaCameraBloc>();
    bloc.add(GetDpJsonValueEvent(devId: device.devId, dpCode: '110')); // DP 110 - sd_status
  }

  void _checkPowerModeStatus() {
    debugPrint("🔌 Checking power mode (DP 146) for device: ${device.devId}");

    // ✅ Nếu đã có dữ liệu DP 146 trong device.dps, sử dụng luôn
    if (device.dps.containsKey('146')) {
      final powerMode = device.dps['146']?.toString() ?? '';
      _handlePowerModeResponse(powerMode);
      return;
    }

    setState(() => isCheckingPower = true);
    context.read<TuyaCameraBloc>().add(GetDpJsonValueEvent(devId: device.devId, dpCode: '146'));
  }

  /// Kiểm tra giá trị night vision mode
  void _checkNightVisionStatus() {
    debugPrint("🌙 Checking night vision status for device: ${device.devId}");

    // ✅ Nếu đã có dữ liệu DP 124 trong device.dps, sử dụng luôn
    if (device.dps.containsKey('124')) {
      final nightVision = device.dps['124']?.toString() ?? '';
      debugPrint("🎯 Using cached night vision from DPS: $nightVision");
      _handleNightVisionResponse(nightVision);
      return;
    }

    setState(() {
      isCheckingNightVision = true;
    });
    final bloc = context.read<TuyaCameraBloc>();
    bloc.add(GetDpJsonValueEvent(devId: device.devId, dpCode: '124')); // DP 124 - night vision mode
  }

  /// Xử lý response từ SD card status check
  void _handleSDCardResponse(String value) {
    setState(() {
      isCheckingSD = false;

      // ✅ FIX: Xử lý các trường hợp có SD card
      if (value.toLowerCase() == 'true' ||
          value == '1' ||
          value == '2' ||
          value == '3' ||
          value == '4' ||
          value == '7') {
        hasSDCard = true;
        debugPrint("💾✅ SD card detected (status: $value) - hasSDCard set to TRUE");
        return;
      }

      // Xử lý các trường hợp không có SD card
      if (value.toLowerCase() == 'false' || value == '5') {
        hasSDCard = false;
        debugPrint("💾❌ No SD card detected (status: $value) - hasSDCard set to FALSE");
        return;
      }

      // Default case
      hasSDCard = false;
      debugPrint("💾❓ Unknown SD status: $value, assuming no SD card - hasSDCard set to FALSE");
    });
  }

  void _handlePowerModeResponse(String value) {
    debugPrint("📥 Power mode (DP146) response: $value");
    setState(() {
      isCheckingPower = false;
      // Tuya có thể trả "0"/"1" hoặc "battery"/"wired" tùy model
      switch (value) {
        case '0':
        case 'battery':
        case 'Battery':
          powerModeValue = '0';
          break;
        case '1':
        case 'wired':
        case 'Adapter':
          powerModeValue = '1';
          break;
        default:
          // phòng trường hợp về "true"/"false" hoặc rỗng
          powerModeValue =
              (value.trim().toLowerCase() == 'battery')
                  ? '0'
                  : (value.trim().toLowerCase() == 'wired')
                  ? '1'
                  : null;
          break;
      }
    });
  }

  /// Xử lý response từ night vision status check
  void _handleNightVisionResponse(String value) {
    debugPrint("📥 Night vision status response: $value");
    setState(() {
      nightVisionValue = value;
      isCheckingNightVision = false;
    });
  }

  void _handleRestartDevice() {
    final bloc = context.read<TuyaCameraBloc>();
    bloc.add(SetDpValueEvent(deviceId: device.devId, dpCode: '162', value: true));
    // Hiển thị thông báo thành công
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(S.of(context)!.device_restarted), backgroundColor: Colors.green));
  }

  void _handleDeleteDevice(S localization) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(localization.del_device_confirm_title),
          content: Text(localization.del_device_confirm_desc),
          backgroundColor: AppTheme.getTopBarBackgroundColor(context),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(localization.cancel)),
            TextButton(
              onPressed: () {
                // ✅ Đóng dialog trước khi xóa
                Navigator.of(context).pop();
                final bloc = context.read<TuyaCameraBloc>();
                bloc.add(DeleteDeviceEvent(device.devId));
              },
              child: Text(localization.delete, style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  // ✅ Navigate về Home và refresh danh sách camera
  void _navigateToHomeAndRefresh(BuildContext context, S localizations) {
    // Hiển thị thông báo thành công với delay ngắn để mượt mà
    TopAlertManager.showSuccess(context, localizations.del_device_success);
    // Navigate về BottomNavigation (chứa Home) và clear toàn bộ stack
    Navigator.of(context).pushNamedAndRemoveUntil(
      '/bottomNavigation',
      (route) => false, // Clear toàn bộ navigation stack
    );

    // ✅ Delay nhỏ để đảm bảo navigation hoàn tất, rồi refresh danh sách
    Future.delayed(const Duration(milliseconds: 300), () {
      if (context.mounted) {
        // Trigger refresh danh sách camera ở Home
        final tuyaCameraBloc = sl<TuyaCameraBloc>();
        tuyaCameraBloc.add(RefreshDevicesEvent());
      }
    });
  }

  // Widget icon mặc định cho thiết bị
  Widget _buildDefaultDeviceIcon() {
    return Container(
      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8.r)),
      child: Icon(Icons.videocam, size: 30.sp, color: Colors.grey[600]),
    );
  }

  @override
  Widget build(BuildContext context) {
    debugPrint("device::: $device");
    final localizations = S.of(context)!;
    return BlocListener<TuyaCameraBloc, TuyaCameraState>(
      listener: (context, state) {
        debugPrint("state setting::::$state");

        if (state is DeviceDeleted) {
          // ✅ Xóa thành công - navigate về Home và refresh danh sách
          _navigateToHomeAndRefresh(context, localizations);
        } else if (state is DeviceByIdLoaded) {
          // ✅ Cập nhật device với dữ liệu mới từ server
          setState(() {
            device = state.device;
            // Reset flag để có thể refresh lại nếu cần trong tương lai
            // _isDeviceDataRefreshed = false; // Không reset  để tránh refresh lại
          });
        } else if (state is DpJsonValueLoaded) {
          debugPrint("🔊 DpJsonValueLoaded - DP: ${state.dpCode}, Value: '${state.value}'");
          // ✅ Xử lý response từ SD card check (DP 110) và night vision check (DP 124)
          if (state.dpCode == '110') {
            _handleSDCardResponse(state.value);
          } else if (state.dpCode == '124') {
            _handleNightVisionResponse(state.value);
          } else if (state.dpCode == '146') {
            _handlePowerModeResponse(state.value); // ✅ mới
          } else if (state.dpCode == '145') {
            _handleWirelessLowPowerResponse(state.value);
          } else {
            debugPrint('🚫 Ignoring DP response for ${state.dpCode}, expecting 110, 124, or 146');
          }
        } else if (state is TuyaCameraError) {
          // Hiển thị thông báo lỗi nếu xóa thiết bị thất bại hoặc không thể check SD/night vision
          if (isCheckingSD || isCheckingNightVision || isCheckingPower) {
            setState(() {
              if (isCheckingSD) {
                hasSDCard = false;
                isCheckingSD = false;
                debugPrint("❌ Cannot check SD status, assuming no SD card");
              }
              if (isCheckingNightVision) {
                nightVisionValue = null;
                isCheckingNightVision = false;
                debugPrint("❌ Cannot check night vision status");
              }
              if (isCheckingPower) {
                powerModeValue = null; // unknown
                isCheckingPower = false;
                debugPrint("❌ Cannot check power mode (DP146)");
              }
            });
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(S.of(context)!.device_not_support_sharing), backgroundColor: Colors.red),
            );
          }
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.getBackgroundColor(context),
        appBar: CustomAppBar(title: localizations.setting_device),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: Column(
              children: [
                // Header hiển thị thông tin thiết bị
                _buildDeviceHeader(),
                // Các nhóm cài đặt
                Column(
                  spacing: 10.sp,
                  children: [
                    // ! Alarm Settings (Cài đặt báo động)
                    widget_setting(
                      titleSettings: localizations.alarm_setting,
                      setting: filterSettingsByDps(settingAlarm, device.dps),
                      device: device,
                    ),

                    // ! Storage Settings (Cài đặt lưu trữ) - chỉ hiển thị khi có SD card
                    _buildStorageSettingsWidget(localizations),

                    // ! Loading indicator khi đang check SD card
                    if (isCheckingSD)
                      Container(
                        padding: EdgeInsets.symmetric(vertical: 20.h),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(width: 16.w, height: 16.h, child: CircularProgressIndicator(strokeWidth: 2)),
                            SizedBox(width: 8.w),
                            Text(
                              S.of(context)!.checking_memory_card,
                              style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    // ! Device Settings (Cài đặt thiết bị)
                    widget_setting(
                      titleSettings: localizations.setting_device,
                      setting: filterSettingsByDps(settingDeviceNew, device.dps),
                      device: device,
                      nightVisionValue: nightVisionValue, // Truyền giá trị night vision
                      onNightVisionRefreshNeeded: _checkNightVisionStatus, // Callback để refresh
                    ),
                  ],
                ),
                SizedBox(height: 30.h),
                // Các nút hành động
                Column(
                  spacing: 10.sp,
                  children: [
                    CustomBottom(
                      onPressed: _handleRestartDevice,
                      horizontal: 3.w,
                      vertical: 0.h,
                      type: CustomButtonType.custom,
                      title: localizations.reset_device,
                    ),
                    CustomBottom(
                      onPressed: () => _handleDeleteDevice(localizations),
                      horizontal: 3.w,
                      vertical: 0.h,
                      type: CustomButtonType.custom,
                      colour: AppTheme.lightErrorColor,
                      title: localizations.del_device,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ✅ Widget riêng để xử lý Storage Settings với debug logs chi tiết
  Widget _buildStorageSettingsWidget(S localizations) {
    if (!isCheckingSD && hasSDCard) {
      return widget_setting(
        titleSettings: localizations.storage_setting,
        setting: filterSettingsByDps(settingStorageNew, device.dps),
        device: device,
      );
    } else {
      return const SizedBox.shrink(); // Widget rỗng thay vì không return gì
    }
  }

  // Widget hiển thị thông tin thiết bị
  Widget _buildDeviceHeader() {
    final localization = S.of(context);
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, AppRoutes.infoDevice, arguments: {'device': device});
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 20.w),
        margin: EdgeInsets.only(bottom: 20.h),
        decoration: BoxDecoration(
          color: AppTheme.getSurfaceColor(context),
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(color: Colors.grey.withOpacity(0.1), spreadRadius: 1, blurRadius: 4, offset: Offset(0, 2)),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Hình ảnh thiết bị
            Container(
              width: 80.w,
              height: 80.h,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(8.r), color: Colors.grey[100]),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child:
                    device.iconUrl.isNotEmpty
                        ? Image.network(
                          device.iconUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _buildDefaultDeviceIcon();
                          },
                        )
                        : _buildDefaultDeviceIcon(),
              ),
            ),
            SizedBox(width: 16.w),
            // Thông tin thiết bị
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    device.name,
                    style: Theme.of(
                      context,
                    ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w400, fontSize: 18.sp),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    children: [
                      if (powerModeValue == '0') // Pin
                        Row(
                          children: [
                            if (wirelessLowpower != null) ...[
                              if (wirelessLowpower! > 50)
                                SvgPicture.asset(
                                  'assets/images/battery/fluent_battery-5-regular.svg',
                                  width: 20.w,
                                  height: 20.h,
                                  color: AppTheme.getTextFeildColor(context),
                                )
                              else if (wirelessLowpower! > 30)
                                SvgPicture.asset(
                                  'assets/images/battery/fluent_battery-3-regular.svg',
                                  width: 20.w,
                                  height: 20.h,
                                  color: AppTheme.getTextFeildColor(context),
                                )
                              else if (wirelessLowpower! > 15)
                                SvgPicture.asset(
                                  'assets/images/battery/fluent_battery-1-regular.svg',
                                  width: 20.w,
                                  height: 20.h,
                                  color: AppTheme.getTextError(context),
                                )
                              else
                                SvgPicture.asset(
                                  'assets/images/battery/fluent_battery-0-regular.svg',
                                  width: 20.w,
                                  height: 20.h,
                                  color: AppTheme.getTextFeildColor(context),
                                ),
                            ] else
                              SvgPicture.asset(
                                'assets/images/battery/fluent_battery-0-regular.svg',
                                width: 20.w,
                                height: 20.h,
                                color: AppTheme.getTextFeildColor(context),
                              ),
                            SizedBox(width: 6),
                            Text("Pin", style: TextStyle(fontSize: 12.sp, color: AppTheme.getTextFeildColor(context))),
                          ],
                        )
                      else if (powerModeValue == '1') // Nguồn điện
                        Row(
                          children: [
                            Icon(Icons.power, color: AppTheme.getPrimaryColor(context)),
                            SizedBox(width: 6),
                            Text(
                              localization!.power_source,
                              style: TextStyle(fontSize: 12.sp, color: AppTheme.getTextFeildColor(context)),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
            // Mũi tên hoặc icon trạng thái
            Icon(Icons.chevron_right, color: AppTheme.getPrimaryColor(context), size: 32.sp),
          ],
        ),
      ),
    );
  }
}
