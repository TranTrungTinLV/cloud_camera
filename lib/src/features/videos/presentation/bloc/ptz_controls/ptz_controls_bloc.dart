import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/usecases/ptz_controls/get_device_capabilities_usecase.dart';
import '../../../domain/usecases/ptz_controls/send_ptz_command_usecase.dart';
import 'ptz_controls_event.dart';
import 'ptz_controls_state.dart';

/// Bloc xử lý điều khiển PTZ
///
/// Quản lý các sự kiện của người dùng và gửi các lệnh tương ứng đến camera
/// Quản lý trạng thái điều khiển PTZ và cập nhật giao diện người dùng
class PtzControlsBloc extends Bloc<PtzControlsEvent, PtzControlsState> {
  final GetDeviceCapabilitiesUseCase getDeviceCapabilities;
  final SendPtzCommandUseCase sendPtzCommand;

  /// ✅ Throttle: Thời điểm gửi lệnh PTZ cuối cùng
  DateTime? _lastPtzCommandTime;

  /// ✅ Throttle interval: Khoảng cách tối thiểu giữa các lệnh PTZ (100ms)
  static const _ptzCommandInterval = Duration(milliseconds: 100);

  /// ✅ Track hướng đã gửi cuối cùng để tránh gửi lại
  PtzDirection? _lastSentDirection;

  PtzControlsBloc({required this.getDeviceCapabilities, required this.sendPtzCommand})
    : super(PtzControlsState.initial()) {
    on<InitializePtzControlsEvent>(_onInitialize);
    on<MovePtzEvent>(_onMovePtz);
    on<UpdateKnobPositionEvent>(_onUpdateKnobPosition);
    on<ResetPtzControlsEvent>(_onReset);
    on<SetPtzSpeedEvent>(_onSetSpeed);
  }

  /// Khởi tạo điều khiển PTZ với deviceId và kênh chỉ định
  Future<void> _onInitialize(InitializePtzControlsEvent event, Emitter<PtzControlsState> emit) async {
    emit(state.copyWith(deviceId: event.deviceId, channel: event.channel, status: PtzControlStatus.loading));

    try {
      final capabilities = await getDeviceCapabilities(event.deviceId);
      emit(state.copyWith(capabilities: capabilities, status: PtzControlStatus.ready));
    } catch (e) {
      debugPrint('Error getting device capabilities: $e');
      emit(state.copyWith(status: PtzControlStatus.error, errorMessage: 'ptz_get_capabilities_error'));
    }
  }

  /// Xử lý sự kiện di chuyển camera theo hướng chỉ định
  Future<void> _onMovePtz(MovePtzEvent event, Emitter<PtzControlsState> emit) async {
    // if (!state.isPtzSupported) {
    //   emit(state.copyWith(errorMessage: 'Thiết bị không hỗ trợ điều khiển PTZ'));
    //   return;
    // }
    if (event.direction == PtzDirection.zoomIn) {
      debugPrint("🟢 GỌI ZOOM IN");
      if (event.action == PtzAction.start) {
        await sendPtzCommand.zoomIn(state.deviceId);
      } else {
        await sendPtzCommand.zoomStop(state.deviceId);
      }
    } else if (event.direction == PtzDirection.zoomOut) {
      if (event.action == PtzAction.start) {
        await sendPtzCommand.zoomOut(state.deviceId);
      } else {
        await sendPtzCommand.zoomStop(state.deviceId);
      }
    }
    if (event.action == PtzAction.start) {
      emit(state.copyWith(status: PtzControlStatus.moving, activeDirection: event.direction));
    } else {
      emit(state.copyWith(status: PtzControlStatus.ready, activeDirection: null));
    }

    try {
      await sendPtzCommand(state.deviceId, event.direction, event.action, channel: state.channel, speed: event.speed);
    } catch (e) {
      debugPrint('Error controlling PTZ: $e');
      emit(state.copyWith(status: PtzControlStatus.error, errorMessage: 'ptz_control_error'));
    }
  }

