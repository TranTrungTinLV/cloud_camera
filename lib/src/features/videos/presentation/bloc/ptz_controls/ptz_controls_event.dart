import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Các hướng có thể di chuyển của PTZ
///
/// Enum này định nghĩa tất cả các hướng di chuyển có thể của camera PTZ
/// bao gồm di chuyển ngang dọc, zoom và focus
enum PtzDirection { none, up, right, down, left, zoomIn, zoomOut, focusNear, focusFar }

// Các hành động PTZ
enum PtzAction { start, stop }

abstract class PtzControlsEvent extends Equatable {
  const PtzControlsEvent();

  @override
  List<Object?> get props => [];
}

/// Sự kiện khởi tạo điều khiển PTZ
///
/// Được gọi khi widget PTZ được tạo để thiết lập kết nối với thiết bị
class InitializePtzControlsEvent extends PtzControlsEvent {
  final String deviceId;
  final int channel;

  const InitializePtzControlsEvent({required this.deviceId, this.channel = 0});

  @override
  List<Object?> get props => [deviceId, channel];
}

/// Sự kiện di chuyển camera PTZ
///
/// Được gọi khi người dùng muốn di chuyển camera theo một hướng cụ thể
class MovePtzEvent extends PtzControlsEvent {
  final PtzDirection direction;
  final PtzAction action;
  final int speed;

  const MovePtzEvent({required this.direction, required this.action, this.speed = 5});

  @override
  List<Object?> get props => [direction, action, speed];
}

/// Sự kiện cập nhật vị trí nút điều khiển (knob)
///
/// Được gọi khi người dùng di chuyển nút joystick
class UpdateKnobPositionEvent extends PtzControlsEvent {
  final Offset position;

  const UpdateKnobPositionEvent(this.position);

  @override
  List<Object?> get props => [position];
}

/// Sự kiện đặt lại điều khiển PTZ
///
/// Được gọi khi cần reset trạng thái của điều khiển PTZ
class ResetPtzControlsEvent extends PtzControlsEvent {}

class SetPtzSpeedEvent extends PtzControlsEvent {
  /// Tốc độ mới (1-10)
  final int speed;

  const SetPtzSpeedEvent(this.speed);

  @override
  List<Object?> get props => [speed];
}
