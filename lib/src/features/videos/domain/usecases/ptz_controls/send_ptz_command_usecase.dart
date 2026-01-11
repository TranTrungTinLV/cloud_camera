import '../../../data/services/ptz_service_impl.dart';
import '../../../presentation/bloc/ptz_controls/ptz_controls_event.dart';

/// Use case để gửi lệnh điều khiển PTZ
///
/// Lớp này chuyển đổi các lệnh từ BLoC thành các lệnh API
/// và gửi chúng đến PtzService
class SendPtzCommandUseCase {
  final PtzService _ptzService;

  SendPtzCommandUseCase(this._ptzService);

  Future<void> call(String deviceId, PtzDirection direction, PtzAction action, {int channel = 0, int speed = 5,}) async {
    String directionStr;
    switch (direction) {
      case PtzDirection.up:
        directionStr = "up";
        break;
      case PtzDirection.down:
        directionStr = "down";
        break;
      case PtzDirection.left:
        directionStr = "left";
        break;
      case PtzDirection.right:
        directionStr = "right";
        break;
      case PtzDirection.focusNear:
        directionStr = "focus_near";
        break;
      case PtzDirection.focusFar:
        directionStr = "focus_far";
        break;
      default:
        directionStr = "";
        break;
    }

    String actionStr = action == PtzAction.start ? "start" : "stop";

    if (directionStr.isNotEmpty) {
      await _ptzService.sendPtzCommand(
        deviceId,
        directionStr,
        actionStr,
        channel: channel,
        speed: speed,
        lastTime: 300,
      );
    }
  }

  /// Gửi lệnh Zoom In
  Future<void> zoomIn(String deviceId) async {
    await _ptzService.zoomIn(deviceId); // 0 = zoom in
  }

  /// Gửi lệnh Zoom Out
  Future<void> zoomOut(String deviceId) async {
    await _ptzService.zoomOut(deviceId); // 1 = zoom out
  }

  /// Dừng Zoom
  Future<void> zoomStop(String deviceId) async {
    await _ptzService.zoomStop(deviceId);
  }
}
