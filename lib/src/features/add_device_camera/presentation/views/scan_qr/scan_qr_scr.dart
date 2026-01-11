import 'dart:async';
import 'dart:io';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/add_device_camera/data/datasources/device_sharing.dart';
import 'package:camera_app/src/features/add_device_camera/data/datasources/qr_device_pairing_service.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/views/setup_complete_view.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/views/webView.dart';
import 'package:camera_app/src/features/home/presentation/widgets/barcodeScan.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/widgets/bottom/IconButomCustom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart' as mlkit;
import 'package:image_picker/image_picker.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class QRCodeResult {
  final String code;
  QRCodeResult(this.code);
}

class QRCodeScannerScreen extends StatefulWidget {
  const QRCodeScannerScreen({super.key, this.callBack});
  final VoidCallback? callBack;

  @override
  State<QRCodeScannerScreen> createState() => _QRCodeScannerScreenState();
}

class _QRCodeScannerScreenState extends State<QRCodeScannerScreen> {
  QRCodeResult? result;
  QRViewController? controller;
  final ImagePicker _picker = ImagePicker();
  final mlkit.BarcodeScanner _barcodeScanner = mlkit.BarcodeScanner();
  StreamSubscription? _scanSub;
  final GlobalKey _qrKey = GlobalKey(debugLabel: 'QR');
  bool _isPairingInProgress = false;

  @override
  void reassemble() {
    super.reassemble();
    if (Platform.isAndroid) {
      // controller?.pauseCamera();
      Future.delayed(const Duration(milliseconds: 50), () {
        controller?.resumeCamera();
      });
    }
  }

