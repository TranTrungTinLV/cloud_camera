import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../../../data/models/device_capabilities.dart';
import 'ptz_controls_event.dart';

/// Trạng thái của điều khiển PTZ
///
/// Enum này định nghĩa các trạng thái có thể có của điều khiển PTZ
enum PtzControlStatus {
  initial, // Trạng thái ban đầu
  loading, // Đang tải thông tin thiết bị
  ready, // Sẵn sàng điều khiển
  moving, // Đang di chuyển
  error, // Có lỗi xảy ra
}

/// Lớp lưu trữ trạng thái của điều khiển PTZ
///
/// Chứa tất cả thông tin về trạng thái hiện tại của điều khiển PTZ
/// bao gồm thông tin thiết bị, hướng di chuyển, vị trí nút điều khiển, và lỗi
class PtzControlsState extends Equatable {
  final String deviceId;
  final int channel;
  final PtzControlStatus status;
  final DeviceCapabilities? capabilities;
  final PtzDirection? activeDirection;
  final Offset knobPosition;
  final int speed;
  final String? errorMessage;

  const PtzControlsState({
    this.deviceId = '',
    this.channel = 0,
    this.status = PtzControlStatus.initial,
    this.capabilities,
    this.activeDirection,
    this.knobPosition = Offset.zero,
    this.speed = 5,
    this.errorMessage,
  });

  /// Tạo một bản sao của trạng thái với một số thuộc tính được thay đổi
  PtzControlsState copyWith({
    String? deviceId,
    int? channel,
    PtzControlStatus? status,
    DeviceCapabilities? capabilities,
    PtzDirection? activeDirection,
    Offset? knobPosition,
    int? speed,
    String? errorMessage,
  }) {
    return PtzControlsState(
      deviceId: deviceId ?? this.deviceId,
      channel: channel ?? this.channel,
      status: status ?? this.status,
      capabilities: capabilities ?? this.capabilities,
      activeDirection: activeDirection,
      knobPosition: knobPosition ?? this.knobPosition,
      speed: speed ?? this.speed,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    deviceId,
    channel,
    status,
    capabilities,
    activeDirection,
    knobPosition,
    speed,
    errorMessage,
  ];

  /// Kiểm tra xem thiết bị có hỗ trợ PTZ không
  bool get isPtzSupported {
    return capabilities?.hasPTZ == true || capabilities?.hasMotor == true;
  }

  /// Kiểm tra xem thiết bị có hỗ trợ zoom không
  bool get isZoomSupported {
    return capabilities != null && !(capabilities!.hasShakingHead);
  }

  /// Kiểm tra xem thiết bị có hỗ trợ focus không
  bool get isFocusSupported {
    return capabilities != null && !(capabilities!.hasShakingHead);
  }

  /// Tạo trạng thái ban đầu
  factory PtzControlsState.initial() => const PtzControlsState();
}
