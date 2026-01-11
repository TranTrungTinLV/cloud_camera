import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/ptz_controls/ptz_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/ptz_controls/ptz_controls_event.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/ptz_controls/ptz_controls_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'custom_gesture.dart';
import 'joystick_painter.dart';

/// Widget Joystick để điều khiển camera PTZ
/// Có thể dùng chung trong nhiều màn hình khác nhau
/// Widget này giúp người dùng điều khiển camera xoay các hướng và zoom
class PtzJoystickWidget extends StatefulWidget {
  /// Kích thước của joystick
  final double size;

  /// Kích thước của nút (knob)
  final double knobRadius;

  /// Callback khi có tương tác người dùng (để reset timer ẩn controls)
  final VoidCallback? onUserInteraction;

  /// Có hiển thị nút zoom hay không
  final bool showZoomControls;

  /// Màu nền của container joystick
  final Color? backgroundColor;

  /// Độ trong suốt của nền
  final double backgroundOpacity;

  /// Border radius cho container
  final double borderRadius;
  final bool isFullScreen;
  const PtzJoystickWidget({
    super.key,
    this.size = 180,
    this.knobRadius = 20,
    this.onUserInteraction,
    this.showZoomControls = false,
    this.backgroundColor,
    this.backgroundOpacity = 0.7,
    this.borderRadius = 20,
    this.isFullScreen = true,
  });

  @override
  State<PtzJoystickWidget> createState() => _PtzJoystickWidgetState();
}

class _PtzJoystickWidgetState extends State<PtzJoystickWidget> {
  /// Xử lý khi người dùng kéo nút joystick
  void _onPanUpdate(DragUpdateDetails details, Size size) {
    if (!mounted) return;

    final bloc = context.read<PtzControlsBloc>();
    final Offset center = Offset(size.width / 2, size.height / 2);
    final Offset delta = details.localPosition - center;
    final double distance = delta.distance;
    final double maxDistance = size.width / 2 - widget.knobRadius - 10;

    try {
      final Offset newPosition = distance <= maxDistance ? delta : Offset.fromDirection(delta.direction, maxDistance);
      bloc.add(UpdateKnobPositionEvent(newPosition));

      if (widget.onUserInteraction != null) {
        widget.onUserInteraction!();
      }
    } catch (e) {
      // Reset về vị trí mặc định nếu có lỗi
      bloc.add(UpdateKnobPositionEvent(Offset.zero));
    }
  }

  /// Xử lý khi người dùng thả nút joystick
  void _onPanEnd(_) {
    if (!mounted) return;

    try {
      final bloc = context.read<PtzControlsBloc>();
      bloc.add(UpdateKnobPositionEvent(Offset.zero));

      if (widget.onUserInteraction != null) {
        widget.onUserInteraction!();
      }
    } catch (e) {
      // Ignore errors on pan end
    }
  }

  /// Di chuyển camera theo hướng chỉ định khi nhấn các nút mũi tên
  /// ✅ Dùng cho onTapDown - bắt đầu di chuyển
  void _startMoveToDirection(PtzDirection direction) {
    if (!mounted) return;

    try {
      final bloc = context.read<PtzControlsBloc>();
      final size = Size(widget.size, widget.size);
      final double maxDistance = size.width / 2 - widget.knobRadius - 10;

      // Chuyển đổi hướng PTZ thành vị trí offset cho joystick
      Offset newPosition;
      switch (direction) {
        case PtzDirection.up:
          newPosition = Offset(0, -maxDistance);
          break;
        case PtzDirection.down:
          newPosition = Offset(0, maxDistance);
          break;
        case PtzDirection.left:
          newPosition = Offset(-maxDistance, 0);
          break;
        case PtzDirection.right:
          newPosition = Offset(maxDistance, 0);
          break;
        default:
          newPosition = Offset.zero;
          break;
      }

      // Cập nhật vị trí knob và gửi lệnh điều khiển
      bloc.add(UpdateKnobPositionEvent(newPosition));

      if (widget.onUserInteraction != null) {
        widget.onUserInteraction!();
      }
    } catch (e) {
      debugPrint('Error starting PTZ move: $e');
    }
  }

  /// ✅ Dùng cho onTapUp/onTapCancel - dừng di chuyển
  void _stopMove() {
    if (!mounted) return;

    try {
      final bloc = context.read<PtzControlsBloc>();
      bloc.add(UpdateKnobPositionEvent(Offset.zero));
    } catch (e) {
      debugPrint('Error stopping PTZ move: $e');
    }
  }

  /// Xử lý điều khiển zoom - bắt đầu
  void _startZoom(bool isZoomIn) {
    if (!mounted) return;

    final bloc = context.read<PtzControlsBloc>();
    final direction = isZoomIn ? PtzDirection.zoomIn : PtzDirection.zoomOut;

    // Gửi lệnh zoom start
    bloc.add(MovePtzEvent(direction: direction, action: PtzAction.start, speed: 1));

    if (widget.onUserInteraction != null) {
      widget.onUserInteraction!();
    }
  }

