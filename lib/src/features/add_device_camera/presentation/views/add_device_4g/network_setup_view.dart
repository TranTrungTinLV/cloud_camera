import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/enums/customButtonType.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/bloc/device_config/device_addition_flow_bloc.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/bloc/device_config/device_addition_flow_event.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/bloc/device_config/device_addition_flow_state.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/views/add_device_4g/build_indicator_widget.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/views/add_device_4g/qr_code_scanning_view.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/widgets/appBar/custom_appbar_widget.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:camera_app/src/widgets/toast/toast_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// -------------------------------------------------------------------------
/// 📁 Màn hình: NetworkSetupView
///
/// ✅ Mục đích:
/// Hiển thị trạng thái thiết lập mạng cho thiết bị camera 4G
///
/// ✅ Chức năng chính:
/// 1. Hiển thị hình ảnh minh họa quá trình thiết lập mạng
/// 2. Thông báo trạng thái tìm kiếm mạng của SIM card
/// 3. Hướng dẫn xử lý khi có lỗi cấu hình mạng
/// 4. Chuyển sang bước tiếp theo
///
/// ⚠️ Lưu ý:
/// - Màn hình này tập trung vào trạng thái thiết lập mạng
/// - Cần đảm bảo thông tin rõ ràng, dễ hiểu
/// - Đã thêm loading state và error handling
/// -------------------------------------------------------------------------
class NetworkSetupView extends StatefulWidget {
  const NetworkSetupView({super.key});

  @override
  State<NetworkSetupView> createState() => _NetworkSetupViewState();
}

