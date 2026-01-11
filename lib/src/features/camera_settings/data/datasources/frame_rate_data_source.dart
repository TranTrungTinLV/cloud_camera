import 'package:camera_app/src/features/camera_settings/domain/entities/device_cap_entity.dart';
import 'package:camera_app/src/features/camera_settings/domain/entities/frame_config_entity.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class FrameRateRemoteDataSource {
  double? _lastSetFps;

  Future<void> setFrameRate(FrameRateConfig config) async {
    //     final command = '''
    // PUT /Streaming/Channel/${config.channel}/Video\r\n\r\n
    // <Video>
    //     <FrameRate>${config.frameRate}</FrameRate>
    // </Video>
    // ''';
    // await MethodChannel('frame_rate').invokeMethod('sendCommand', {'deviceId': config.deviceId, 'cmd': command});
    await Future.delayed(Duration(milliseconds: 300));
    _lastSetFps = config.frameRate;
    // await Future.delayed(Duration(seconds: 100)); // Giả lập delay xử lý
    debugPrint(
      "🚀 FrameRate giả được set: ${config.frameRate}fps cho device ${config.deviceId} - channel ${config.channel}",
    );
  }

  Future<double> getCurrentFrameRate(String deviceId, int channel) async {
    return _lastSetFps ?? 0.5; // hoặc return config.frameRate.round(); nếu bạn lưu lại state
  }

  int parseFrameRateFromXml(String xml) {
    final regex = RegExp(r'<FrameRate>(\d+)</FrameRate>');
    final match = regex.firstMatch(xml);
    if (match != null) {
      return int.parse(match.group(1)!);
    }
    throw Exception("Cannot parse frame rate");
  }

  Future<DeviceCapEntity> getDeviceCapabilities(String deviceId) async {
    final xml = await MethodChannel(
      'get_cap',
    ).invokeMethod('cmd902', {'deviceId': deviceId, 'cmd': 'GET /System/DeviceCap'});

    final support = xml.contains('<FrameRate>true</FrameRate>');
    final maxMatch = RegExp(r'<MaxFrameRate>(\d+)</MaxFrameRate>').firstMatch(xml);
    final max = maxMatch != null ? int.parse(maxMatch.group(1)!) : 30;

    return DeviceCapEntity(supportFrameRate: support, maxFrameRate: max);
  }
}
