import 'package:camera_app/src/features/videos/data/datasources/ptz_control_remote_datasource.dart';
import 'package:camera_app/src/features/videos/data/models/device_capabilities.dart';
import 'package:flutter/foundation.dart';

/// Interface cho PTZ Service
///
/// Định nghĩa các phương thức để tương tác với camera PTZ
abstract class PtzService {
  /// Lấy thông tin khả năng của thiết bị
  ///
  /// [deviceId] là ID duy nhất của thiết bị camera
  /// Trả về đối tượng [DeviceCapabilities] chứa thông tin về khả năng của thiết bị
  Future<DeviceCapabilities?> getDeviceCapabilities(String deviceId);

  /// Gửi lệnh PTZ tới thiết bị
  ///
  /// [deviceId] là ID duy nhất của thiết bị camera
  /// [direction] là hướng di chuyển (up, down, left, right, zoomin, zoomout, ...)
  /// [action] là hành động (start, stop)
  /// [channel] là kênh của camera (mặc định là 0)
  /// [speed] là tốc độ di chuyển (1-10, mặc định là 5)
  /// [lastTime] là thời gian duy trì lệnh (ms, 0 = không giới hạn)
  Future<void> sendPtzCommand(
    String deviceId,
    String direction,
    String action, {
    int channel = 0,
    int speed = 5,
    int lastTime = 0,
  });

  Future<void> zoomIn(String deviceId);

  Future<void> zoomOut(String deviceId);

  Future<void> zoomStop(String deviceId);
}

/// Triển khai thực tế của PTZ Service
///
/// Lớp này giao tiếp với EchoP2P API để điều khiển camera PTZ
class PtzServiceImpl implements PtzService {
  final EchoP2PClient _echoP2PClient;

  PtzServiceImpl({EchoP2PClient? echoP2PClient}) : _echoP2PClient = echoP2PClient ?? EchoP2PClient();

  @override
  Future<DeviceCapabilities?> getDeviceCapabilities(String deviceId) async {
    try {
      // Gọi Echo P2P API để lấy thông tin thiết bị
      final response = await _echoP2PClient.getDeviceCapabilities(deviceId);
      return DeviceCapabilities.fromJson(response);
    } catch (e) {
      debugPrint('Lỗi khi lấy thông tin thiết bị: $e');
      // Mặc định nếu có lỗi, trả về không có khả năng PTZ
      return DeviceCapabilities();
    }
  }

  @override
  Future<void> sendPtzCommand(
    String deviceId,
    String direction,
    String action, {
    int channel = 0,
    int speed = 5,
    int lastTime = 0,
  }) async {
    try {
      await _echoP2PClient.sendNormalPTZ(deviceId, speed, lastTime, channel, direction, action);
    } catch (e) {
      debugPrint('Lỗi khi gửi lệnh PTZ: $e');
      throw Exception('Không thể gửi lệnh PTZ: $e');
    }
  }

  @override
  Future<void> zoomIn(String deviceId) async {
    // TODO: implement zoomIn
    await _echoP2PClient.zoomIn(deviceId);
  }

  @override
  Future<void> zoomOut(String deviceId) async {
    // TODO: implement zoomOut
    await _echoP2PClient.zoomOut(deviceId);
  }

  @override
  Future<void> zoomStop(String deviceId) async {
    // TODO: implement zoomStop
    await _echoP2PClient.zoomStop(deviceId);
  }
}

class EchoP2PClient {
  final PtzControlRemoteDataSource _ptzRemote;
  EchoP2PClient({PtzControlRemoteDataSource? ptzRemote}) : _ptzRemote = ptzRemote ?? PtzControlRemoteDataSourceImpl();

  Future<void> sendNormalPTZ(
    String deviceId,
    int speed,
    int lastTime,
    int channel,
    String direction,
    String action,
  ) async {
    debugPrint('Echo P2P PTZ: $deviceId, $direction, $action, speed: $speed, channel: $channel');
    await _ptzRemote.sendPtzCommand(deviceId, direction, action);
    return;
  }

  Future<void> zoomIn(String deviceId) async {
    await _ptzRemote.zoomIn(deviceId);
  }

  Future<void> zoomOut(String deviceId) async {
    await _ptzRemote.zoomOut(deviceId);
  }

  Future<void> zoomStop(String deviceId) async {
    await _ptzRemote.zoomStop(deviceId);
  }

  /// Lấy thông tin khả năng của thiết bị
  ///
  /// [deviceId] là ID duy nhất của thiết bị camera
  /// Trả về một Map chứa thông tin về khả năng của thiết bị theo chuẩn API
  Future<Map<String, dynamic>> getDeviceCapabilities(String deviceId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return {
      'FunctionList': {'Motor': true, 'ShakingHead': false},
      'FunctionListAboutChannel': {
        'ChannelList': {
          'Channel': {'PTZ_Advance_Cruise': true, 'PTZ_Advance_Watch': false},
        },
      },
    };
  }
}
