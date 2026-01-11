import 'dart:convert';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/config/injection_container.dart';
import 'package:camera_app/src/core/enums/customButtonType.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/bloc/device_pairing/device_pairing_bloc.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/bloc/device_pairing/device_pairing_event.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/utils/pairing_success_handler.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/views/setup_complete_view.dart';
import 'package:camera_app/src/widgets/appBar/custom_appbar_widget.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// -------------------------------------------------------------------------
/// 📁 Màn hình: QrCodeScanningView
///
/// ✅ Mục đích:
/// Hướng dẫn người dùng quét QR code từ thiết bị camera 4G
///
/// ✅ Chức năng chính:
/// 1. Hiển thị QR code để người dùng quét
/// 2. Hướng dẫn khoảng cách quét tối ưu
/// 3. Minh họa quá trình quét với animation
/// 4. Xác nhận việc nghe thấy tiếng beep
///
/// ⚠️ Lưu ý:
/// - Màn hình này tập trung vào việc quét QR code
/// - Cần đảm bảo QR code hiển thị rõ ràng, dễ quét
/// -------------------------------------------------------------------------
class QrCodeScanningView extends StatefulWidget {
  final String base64Qr;
  const QrCodeScanningView({super.key, required this.base64Qr});

  @override
  State<QrCodeScanningView> createState() => _QrCodeScanningViewState();
}

class _QrCodeScanningViewState extends State<QrCodeScanningView> with PairingSuccessHandler {
  late DevicePairingBloc _devicePairingBloc;

  @override
  void initState() {
    super.initState();
    _devicePairingBloc = sl<DevicePairingBloc>();
    _devicePairingBloc.add(ProcessQrDataEvent(rawQrData: widget.base64Qr));

    // 🎯 Sử dụng mixin để lắng nghe pairing success từ cả bloc và native
    startListeningForPairingSuccess(_devicePairingBloc);
  }

  @override
  void dispose() {
    // 🛑 Mixin sẽ tự động cleanup subscriptions
    stopListeningForPairingSuccess();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      body: BlocProvider<DevicePairingBloc>.value(
        value: _devicePairingBloc,
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    children: [
                      SizedBox(height: 10.h),
                      _buildQrCodeSection(),
                      SizedBox(height: 20.h),
                      _buildScanningGuide(),
                      const Spacer(),
                      _buildActionButtons(context),
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final localizations = S.of(context);
    return CustomAppBar(title: localizations?.scan_qr_title ?? "", onBackPressed: () => Navigator.pop(context));
  }

  Widget _buildQrCodeSection() {
    // Nếu `base64Qr` là **nội dung QR** (chuỗi raw), dùng QrImageView
    // Nếu là **ảnh base64** (PNG/JPEG), decode ra bytes và Image.memory
    final lower = widget.base64Qr.toLowerCase();
    final looksLikeDataUrl = lower.startsWith('data:image/');
    final looksLikeImgB64 =
        !widget.base64Qr.contains('{') && !widget.base64Qr.contains('}') && widget.base64Qr.length > 300;

    Widget child;
    if (looksLikeDataUrl) {
      final b64 = widget.base64Qr.split(',').last;
      child = Image.memory(base64Decode(b64), width: 320.w, height: 320.w, fit: BoxFit.contain);
    } else if (looksLikeImgB64) {
      // đoán là ảnh base64 thuần
      child = Image.memory(base64Decode(widget.base64Qr), width: 320.w, height: 320.w, fit: BoxFit.contain);
    } else {
      // Mặc định coi như là **payload** để lib tự vẽ QR
      child = QrImageView(
        data: widget.base64Qr,
        version: QrVersions.auto,
        size: 320.0,
        backgroundColor: Colors.white,
        errorCorrectionLevel: QrErrorCorrectLevel.M,
      );
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(color: AppTheme.getSurfaceColor(context), borderRadius: BorderRadius.circular(20.r)),
      child: Center(child: child),
    );
  }

  Widget _buildScanningGuide() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppTheme.getSecondaryBackgroundColor(context).withOpacity(0.1),
        borderRadius: BorderRadius.circular(15.r),
      ),
      child: Column(
        children: [
          // Scanning Process Illustration
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Camera Icon
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: AppTheme.getIconColor(context),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(Icons.camera_alt, color: AppTheme.getSurfaceColor(context), size: 24.sp),
              ),

              // Scanning Beam
              Expanded(
                child: Container(
                  height: 4.h,
                  margin: EdgeInsets.symmetric(horizontal: 20.w),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.yellow.withOpacity(0.8),
                        Colors.yellow.withOpacity(0.4),
                        Colors.yellow.withOpacity(0.1),
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),

              // Target Line
              Container(
                width: 2.w,
                height: 40.h,
                decoration: BoxDecoration(color: Colors.grey, borderRadius: BorderRadius.circular(1.r)),
              ),

              SizedBox(width: 15.w),

              // Success Indicator
              Container(
                width: 30.w,
                height: 30.w,
                decoration: BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                child: Icon(Icons.check, color: AppTheme.getSurfaceColor(context), size: 20.sp),
              ),
            ],
          ),

          SizedBox(height: 20.h),

          // Scanning Instructions
          Text(
            S.of(context)?.align_camera_qr ?? "",
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.getTextColor(context), fontSize: 12.sp, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final localizations = S.of(context);
    return Column(
      children: [
        // Heard Beep Button - Navigate manual với QR data
        CustomBottom(
          title: localizations?.heard_beep ?? "",
          onPressed: () {
            // Dừng listening hiện tại để tránh conflict
            stopListeningForPairingSuccess();

            // Navigate to SetupCompleteScreen and remove QR screen from stack
            // Using pushReplacement to dispose this widget and prevent PairingSuccessHandler from triggering
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const SetupCompleteScreen(),
                settings: RouteSettings(arguments: {'fromBeepConfirmation': true, 'qrData': widget.base64Qr}),
              ),
            );
          },
          type: CustomButtonType.gradient,
          width: double.infinity,
          horizontal: 20.w,
          vertical: 10.h,
        ),

        SizedBox(height: 15.h),

        // Didn't Hear Button
        CustomBottom(
          title: localizations?.no_beep ?? "",
          onPressed: () {
            _showNoBeepDialog(context);
          },
          type: CustomButtonType.custom,
          width: double.infinity,
          horizontal: 20.w,
          vertical: 10.h,
        ),
      ],
    );
  }

  void _showNoBeepDialog(BuildContext context) {
    final localizations = S.of(context);
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppTheme.getBackgroundColor(context),
          title: Text(
            localizations?.no_beep_dialog_title ?? "",
            style: TextStyle(color: AppTheme.getTextColor(context), fontSize: 18.sp, fontWeight: FontWeight.w600),
          ),
          content: Text(
            localizations?.no_beep_dialog_content ?? "",
            style: TextStyle(color: AppTheme.getSecondaryTextColor(context), fontSize: 14.sp),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                localizations?.close ?? "",
                style: TextStyle(color: AppTheme.getPrimaryColor(context), fontSize: 16.sp),
              ),
            ),
          ],
        );
      },
    );
  }
}