class _NetworkSetupViewState extends State<NetworkSetupView> {
  bool _isProcessing = false;
  bool _hasNavigated = false;

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context)!;
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      body: SafeArea(
        child: MultiBlocListener(
          listeners: [
            // 1) Lắng nghe khi có homeId
            BlocListener<TuyaCameraBloc, TuyaCameraState>(
              listener: (context, state) {
                if (state is CurrentHomeIdLoaded) {
                  context.read<DeviceAdditionFlowBloc>().add(GetTokened(state.homeId));
                } else if (state is TuyaCameraError) {
                  setState(() => _isProcessing = false);
                  ToastMessage.showErrorToast(state.message);
                }
              },
            ),

            // 2) Lắng nghe flow để tạo QR
            BlocListener<DeviceAdditionFlowBloc, DeviceAdditionFlowState>(
              listener: (context, state) {
                if (state is ReadyForPairComboDevice) {
                  // SSID/PWD null cho 4G
                  context.read<DeviceAdditionFlowBloc>().add(ConfigWifiDeviced("", "", state.token, 120));
                }

                // 3) Đã tạo QR -> Navigate
                if (state is ConfigureWifiDeviceSuccess && !_hasNavigated) {
                  _hasNavigated = true;
                  setState(() => _isProcessing = false);
                  // Check if widget is still mounted and not already navigated away
                  if (mounted) {
                    final currentRoute = ModalRoute.of(context);
                    final isStillOnThisScreen = currentRoute?.isCurrent ?? false;

                    if (!isStillOnThisScreen) {
                      return;
                    }

                    // Use pushReplacement to remove this screen from stack
                    // This prevents the listener from triggering again
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => QrCodeScanningView(base64Qr: state.base64Qr)),
                    );
                  }
                }

                // Handle errors
                if (state is ConfigureWifiDeviceFailure) {
                  setState(() {
                    _isProcessing = false;
                    _hasNavigated = false;
                  });
                  ToastMessage.showErrorToast(localizations.cannot_create_qrcode);
                }
              },
            ),
          ],
          child: Stack(
            children: [
              Column(
                children: [
                  // Header
                  _buildHeader(context, localizations),

                  // Main Content
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        children: [
                          SizedBox(height: 30.h),

                          // Network Setup Image
                          _buildNetworkSetupImage(context),

                          SizedBox(height: 20.h),

                          // Pagination Indicator
                          BuildPageIndicatorWidget(currentIndex: 2),

                          SizedBox(height: 20.h),

                          // Network Status
                          _buildNetworkStatus(localizations, context),

                          const Spacer(),

                          // Action Buttons
                          _buildActionButtons(context, localizations),

                          SizedBox(height: 30.h),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // Loading Overlay
              if (_isProcessing)
                Container(
                  color: Colors.black.withOpacity(0.5),
                  child: Center(
                    child: Container(
                      padding: EdgeInsets.all(30.w),
                      decoration: BoxDecoration(
                        color: AppTheme.getSurfaceColor(context),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: AppTheme.lightPrimaryColor),
                          SizedBox(height: 20.h),
                          Text(
                            S.of(context)!.creating_qr_code,
                            style: TextStyle(
                              color: AppTheme.getTextColor(context),
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, S localizations) {
    return CustomAppBar(
      title: localizations.add_device_title,
      onBackPressed: _isProcessing ? null : () => Navigator.pop(context),
    );
  }

  Widget _buildNetworkSetupImage(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 300.h,
      decoration: BoxDecoration(color: AppTheme.getSurfaceColor(context), borderRadius: BorderRadius.circular(20.r)),
      child: Stack(
        children: [
          // Left Side: Phone with QR Code
          Positioned(
            left: 30.w,
            top: 50.h,
            child: Column(
              children: [
                // Phone Frame
                Container(
                  width: 120.w,
                  height: 200.h,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(15.r),
                    border: Border.all(color: Colors.grey, width: 2),
                  ),
                  child: Column(
                    children: [
                      // Phone Screen
                      Expanded(
                        child: Container(
                          margin: EdgeInsets.all(8.w),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10.r)),
                          child: Center(
                            child: Container(
                              width: 80.w,
                              height: 80.w,
                              decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(5.r)),
                              child: Icon(Icons.qr_code, size: 50.sp, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 15.h),

                // Hand Icon
                Icon(Icons.touch_app, size: 30.sp, color: Colors.orange),
              ],
            ),
          ),

          // Right Side: Camera Device
          Positioned(
            right: 30.w,
            top: 50.h,
            child: Column(
              children: [
                // Camera Device
                Container(
                  width: 120.w,
                  height: 120.w,
                  decoration: BoxDecoration(
                    color: AppTheme.getBackgroundColor(context),
                    borderRadius: BorderRadius.circular(15.r),
                    border: Border.all(color: Colors.grey, width: 2),
                  ),
                  child: Stack(
                    children: [
                      // Camera Lens
                      Center(
                        child: Container(
                          width: 60.w,
                          height: 60.w,
                          decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                          child: Center(
                            child: Container(
                              width: 40.w,
                              height: 40.w,
                              decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                            ),
                          ),
                        ),
                      ),

                      // Antennas
                      Positioned(
                        top: 10.h,
                        left: 20.w,
                        child: Container(
                          width: 4.w,
                          height: 20.h,
                          decoration: BoxDecoration(color: Colors.grey, borderRadius: BorderRadius.circular(2.r)),
                        ),
                      ),

                      Positioned(
                        top: 10.h,
                        right: 20.w,
                        child: Container(
                          width: 4.w,
                          height: 20.h,
                          decoration: BoxDecoration(color: Colors.grey, borderRadius: BorderRadius.circular(2.r)),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 15.h),

                // Status Lights
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildStatusLight(1, false),
                    SizedBox(width: 8.w),
                    _buildStatusLight(2, false),
                    SizedBox(width: 8.w),
                    _buildStatusLight(3, false),
                    SizedBox(width: 8.w),
                    _buildStatusLight(4, false),
                    SizedBox(width: 8.w),
                    _buildStatusLight(5, true), // Active light
                  ],
                ),
              ],
            ),
          ),

          // Connection Line
          Positioned(
            top: 150.h,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 100.w,
                height: 2.h,
                decoration: BoxDecoration(color: Colors.grey, borderRadius: BorderRadius.circular(1.r)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusLight(int number, bool isActive) {
    return Container(
      width: 12.w,
      height: 12.w,
      decoration: BoxDecoration(
        color: isActive ? Colors.blue : Colors.grey.withOpacity(0.3),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.grey, width: 1),
      ),
    );
  }

  Widget _buildNetworkStatus(S localizations, BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(15.r)),
      child: Column(
        children: [
          // Network Search Status
          Row(
            children: [
              Icon(Icons.search, color: Colors.blue, size: 20.sp),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  localizations.simcard_searching_network,
                  style: TextStyle(color: AppTheme.getTextColor(context), fontSize: 14.sp, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),

          SizedBox(height: 15.h),

          // Troubleshooting Info
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.orange, size: 20.sp),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  localizations.simcard_no_network,
                  style: TextStyle(color: AppTheme.getTextColor(context), fontSize: 13.sp, height: 1.4),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, S localizations) {
    return Column(
      children: [
        // Next Button
        CustomBottom(
          title: localizations.cont,
          onPressed:
              _isProcessing
                  ? null
                  : () {
                    if (_hasNavigated) return;

                    setState(() => _isProcessing = true);

                    try {
                      final deviceFlow = context.read<DeviceAdditionFlowBloc>();
                      final tuyaBloc = context.read<TuyaCameraBloc>();

                      // Gắn cờ 4G: SSID/PWD = null
                      deviceFlow.lastSsid = null;
                      deviceFlow.lastPassword = null;

                      // Lấy homeId → trigger chain events
                      tuyaBloc.add(const GetCurrentHomeIdEvent());
                    } catch (e) {
                      setState(() => _isProcessing = false);
                      ToastMessage.showErrorToast('${S.of(context)!.error_occurred}: $e');
                    }
                  },
          type: CustomButtonType.gradient,
          width: double.infinity,
          horizontal: 20.w,
          vertical: 10.h,
        ),

        SizedBox(height: 10.h),

        // Help Button
        CustomBottom(
          title: localizations.need_help,
          onPressed: _isProcessing ? null : () => _showHelpDialog(context),
          type: CustomButtonType.custom,
          width: double.infinity,
          horizontal: 20.w,
          vertical: 10.h,
        ),
      ],
    );
  }

  void _showHelpDialog(BuildContext context) {
    final localizations = S.of(context);
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppTheme.getBackgroundColor(context),
          title: Text(
            localizations!.guide_4g_setup,
            style: TextStyle(color: AppTheme.getTextColor(context), fontSize: 18.sp, fontWeight: FontWeight.w600),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHelpItem(localizations.check_sim_card, localizations.check_sim_card_desc),
                SizedBox(height: 15.h),
                _buildHelpItem(localizations.power_supply, localizations.power_supply_desc),
                SizedBox(height: 15.h),
                _buildHelpItem(localizations.network_signal, localizations.network_signal_desc),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                localizations.understood,
                style: TextStyle(
                  color: AppTheme.getPrimaryColor(context),
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHelpItem(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(color: AppTheme.getPrimaryColor(context), fontSize: 15.sp, fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 8.h),
        Text(content, style: TextStyle(color: AppTheme.getTextColor(context), fontSize: 14.sp, height: 1.4)),
      ],
    );
  }
}
