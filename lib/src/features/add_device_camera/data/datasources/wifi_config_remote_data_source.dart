/// -------------------------------------------------------------------------
/// 📁 wifi_config_remote_data_source.dart
///
/// ✅ Mục đích:
/// Data source giao tiếp với native platform để thực hiện UDP operations.
/// Tương tự như ShakeThread trong document iOS.
///
/// ✅ Chức năng:
/// - Gọi native platform methods
/// - Khởi tạo UDP monitoring
/// - Gửi WiFi config qua UDP
/// - Nhận UDP responses
/// -------------------------------------------------------------------------
library;

import 'dart:async';

import 'package:camera_app/src/features/add_device_camera/data/models/udp_response_model.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

abstract class WiFiConfigRemoteDataSource {
  Future<bool> configureWiFi({
    required String ssid,
    required String password,
    required String deviceId,
    required String targetIP,
    required int destPort,
    required int receivePort,
    required List<int> shakeData,
  });

  Future<void> startUdpMonitoring({
    required String targetIP,
    required int destPort,
    required int receivePort,
    required List<int> shakeData,
  });

  Future<void> stopUdpMonitoring();

  Stream<UdpResponseModel> get udpResponseStream;
  Future<int> addHomeWithName(String lat, String lon, String geoName);
  Future<String> getToken(int homeId);
  Future<String> startConfigWifi(String? ssid, String? password, String token, int timeout);
  Stream<String> listenToPairingEvents();
  Future<List<Map<String, dynamic>>> getHomeDevices(int homeId);
}

class WiFiConfigRemoteDataSourceImpl implements WiFiConfigRemoteDataSource {
  // Note: These channels are for future native platform integration
  // static const MethodChannel _channel = MethodChannel('wifi_config_channel');
  // static const EventChannel _eventChannel = EventChannel('udp_response_stream');

  StreamController<UdpResponseModel>? _responseController;
  StreamSubscription? _eventSubscription;
  static const MethodChannel _channel = MethodChannel('tuya_device_pairing');
  static const MethodChannel _channel_home = MethodChannel('tuya_home');
  @override
  Future<bool> configureWiFi({
    required String ssid,
    required String password,
    required String deviceId,
    required String targetIP,
    required int destPort,
    required int receivePort,
    required List<int> shakeData,
  }) async {
    try {
      // 🎭 Giả lập delay cho việc gửi config
      await Future.delayed(const Duration(seconds: 1));

      // Schedule the UDP response after config is sent
      if (_responseController != null && !_responseController!.isClosed) {
        Future.delayed(const Duration(seconds: 1), () {
          final fakeResponse = UdpResponseModel(
            sessionId: 'fake_session_001',
            deviceId: 'fake_device_001',
            did: 'DID_001',
            deviceName: 'Fake Camera',
            ipAddress: '192.168.1.100',
            port: 8080,
            timestamp: DateTime.now(),
            isSuccess: true,
            message: 'WiFi connected successfully (fake)',
          );
          if (!_responseController!.isClosed) {
            _responseController!.add(fakeResponse);
          }
        });
      }

      return true;
    } on PlatformException catch (e) {
      debugPrint("WiFiConfigRemoteDataSource: Platform error - ${e.message}");
      throw Exception('Platform error: ${e.message}');
    } catch (e) {
      debugPrint("WiFiConfigRemoteDataSource: Error configuring WiFi - $e");
      throw Exception('Error configuring WiFi: $e');
    }
  }

  @override
  Future<void> startUdpMonitoring({
    required String targetIP,
    required int destPort,
    required int receivePort,
    required List<int> shakeData,
  }) async {
    try {
      // Ensure controller is initialized
      _responseController ??= StreamController<UdpResponseModel>.broadcast();

      // 📝 Nếu muốn thật: mở comment dưới để nhận từ native
      // _eventSubscription = _eventChannel.receiveBroadcastStream().listen(
      //   (data) {
      //     if (data is List<int>) {
      //       final response = UdpResponseModel.fromResponseData(data);
      //       _responseController?.add(response);
      //     }
      //   },
      //   onError: (error) {
      //     final errorResponse = UdpResponseModel(
      //       sessionId: '',
      //       deviceId: '',
      //       isSuccess: false,
      //       message: 'Stream error: $error',
      //     );
      //     _responseController?.add(errorResponse);
      //   },
      // );

      // await _channel.invokeMethod('startUdpMonitoring', {
      //   'targetIP': targetIP,
      //   'destPort': destPort,
      //   'receivePort': receivePort,
      //   'shakeData': shakeData,
      // });
    } on PlatformException catch (e) {
      throw Exception('Platform error: ${e.message}');
    } catch (e) {
      throw Exception('Error starting UDP monitoring: $e');
    }
  }

  @override
  Future<void> stopUdpMonitoring() async {
    try {
      // ❌ Không gọi invokeMethod nếu không có native platform tương ứng
      // await _channel.invokeMethod('stopUdpMonitoring');

      // ✅ Chỉ cần clean up memory
      await _eventSubscription?.cancel();
      _eventSubscription = null;
      await _responseController?.close();
      _responseController = null;
    } catch (e) {
      throw Exception('Error stopping UDP monitoring: $e');
    }
  }

  @override
  Stream<UdpResponseModel> get udpResponseStream {
    // Initialize controller if it doesn't exist
    _responseController ??= StreamController<UdpResponseModel>.broadcast();
    return _responseController!.stream;
  }

  @override
  Future<int> addHomeWithName(String lat, String lon, String geoName) async {
    try {
      final homeResult = await _channel_home.invokeMethod('createHome', {
        'homeName': 'My Smart Home',
        'geoName': 'Ho Chi Minh City',
        'rooms': ['Living Room', 'Kitchen'],
        'latitude': double.parse("10.8231"),
        'longitude': double.parse("106.6297"),
      });

      final homeId = homeResult['homeId'];
      return homeId as int;
    } on PlatformException catch (e) {
      throw Exception('Failed to addHomeWithName: ${e.message}');
    }
  }

  @override
  Future<String> getToken(int homeId) async {
    final token = await _channel.invokeMethod<String>('getToken', {'homeId': homeId});

    if (token == null || token.isEmpty) throw Exception("Không nhận được token từ native");

    return token;
  }

  @override
  Future<String> startConfigWifi(String? ssid, String? password, String token, int timeout) async {
    final configWifi = await _channel.invokeMethod("generateQRCode", {
      "ssid": ssid,
      "password": password,
      "token": token,
      "timeout": timeout,
    });

    return configWifi;
  }

  @override
  Future<List<Map<String, dynamic>>> getHomeDevices(int homeId) async {
    try {
      final result = await _channel.invokeMethod('getHomeDevicesDetail', {'homeId': homeId});
      if (result is Map && result["devices"] is List) {
        return List<Map<String, dynamic>>.from(result["devices"]);
      } else {
        throw Exception("Dữ liệu trả về không hợp lệ");
      }
    } on PlatformException catch (e) {
      throw Exception("Lỗi khi gọi native: ${e.message}");
    }
  }

  StreamController<String>? _controller;

  @override
  Stream<String> listenToPairingEvents() {
    if (_controller == null || _controller!.isClosed) {
      _controller = StreamController<String>.broadcast();
      _channel.setMethodCallHandler((call) async {
        if (call.method == "devicePaired") {
          final devId = call.arguments['devId'];
          debugPrint("🔥 Flutter nhận được devicePaired: $devId");
          _controller?.add(devId);
        }
      });
    }
    return _controller!.stream;
  }
}
