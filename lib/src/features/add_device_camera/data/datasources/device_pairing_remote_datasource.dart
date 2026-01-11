import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/device_pairing_entity.dart';
import '../models/device_pairing_model.dart';
import '../models/nb_device_model.dart';
import '../models/qr_pairing_config_model.dart';

/// Datasource xử lý giao tiếp với native methods cho device pairing
abstract class DevicePairingRemoteDataSource {
  /// Lấy token từ Tuya cloud
  Future<String> getTokenFromTuyaCloud(String homeId);

  /// Xử lý dữ liệu QR code thô
  QrPairingConfigModel processQrData(String rawData);

  /// Bắt đầu quá trình pairing
  Future<bool> startPairingProcess({
    required String ssid,
    required String password,
    required String token,

    // required String url,
    int timeout = 100,
  });

  Future<void> startQrCodePairing(String url, int homeId, {int timeout = 100});

  /// Lắng nghe kết quả pairing
  Stream<DevicePairingModel> listenPairingResult();

  /// Dừng quá trình pairing
  Future<void> stopPairing();

  // NB-IoT Device Methods

  /// Parse QR code cho NB-IoT device
  Future<NBDeviceModel> parseNBDeviceQRCode(String qrContent);

  /// Bind NB-IoT device với cloud service
  Future<NBDeviceModel> bindNBDevice({required String deviceToken, required String timeZone, required int spaceId});
}

/// Implementation của DevicePairingRemoteDataSource
class DevicePairingRemoteDataSourceImpl implements DevicePairingRemoteDataSource {
  // Method & Event Channels
  static const MethodChannel _methodChannel = MethodChannel('tuya_device_pairing');
  static const EventChannel _eventChannel = EventChannel('tuya_pairing_events');

  StreamController<DevicePairingModel>? _pairingController;
  StreamSubscription? _eventSubscription;

  @override
  Future<String> getTokenFromTuyaCloud(String homeId) async {
    try {
      final result = await _methodChannel.invokeMethod('getTokenWithHomeId', {'homeId': homeId});

      if (result == null || result.isEmpty) {
        throw Exception('Token rỗng từ Tuya cloud');
      }

      return result as String;
    } catch (e) {
      throw Exception('Lỗi lấy token từ Tuya cloud: $e');
    }
  }

  @override
  QrPairingConfigModel processQrData(String rawData) {
    return QrPairingConfigModel.fromRawData(rawData);
  }

  @override
  Future<bool> startPairingProcess({
    required String ssid,
    required String password,
    required String token,
    // required String url,
    int timeout = 100,
  }) async {
    try {
      final result = await _methodChannel.invokeMethod('startPairingQRCode', {
        'ssid': ssid,
        'password': password,
        'token': token,
        'timeout': timeout,
        // 'url': url,
      });

      return result == true;
    } catch (e) {
      throw Exception('Lỗi start pairing: $e');
    }
  }

  @override
  Stream<DevicePairingModel> listenPairingResult() {
    // Đóng stream cũ nếu có
    _closePairingStream();

    _pairingController = StreamController<DevicePairingModel>.broadcast();

    // Lắng nghe từ EventChannel
    _eventSubscription = _eventChannel.receiveBroadcastStream().listen(
      (data) {
        // 🔍 DEBUG: In ra dữ liệu thô nhận được từ native
        debugPrint('📡 Received pairing result RAW: $data');

        if (data is Map) {
          final result = Map<String, dynamic>.from(data);
          // 🛑 Bỏ qua các event không liên quan đến pairing
          final eventType = result['event'] as String?;
          if (eventType == 'home_added') {
            debugPrint('ℹ️ Bỏ qua event không liên quan: $eventType');
            return;
          }
          try {
            final pairingModel = DevicePairingModel.fromNativeResult(result);
            // In ra dữ liệu đã chuyển đổi
            debugPrint('📡 Converted pairing result: $pairingModel');
            _pairingController?.add(pairingModel);
          } catch (e) {
            // Fallback: tạo error model
            debugPrint('⚠️ Lỗi $e');
          }
        } else {
          // 🔍 DEBUG: Data không phải Map
          debugPrint('⚠️ Data không phải Map: $data');
        }
      },
      onError: (error) {
        debugPrint('❌ EventChannel error: $error');

        final errorModel = DevicePairingModel(
          deviceId: '',
          deviceName: '',
          ssid: '',
          password: '',
          token: '',
          status: PairingStatus.failed,
          errorMessage: 'Lỗi kết nối: $error',
        );
        _pairingController?.add(errorModel);
      },
    );

    print('✅ EventChannel listener đã được setup');
    return _pairingController!.stream;
  }

  @override
  Future<void> stopPairing() async {
    try {
      await _methodChannel.invokeMethod('stopPairing');
      _closePairingStream();
    } catch (e) {
      throw Exception('Lỗi stop pairing: $e');
    }
  }

  @override
  Future<void> startQrCodePairing(String url, int homeId, {int timeout = 100}) async {
    try {
      await MethodChannel(
        "tuya_home",
      ).invokeMethod('startQrCodePairing', {'url': url, 'homeId': homeId, 'timeout': timeout});
    } catch (e) {
      throw Exception('Lỗi khi gọi startQrCodePairing: $e');
    }
  }

  /// Đóng stream và subscription
  void _closePairingStream() {
    _eventSubscription?.cancel();
    _eventSubscription = null;

    _pairingController?.close();
    _pairingController = null;
  }

  /// Dispose method để clean up resources
  void dispose() {
    _closePairingStream();
  }

  @override
  Future<NBDeviceModel> parseNBDeviceQRCode(String qrContent) async {
    try {
      final result = await _methodChannel.invokeMethod('parseNBDeviceQRCode', {'qrContent': qrContent});

      if (result == null) {
        throw Exception('Không thể parse QR code cho NB-IoT device');
      }

      // Convert result to Map<String, dynamic>
      final qrData = Map<String, dynamic>.from(result);
      debugPrint("qrData::::::: $qrData");
      return NBDeviceModel.fromQRParseResult(qrData);
    } catch (e) {
      debugPrint("Lỗi iiiii qrData::::::: $e");
      throw Exception('Lỗi parse NB-IoT QR code: $e');
    }
  }

  @override
  Future<NBDeviceModel> bindNBDevice({
    required String deviceToken,
    required String timeZone,
    required int spaceId,
  }) async {
    try {
      final result = await _methodChannel.invokeMethod('bindNBDevice', {
        'deviceToken': deviceToken,
        'timeZone': timeZone,
        'spaceId': spaceId,
      });

      if (result == null) {
        throw Exception('Không thể bind NB-IoT device');
      }

      // Convert result to Map<String, dynamic>
      final bindData = Map<String, dynamic>.from(result);
      return NBDeviceModel.fromBindingResult(bindData);
    } catch (e) {
      throw Exception('Lỗi bind NB-IoT device: $e');
    }
  }
}
