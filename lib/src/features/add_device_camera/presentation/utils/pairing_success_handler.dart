import 'dart:async';
import 'dart:convert';

import 'package:camera_app/src/features/add_device_camera/presentation/bloc/device_pairing/device_pairing_bloc.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/bloc/device_pairing/device_pairing_state.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/views/device_setup_success_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// -------------------------------------------------------------------------
/// 📁 Mixin: PairingSuccessHandler
///
/// ✅ Mục đích:
/// Xử lý việc lắng nghe pairing success từ nhiều nguồn khác nhau
///
/// ✅ Chức năng chính:
/// 1. Listen DevicePairingBloc stream để nhận DevicePairingSuccess state
/// 2. Listen Native EventChannel 'tuya_pairing_events' cho success events
/// 3. Navigate đến DeviceSetupSuccessScreen khi nhận được success
/// 4. Prevent double navigation với flag _hasNavigated
/// 5. Quản lý lifecycle của subscriptions
///
/// ⚠️ Lưu ý:
/// - Sử dụng với StatefulWidget
/// - Gọi stopListeningForPairingSuccess() trong dispose()
/// - Navigate sử dụng pushAndRemoveUntil để clear stack
/// -------------------------------------------------------------------------
mixin PairingSuccessHandler<T extends StatefulWidget> on State<T> {
  static const EventChannel _pairingChannel = EventChannel('tuya_pairing_events');

  StreamSubscription? _blocSubscription;
  StreamSubscription? _nativeSubscription;
  bool _hasNavigated = false;

  /// Bắt đầu lắng nghe pairing success từ cả bloc và native events
  void startListeningForPairingSuccess(DevicePairingBloc bloc) {
    debugPrint('🎯 PairingSuccessHandler: Bắt đầu listen pairing success');

    // Reset navigation flag
    _hasNavigated = false;

    // Listen to DevicePairingBloc stream
    _listenToBlocStream(bloc);

    // Listen to Native EventChannel
    _listenToNativeEvents();
  }

  /// Dừng lắng nghe và hủy tất cả subscriptions
  void stopListeningForPairingSuccess() {
    debugPrint('🛑 PairingSuccessHandler: Dừng listen pairing success');

    _blocSubscription?.cancel();
    _blocSubscription = null;

    _nativeSubscription?.cancel();
    _nativeSubscription = null;

    _hasNavigated = false;
  }

  /// Listen DevicePairingBloc stream để nhận DevicePairingSuccess state
  void _listenToBlocStream(DevicePairingBloc bloc) {
    _blocSubscription?.cancel(); // Cancel existing subscription nếu có

    _blocSubscription = bloc.stream.listen(
      (state) {
        debugPrint('📡 PairingSuccessHandler: Nhận bloc state: ${state.runtimeType}');

        if (state is DevicePairingSuccess) {
          debugPrint('✅ Bloc Success - DeviceId: ${state.deviceId}');
          debugPrint('✅ Bloc Success - DeviceName: ${state.deviceName}');
          debugPrint('✅ Bloc Success - IconUrl: ${state.iconUrl}');

          _navigateToDeviceSetupSuccess(
            deviceId: state.deviceId,
            deviceName: state.deviceName,
            iconUrl: state.iconUrl ?? '',
            source: 'DevicePairingBloc',
          );
        } else if (state is DevicePairingFailure) {
          debugPrint('❌ Bloc Failure: ${state.errorMessage}');
        }
      },
      onError: (error) {
        debugPrint('❌ PairingSuccessHandler Bloc Error: $error');
      },
    );
  }

  /// Listen Native EventChannel cho tuya pairing events
  void _listenToNativeEvents() {
    _nativeSubscription?.cancel(); // Cancel existing subscription nếu có

    _nativeSubscription = _pairingChannel.receiveBroadcastStream().listen(
      (dynamic event) {
        debugPrint('📱 PairingSuccessHandler: Nhận native event: $event');

        try {
          if (event is Map<String, dynamic>) {
            final isSuccess = event['success'] == true;

            if (isSuccess) {
              final deviceId = event['deviceId']?.toString() ?? '';
              final deviceName = event['deviceName']?.toString() ?? '';
              final iconUrl = event['iconUrl']?.toString() ?? '';

              debugPrint('✅ Native Success - DeviceId: $deviceId');
              debugPrint('✅ Native Success - DeviceName: $deviceName');
              debugPrint('✅ Native Success - IconUrl: $iconUrl');

              _navigateToDeviceSetupSuccess(
                deviceId: deviceId,
                deviceName: deviceName,
                iconUrl: iconUrl,
                source: 'Native EventChannel',
              );
            }
          } else if (event is String) {
            // Thử parse JSON string
            final Map<String, dynamic> parsedEvent = jsonDecode(event);
            final isSuccess = parsedEvent['success'] == true;

            if (isSuccess) {
              final deviceId = parsedEvent['deviceId']?.toString() ?? '';
              final deviceName = parsedEvent['deviceName']?.toString() ?? '';
              final iconUrl = parsedEvent['iconUrl']?.toString() ?? '';

              debugPrint('✅ Native Success (JSON) - DeviceId: $deviceId');
              debugPrint('✅ Native Success (JSON) - DeviceName: $deviceName');
              debugPrint('✅ Native Success (JSON) - IconUrl: $iconUrl');

              _navigateToDeviceSetupSuccess(
                deviceId: deviceId,
                deviceName: deviceName,
                iconUrl: iconUrl,
                source: 'Native EventChannel (JSON)',
              );
            }
          }
        } catch (e) {
          debugPrint('❌ PairingSuccessHandler: Lỗi parse native event: $e');
        }
      },
      onError: (error) {
        debugPrint('❌ PairingSuccessHandler Native Error: $error');
      },
    );
  }

  /// Navigate đến DeviceSetupSuccessScreen với thông tin thiết bị
  void _navigateToDeviceSetupSuccess({
    required String deviceId,
    required String deviceName,
    required String iconUrl,
    required String source,
  }) {
    // Prevent double navigation
    if (_hasNavigated) {
      debugPrint('⚠️ PairingSuccessHandler: Đã navigate rồi, bỏ qua từ $source');
      return;
    }

    // Check if widget is still mounted
    if (!mounted) {
      debugPrint('⚠️ PairingSuccessHandler: Widget đã dispose, bỏ qua navigation từ $source');
      return;
    }

    // Check if we're already at home or device setup success screen
    final currentRoute = ModalRoute.of(context);
    if (currentRoute?.settings.name == '/bottomNavigation' ||
        currentRoute?.settings.name == '/deviceSetupSuccess') {
      debugPrint('⚠️ PairingSuccessHandler: Đã ở home/setup success, bỏ qua navigation từ $source');
      return;
    }

    // Validate required data
    if (deviceId.isEmpty) {
      debugPrint('❌ PairingSuccessHandler: DeviceId rỗng, không thể navigate');
      return;
    }

    _hasNavigated = true;

    debugPrint('🚀 PairingSuccessHandler: Navigate từ $source');
    debugPrint('   - DeviceId: $deviceId');
    debugPrint('   - DeviceName: $deviceName');
    debugPrint('   - IconUrl: $iconUrl');

    try {
      // Dừng listening trước khi navigate
      stopListeningForPairingSuccess();

      // Navigate và clear stack (xóa các màn hình QR và Setup)
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder:
              (context) => DeviceSetupSuccessScreen(
                deviceId: deviceId,
                deviceName: deviceName.isNotEmpty ? deviceName : 'New Device',
                iconUrl: iconUrl.isNotEmpty ? iconUrl : null,
              ),
        ),
        (Route<dynamic> route) {
          // Keep only the first screen (device list hoặc add device main)
          // Remove QR scanning và setup complete screens
          return route.isFirst ||
              (route.settings.name != null &&
                  !route.settings.name!.contains('qr') &&
                  !route.settings.name!.contains('setup') &&
                  !route.settings.name!.contains('Qr') &&
                  !route.settings.name!.contains('Setup'));
        },
      );

      debugPrint('✅ PairingSuccessHandler: Navigate thành công');
    } catch (e) {
      debugPrint('❌ PairingSuccessHandler: Lỗi navigate: $e');
      _hasNavigated = false; // Reset flag nếu navigate fail
    }
  }

  /// Dispose method - gọi trong dispose() của widget
  @override
  void dispose() {
    debugPrint('🧹 PairingSuccessHandler: Dispose - cleanup subscriptions');
    stopListeningForPairingSuccess();
    super.dispose();
  }
}
