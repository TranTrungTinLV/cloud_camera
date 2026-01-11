import 'package:camera_app/src/features/videos/data/models/device_capabilities.dart';

abstract class PtzControlRepository {
  Future<DeviceCapabilities> getDeviceCapabilities(String deviceId);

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