  /// Xử lý điều khiển zoom - dừng
  void _stopZoom(bool isZoomIn) {
    if (!mounted) return;

    final bloc = context.read<PtzControlsBloc>();
    final direction = isZoomIn ? PtzDirection.zoomIn : PtzDirection.zoomOut;

    // Gửi lệnh zoom stop
    bloc.add(MovePtzEvent(direction: direction, action: PtzAction.stop));
  }

  @override
  Widget build(BuildContext context) {
    final isdarkMode = Theme.of(context).brightness == Brightness.dark;
    // ✅ Tối ưu: Thêm RepaintBoundary để isolate repaints
    return RepaintBoundary(
      child: BlocBuilder<PtzControlsBloc, PtzControlsState>(
        buildWhen:
            (previous, current) =>
                previous.knobPosition != current.knobPosition ||
                previous.activeDirection != current.activeDirection ||
                previous.status != current.status ||
                previous.isZoomSupported != current.isZoomSupported, // ✅ Tối ưu: Thêm zoom state
        builder: (context, state) {
          // Kiểm tra các khả năng của thiết bị
          final bool showZoom = widget.showZoomControls && state.isZoomSupported;

          // Xác định các trạng thái active
          final bool isUp = state.activeDirection == PtzDirection.up;
          final bool isDown = state.activeDirection == PtzDirection.down;
          final bool isLeft = state.activeDirection == PtzDirection.left;
          final bool isRight = state.activeDirection == PtzDirection.right;

          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Main joystick
              RawGestureDetector(
                gestures: {
                  CustomPanGestureRecognizer: GestureRecognizerFactoryWithHandlers<CustomPanGestureRecognizer>(
                    () => CustomPanGestureRecognizer(),
                    (CustomPanGestureRecognizer instance) {
                      instance.onUpdate = (details) => _onPanUpdate(details, Size(widget.size, widget.size));
                      instance.onEnd = _onPanEnd;
                    },
                  ),
                },
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: widget.isFullScreen ? Colors.black.withOpacity(0.2) : Color(0xffD3D3D3)),
                    ],
                  ),
                  width: widget.size,
                  height: widget.size,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Joystick background and border
                      CustomPaint(
                        painter: JoystickBorderPainter(
                          isUp: isUp,
                          isDown: isDown,
                          isLeft: isLeft,
                          isRight: isRight,
                          baseColor:
                              (widget.isFullScreen
                                  ? Color(0xFFE8E8E8) // Xám nhạt giống ảnh
                                  : (isdarkMode ? const Color(0xFF424242) : const Color(0xFFF5F5F5))),
                          activeColor: AppTheme.lightPrimaryColor,
                        ),
                      ),

                      // Arrow buttons - sử dụng long press pattern
                      Align(
                        alignment: const FractionalOffset(0.5, 0.0),
                        child: _buildArrowButton(
                          Icons.arrow_drop_up,
                          PtzDirection.up,
                          isActive: isUp,
                          isFullScreen: widget.isFullScreen,
                        ),
                      ),
                      Align(
                        alignment: const FractionalOffset(0.5, 1.0),
                        child: _buildArrowButton(
                          Icons.arrow_drop_down,
                          PtzDirection.down,
                          isActive: isDown,
                          isFullScreen: widget.isFullScreen,
                        ),
                      ),
                      Align(
                        alignment: const FractionalOffset(0.0, 0.5),
                        child: _buildArrowButton(
                          Icons.arrow_left,
                          PtzDirection.left,
                          isActive: isLeft,
                          isFullScreen: widget.isFullScreen,
                        ),
                      ),
                      Align(
                        alignment: const FractionalOffset(1.0, 0.5),
                        child: _buildArrowButton(
                          Icons.arrow_right,
                          PtzDirection.right,
                          isActive: isRight,
                          isFullScreen: widget.isFullScreen,
                        ),
                      ),

                      // Center knob
                      Center(
                        child: Transform.translate(
                          offset: state.knobPosition,
                          child: Container(
                            width: widget.knobRadius * 4,
                            height: widget.knobRadius * 3,
                            decoration: BoxDecoration(
                              color: widget.isFullScreen ? Colors.white : AppTheme.lightBackgroundColor,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 5, spreadRadius: 1),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ); // ✅ Đóng RepaintBoundary
  }

  /// Tạo nút mũi tên - sử dụng long press pattern
  /// Nhấn giữ = di chuyển, thả = dừng
  Widget _buildArrowButton(IconData icon, PtzDirection direction, {bool isActive = false, bool isFullScreen = false}) {
    return GestureDetector(
      onTapDown: (_) => _startMoveToDirection(direction),
      onTapUp: (_) => _stopMove(),
      onTapCancel: () => _stopMove(),
      child: Icon(
        icon,
        color: isActive ? AppTheme.lightPrimaryColor : (isFullScreen ? Colors.white : Colors.white),
        size: widget.size * 0.3,
      ),
    );
  }
}
