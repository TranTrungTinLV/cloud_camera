import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/config/injection_container.dart';
import 'package:camera_app/src/routes/app_routes.dart';
import 'package:camera_app/src/widgets/appBar/custom_appbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../bloc/device_pairing/device_pairing_bloc.dart';
import '../bloc/device_pairing/device_pairing_event.dart';
import '../bloc/device_pairing/device_pairing_state.dart';

class QrCodeNetworkAddDevice extends StatefulWidget {
  const QrCodeNetworkAddDevice({super.key});

  @override
  State<QrCodeNetworkAddDevice> createState() => _QrCodeNetworkAddDeviceState();
}

class _QrCodeNetworkAddDeviceState extends State<QrCodeNetworkAddDevice> {
  late DevicePairingBloc _devicePairingBloc;

  @override
  void initState() {
    super.initState();
    _devicePairingBloc = sl<DevicePairingBloc>();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Lấy QR data từ route arguments
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final qrData = args?["base64Qr"] as String?;

    if (qrData != null) {
      // Tự động xử lý QR data khi widget được khởi tạo
      _devicePairingBloc.add(ProcessQrDataEvent(rawQrData: qrData));
    }
  }

  @override
  void dispose() {
    _devicePairingBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context)!;
    return Scaffold(
      // 📱 App Bar
      appBar: CustomAppBar(
        onBackPressed: () {
          _devicePairingBloc.add(const StopPairingEvent());
          Navigator.pop(context);
        },
        title: localizations.scan_to_connect_device,
      ),

      // 📱 Nội dung chính
      body: BlocProvider<DevicePairingBloc>.value(
        value: _devicePairingBloc,
        child: BlocListener<DevicePairingBloc, DevicePairingState>(
          listener: (context, state) {
            if (state is DevicePairingSuccess) {
              _navigateToSetupComplete(context, state);
            } else if (state is DevicePairingFailure) {
              debugPrint('❌ Nhận được failure: ${state.errorMessage}');
            }
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 🔍 DEBUG STATE
                BlocBuilder<DevicePairingBloc, DevicePairingState>(
                  builder: (context, state) {
                    return Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
                    );
                  },
                ),

                SizedBox(height: 20.h),

                // 📱 QR Code
                _buildQRCodeWidget(context),

                SizedBox(height: 20.h),

                // 📊 Trạng thái pairing
                _buildPairingStatusWidget(localizations),

                SizedBox(height: 20.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Xây dựng QR Code widget
  Widget _buildQRCodeWidget(BuildContext context) {
    final localization = S.of(context);
    return BlocBuilder<DevicePairingBloc, DevicePairingState>(
      bloc: _devicePairingBloc,
      builder: (context, state) {
        debugPrint("stateQR $state");
        if (state is QrDataProcessed || state is DevicePairingInProgress) {
          final qrConfig = state is QrDataProcessed ? state.qrConfig : (state as DevicePairingInProgress).qrConfig;

          if (qrConfig.qrCodeData != null) {
            // ✅ Tạo QR Code từ string data
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.3),
                    spreadRadius: 2,
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: QrImageView(
                data: qrConfig.qrCodeData!,
                version: QrVersions.auto,
                size: 280.0,
                backgroundColor: Colors.white,
                errorCorrectionLevel: QrErrorCorrectLevel.M,
              ),
            );
          }
        }

        // 🔄 Loading hoặc error state
        return Container(
          width: 280,
          height: 280,
          decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12)),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [CircularProgressIndicator(), SizedBox(height: 16), Text(localization!.generating_qr_code)],
            ),
          ),
        );
      },
    );
  }

  /// Widget hiển thị trạng thái pairing
  Widget _buildPairingStatusWidget(S localizations) {
    return BlocBuilder<DevicePairingBloc, DevicePairingState>(
      bloc: _devicePairingBloc,
      builder: (context, state) {
        if (state is DevicePairingInProgress) {
          return Card(
            elevation: 2,
            color: Colors.blue,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          localizations.wifi_connecting,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          localizations.waiting_for_device,
                          style: const TextStyle(fontSize: 14, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        } else if (state is DevicePairingFailure) {
          return Card(
            elevation: 2,
            color: Colors.red,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const Icon(Icons.error, color: Colors.white, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          localizations.connect_failed,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        } else if (state is QrDataProcessError) {
          return Card(
            elevation: 2,
            color: Colors.red,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const Icon(Icons.error, color: Colors.white, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          localizations.qr_code_error,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  /// Xây dựng card thông tin cấu hình

  /// Xây dựng row thông tin
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 80, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500))),
          Expanded(child: Text(value, style: const TextStyle(color: Colors.grey))),
        ],
      ),
    );
  }


  /// Navigate đến Setup Complete Screen
  void _navigateToSetupComplete(BuildContext context, DevicePairingSuccess state) {
    try {
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.setupComplete,
        arguments: {'deviceId': state.deviceId, 'deviceName': state.deviceName, 'iconUrl': state.iconUrl},
      );
    } catch (e) {
      debugPrint('❌ Lỗi khi điều hướng đến Setup Complete: $e');
    }
  }
}