  /// Xử lý cập nhật vị trí nút điều khiển (knob) và gửi lệnh PTZ tương ứng
  Future<void> _onUpdateKnobPosition(UpdateKnobPositionEvent event, Emitter<PtzControlsState> emit) async {
    // Cập nhật vị trí knob (UI update luôn xảy ra)
    emit(state.copyWith(knobPosition: event.position));

    // Nếu là vị trí gốc (0, 0), dừng tất cả chuyển động
    if (event.position == Offset.zero) {
      _lastSentDirection = null;
      _lastPtzCommandTime = null;
      await _stopAllMotions();
      emit(state.copyWith(activeDirection: null));
      return;
    }

    // Xác định hướng di chuyển từ vị trí knob
    final PtzDirection direction = _determineDirection(event.position);

    // ✅ Throttle: Kiểm tra xem có cần gửi lệnh không
    final now = DateTime.now();
    final shouldThrottle = _lastPtzCommandTime != null &&
        now.difference(_lastPtzCommandTime!) < _ptzCommandInterval;

    // Nếu hướng giống nhau VÀ chưa đủ interval => skip (không gửi lệnh)
    if (direction == _lastSentDirection && shouldThrottle) {
      return;
    }

    // Nếu đã có hướng active và khác với hướng mới, dừng chuyển động cũ
    if (_lastSentDirection != null && _lastSentDirection != direction) {
      await _stopAllMotions();
    }

    // Gửi lệnh di chuyển mới
    _lastSentDirection = direction;
    _lastPtzCommandTime = now;
    emit(state.copyWith(activeDirection: direction));

    try {
      await sendPtzCommand(state.deviceId, direction, PtzAction.start, channel: state.channel, speed: state.speed);
    } catch (e) {
      debugPrint('Error sending PTZ command: $e');
    }
  }

  /// Xác định hướng di chuyển từ vị trí của knob
  PtzDirection _determineDirection(Offset position) {
    final double absX = position.dx.abs();
    final double absY = position.dy.abs();

    // Xác định xem nên ưu tiên chuyển động theo trục nào (x hoặc y)
    if (absX > absY * 1.5) {
      // Chủ yếu theo chiều ngang
      return position.dx > 0 ? PtzDirection.right : PtzDirection.left;
    } else if (absY > absX * 1.5) {
      // Chủ yếu theo chiều dọc
      return position.dy > 0 ? PtzDirection.down : PtzDirection.up;
    } else {
      // Chuyển động chéo - chọn trục có giá trị tuyệt đối lớn hơn
      if (absX >= absY) {
        return position.dx > 0 ? PtzDirection.right : PtzDirection.left;
      } else {
        return position.dy > 0 ? PtzDirection.down : PtzDirection.up;
      }
    }
  }

  /// Dừng tất cả chuyển động PTZ
  Future<void> _stopAllMotions() async {
    if (state.activeDirection != null || _lastSentDirection != null) {
      try {
        await sendPtzCommand(
          state.deviceId,
          PtzDirection.none,
          PtzAction.stop,
          channel: state.channel,
          speed: state.speed,
        );
      } catch (e) {
        debugPrint('Error stopping motion: $e');
      }
    }
  }

  /// Đặt lại trạng thái điều khiển PTZ
  Future<void> _onReset(ResetPtzControlsEvent event, Emitter<PtzControlsState> emit) async {
    // ✅ Reset throttle state
    _lastSentDirection = null;
    _lastPtzCommandTime = null;

    await _stopAllMotions();

    emit(
      PtzControlsState.initial().copyWith(
        deviceId: state.deviceId,
        channel: state.channel,
        capabilities: state.capabilities,
        status: PtzControlStatus.ready,
      ),
    );
  }

  /// Cập nhật tốc độ điều khiển PTZ
  void _onSetSpeed(SetPtzSpeedEvent event, Emitter<PtzControlsState> emit) {
    // Đảm bảo tốc độ nằm trong khoảng hợp lệ (1-10)
    final int validSpeed = max(1, min(10, event.speed));
    emit(state.copyWith(speed: validSpeed));
  }

  @override
  Future<void> close() async {
    await _stopAllMotions();
    return super.close();
  }
}
