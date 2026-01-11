import 'dart:async';

import 'package:camera_app/src/features/add_device_camera/domain/entities/ble_device.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// DataSource để tương tác với native Bluetooth APIs
/// Theo Tuya SDK specifications
class BleDeviceDataSource {
  static const MethodChannel _methodChannel = MethodChannel('tuya_bluetooth_scanner');
  static const EventChannel _eventChannel = EventChannel('tuya_device_pairing_event');
  static const EventChannel _pairingResultChannel = EventChannel('tuya_device_pairing_result');

  // ========== SCANNING ==========

  /// Bắt đầu scan thiết bị BLE
  /// Returns stream of discovered devices
  Stream<BleDevice> scanDevices({int timeout = 60000}) {
    final controller = StreamController<BleDevice>();

    _eventChannel.receiveBroadcastStream().listen(
          (event) {
        debugPrint('📡 BLE raw event: $event');
        debugPrint('📡 BLE event runtimeType: ${event.runtimeType}');

        try {
          final map = Map<String, dynamic>.from(event);
          debugPrint('🧩 BLE map parsed: $map');

          final device = BleDevice.fromMap(map);
          debugPrint('✅ BLE device parsed: $device');

          controller.add(device);
        } catch (e, s) {
          debugPrint('❌ BLE parse error: $e');
          debugPrint('$s');
        }
      },
      onError: (error) {
        debugPrint('🔥 BLE scan error: $error');
        controller.addError(error);
      },
      onDone: () {
        debugPrint('🛑 BLE scan stream done');
      },
    );

    Future.delayed(const Duration(milliseconds: 200), () async {
      debugPrint('🚀 startBleScan called');
      final result = await _methodChannel.invokeMethod(
        'startBleScan',
        {
          'timeout': timeout,
          'scanType': 1,
          'clearCache': true,
        },
      );
      debugPrint('📥 startBleScan result: $result');
    });

    return controller.stream;
  }

  /// Dừng scan
  Future<void> stopScan() async {
    await _methodChannel.invokeMethod('stopBleScan');
  }

  // ========== DEVICE INFO ==========

  /// Lấy thông tin thiết bị (tên, icon) từ cloud
  /// Gọi API getActivatorDeviceInfo của Tuya SDK
  Future<Map<String, dynamic>> getDeviceInfo({
    required String productId,
    required String uuid,
    String? mac,
  }) async {
    try {
      final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
        'getDeviceInfo',
        {
          'productId': productId,
          'uuid': uuid,
          'mac': mac,
        },
      );
      return Map<String, dynamic>.from(result ?? {});
    } on PlatformException catch (e) {
      debugPrint('Failed to get device info: ${e.message}');
      rethrow;
    }
  }

  // ========== PAIRING ==========

  /// Pairing thiết bị combo (BLE + WiFi)
  Future<void> connectDevice(Map<String, dynamic> params) async {
    debugPrint("🔗 Starting combo pairing: $params");
    await _methodChannel.invokeMethod('startPairingDeviceBluetooth', params);
  }

  /// Pairing thiết bị BLE thuần (không cần WiFi)
  Future<void> connectPureBleDevice({
    required String uuid,
    required String productId,
    String? address,
    int deviceType = 0,
    int flag = 0,
    int? homeId,
    int timeout = 60000,
  }) async {
    debugPrint("🔗 Starting pure BLE pairing: uuid=$uuid");
    await _methodChannel.invokeMethod('startPureBleActivator', {
      'uuid': uuid,
      'productId': productId,
      'address': address,
      'deviceType': deviceType,
      'flag': flag,
      'homeId': homeId,
      'timeout': timeout,
    });
  }

  /// Dừng pairing BLE thuần
  Future<void> stopPureBleActivator(String uuid) async {
    await _methodChannel.invokeMethod('stopPureBleActivator', {'uuid': uuid});
  }

  /// Dừng pairing combo
  Future<void> stopComboPairing(String uuid) async {
    await _methodChannel.invokeMethod('stopComboPairing', {'uuid': uuid});
  }

  // ========== CONNECTION MANAGEMENT ==========

  /// Kết nối đến thiết bị BLE offline
  Future<bool> connectBleDevice({
    required String devId,
    int timeout = 10000,
    bool forceConnect = false,
  }) async {
    try {
      final result = await _methodChannel.invokeMethod<bool>(
        'connectDevice',
        {
          'devId': devId,
          'timeout': timeout,
          'forceConnect': forceConnect,
        },
      );
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to connect device: ${e.message}');
      return false;
    }
  }

  /// Ngắt kết nối thiết bị BLE
  Future<bool> disconnectBleDevice(String devId) async {
    try {
      final result = await _methodChannel.invokeMethod<bool>(
        'disconnectDevice',
        {'devId': devId},
      );
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to disconnect device: ${e.message}');
      return false;
    }
  }

  /// Kiểm tra thiết bị có online qua BLE local không
  Future<bool> isBleLocalOnline(String devId) async {
    try {
      final result = await _methodChannel.invokeMethod<bool>(
        'isBleLocalOnline',
        {'devId': devId},
      );
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to check BLE local online: ${e.message}');
      return false;
    }
  }

  /// Kiểm tra thiết bị có online không (bao gồm cả cloud)
  Future<bool> isDeviceOnline(String devId) async {
    try {
      final result = await _methodChannel.invokeMethod<bool>(
        'isDeviceOnline',
        {'devId': devId},
      );
      return result ?? false;
    } on PlatformException catch (e) {
      debugPrint('Failed to check device online: ${e.message}');
      return false;
    }
  }

  // ========== PAIRING RESULT STREAM ==========

  /// Stream nhận kết quả pairing từ native
  Stream<Map<String, dynamic>> pairingResultStream() async* {
    await for (final event in _pairingResultChannel.receiveBroadcastStream()) {
      if (event is Map) {
        yield Map<String, dynamic>.from(event);
      }
    }
  }
}