  Future<bool?> showRechargeDialog() {
    final localization = S.of(context);
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => AlertDialog(
            title: Text(localization!.recharge_qr_detected),
            content: Text(localization.confirm_navigate_recharge),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: Text(localization.no)),
              TextButton(onPressed: () => Navigator.pop(context, true), child: Text(localization.yes)),
            ],
          ),
    );
  }

  /// ⭐ MAIN HANDLER — Pair Tuya QR Device
  Future<void> _handleQrPairing(String code) async {
    final localization = S.of(context);
    debugPrint("Gọi handleQrPairing $code");
    final homeId = await context.read<TuyaCameraBloc>().getCurrentHomeIdUseCase();
    if (homeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(localization!.home_id_not_found)));
      return;
    }
    _isPairingInProgress = true;

    // 👉 Navigate sang WaitConnect trước
    // 👉 Navigate trực tiếp sang SetupCompleteScreen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SetupCompleteScreen(),
        settings: RouteSettings(arguments: {'fromBeepConfirmation': true, 'qrData': code}),
      ),
    ).then((_) {
      _isPairingInProgress = false;
      controller?.resumeCamera();
    });

    // ⬅️ Khi quay về
    setState(() {
      result = null; // 🔥 Cho phép scan lại
    });
    controller?.resumeCamera(); // 👈 FIX CHÍNH
    // 👉 Gửi request qua native để bắt đầu pairing
    QrDevicePairingService.startQrDevicePairing(qrUrl: code, homeId: homeId);
  }

  /// ⭐ QR from Camera
  void _onCodeDetected(String? code) async {
    if (code == null || code.isEmpty) return;
    if (result != null || _isPairingInProgress) return;
    debugPrint("➡️ QR Detect: $code");
    // ⭐ CHECK RECHARGE QR
    if (code.contains("imei=")) {


      // if (goRecharge == true) {
        debugPrint("➡️ Opening recharge URL in browser: $code");

        controller?.pauseCamera();

        final uri = Uri.parse(code);
        Navigator.push(context, MaterialPageRoute(builder: (_) => CheckImeiScreen(mainUrl: uri.toString())));
        // Sau khi mở browser -> resume nếu user quay lại app
        controller?.resumeCamera();
        return; // ⛔ KHÔNG chạy pairing
      // } else {
      //   debugPrint("➡️ User chọn KHÔNG — quay lại quét tiếp");
      //   controller?.resumeCamera();
      //   return;
      // }
    } else if (code.length < 9) {
      await _handleShareCode(code);
      return;
    }

    // ⭐ KHÔNG PHẢI IMEI → chạy pairing như cũ
    result = QRCodeResult(code);

    await _handleQrPairing(code);

    controller?.resumeCamera();
  }

  Future<void> _handleShareCode(String code) async {
    final localization = S.of(context);
    // Check link valid
    final valid = await DeviceShareServiceRemoteDataSource.checkLink(code);
    if (!valid) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(localization!.invalid_share_link)));
      controller?.resumeCamera();
      return;
    }

    // Parse link để lấy info (tên thiết bị, deviceId,...)
    final info = await DeviceShareServiceRemoteDataSource.parseLink(code);

    // 👉 Show dialog confirm
    final accept = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => AlertDialog(
            title: Text(localization!.confirm_device_receipt),
            content: Text(
              "${localization.confirm_add_device_short} '${info["resName"] ?? localization.it}' ${localization.into_account}",
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: Text(localization.yes)),
              TextButton(onPressed: () => Navigator.pop(context, true), child: Text(localization.agree)),
            ],
          ),
    );

    // Người dùng chọn "Không"
    if (accept != true) {
      controller?.resumeCamera();
      return;
    }

    // 👉 Accept share
    final ok = await DeviceShareServiceRemoteDataSource.acceptShare(code);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${S.of(context)!.device_received_success}!")));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          // Navigate to home and remove all routes related to add_device flow
          Navigator.pushNamedAndRemoveUntil(context, '/bottomNavigation', (route) {
            // Keep only the bottomNavigation route, remove everything else
            return route.settings.name == '/bottomNavigation';
          });
        }
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.of(context)!.share_code_has_expired)));
      controller?.resumeCamera();
    }
  }

  /// ⭐ QR from Gallery
  Future<void> scanImageFromGallery(String? errorText) async {
    final localization = S.of(context);
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      final inputImage = mlkit.InputImage.fromFilePath(image.path);
      final barcodes = await _barcodeScanner.processImage(inputImage);

      if (barcodes.isNotEmpty) {
        final qr = barcodes.first.rawValue ?? '';
        if (qr.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(localization!.cannot_read_qr)));
          return;
        }

        // 🔥 QUAN TRỌNG: Không pair ở đây
        // Chỉ gọi chung logic như camera
        controller?.pauseCamera();
        _onCodeDetected(qr);
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorText ?? localization!.qr_code_not_found_in_image)));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorText ?? localization!.error_on_scan_image)));
    }
  }

  Future<void> toggleFlash() async {
    await controller?.toggleFlash();
  }

  @override
  Widget build(BuildContext context) {
    final localization = S.of(context);

    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          GestureDetector(
            child: const Icon(Icons.close, size: 32, color: AppTheme.lightSurfaceColor),
            onTap: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                flex: 4,
                child: BarcodeView(
                  key: _qrKey,
                  onQRViewCreated: (ctrl) {
                    controller = ctrl;
                    _scanSub = controller?.scannedDataStream.listen((scanData) {
                      final code = scanData.code;
                      if (code != null && code.isNotEmpty) {
                        controller?.pauseCamera();
                        _onCodeDetected(code);
                      }
                    });
                  },
                ),
              ),

              Expanded(
                child: Column(
                  children: [
                    SizedBox(
                      width: 350.w,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          IconButomCustom(icon: Icons.flashlight_on_rounded, size: 50.sp, onTap: toggleFlash),
                          IconButomCustom(
                            icon: Icons.photo_library,
                            size: 50.sp,
                            onTap: () => scanImageFromGallery(localization?.scan_qr_error),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _scanSub?.cancel();
    controller?.dispose();
    _barcodeScanner.close();
    super.dispose();
  }
}
