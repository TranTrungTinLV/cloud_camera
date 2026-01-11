/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/videos/presentation/widgets/controls/fullscreen_controls_container_widget.dart
///
/// ✅ Mục đích:
/// Widget container chứa tất cả các điều khiển cho chế độ xem toàn màn hình.
/// Tích hợp các bloc để quản lý trạng thái và điều khiển camera.
///
/// ✅ Chức năng chính:
/// - Hiển thị thanh điều khiển với các nút chức năng:
///   + Bật/tắt âm thanh
///   + Chuyển đổi chất lượng video (SD/HD)
///   + Chụp ảnh màn hình
///   + Quay video
///   + Bật/tắt micro
///   + Điều khiển PTZ
///   + Quản lý preset PTZ
/// - Tích hợp với các bloc:
///   + VideoBloc: Quản lý trạng thái video và chất lượng
///   + PtzControlsBloc: Điều khiển chuyển động PTZ
///   + PTZPresetBloc: Quản lý các preset position
/// - Tự động ẩn controls sau một thời gian không tương tác
/// - Hỗ trợ chế độ dev mode với các tính năng bổ sung
///
/// ⚠️ Chú ý:
/// - Widget này phải được bọc trong BlocProvider cho PtzControlsBloc, PTZPresetBloc và VideoBloc
/// - Xử lý các trường hợp thiết bị không hỗ trợ PTZ
/// - Kiểm tra null safety cho các state từ bloc
/// -------------------------------------------------------------------------
library;

import 'dart:async';

import 'package:camera_app/src/features/videos/presentation/bloc/ptz_controls/ptz_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/ptz_controls/ptz_controls_state.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_event.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_state.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/controls/control_icon_widget.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/controls/ptz/ptz_joystick_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FullscreenControlsContainerWidget extends StatefulWidget {
  final bool isPlaying;
  final bool isMuted;
  final bool isRecording;
  final bool isMicOn;
  final VoidCallback onPlayPauseToggle;
  final VoidCallback onMuteToggle;
  final VoidCallback onScreenshot;
  final VoidCallback onVideoRecord;
  final VoidCallback onExitFullscreen;
  final VoidCallback startHideControlsTimer;
  final VoidCallback onMicToggle;
  final String deviceId;
  final int channel;
  // Callback to open resolution selector overlay in parent
  final VoidCallback? onShowResolutionSelector;

  const FullscreenControlsContainerWidget({
    super.key,
    required this.isPlaying,
    required this.isMuted,
    required this.onPlayPauseToggle,
    required this.onMuteToggle,
    required this.onScreenshot,
    required this.isRecording,
    required this.isMicOn,
    required this.onVideoRecord,
    required this.onExitFullscreen,
    required this.startHideControlsTimer,
    required this.onMicToggle,
    required this.deviceId,
    this.channel = 0,
    this.onShowResolutionSelector,
  });

  @override
  State<FullscreenControlsContainerWidget> createState() => _FullscreenControlsContainerWidgetState();
}

class _FullscreenControlsContainerWidgetState extends State<FullscreenControlsContainerWidget> {
  bool showPtzControls = false;
  Offset knobPosition = Offset.zero;
  final double knobRadius = 20.r;
  Timer? _ptzHideTimer;

  @override
  void initState() {
    super.initState();
  }

  void _togglePtzControls() {
    setState(() => showPtzControls = !showPtzControls);
    // _startPtzHideTimer();
    widget.startHideControlsTimer();
  }

  // void _startPtzHideTimer() {
  //   _ptzHideTimer?.cancel();
  //   _ptzHideTimer = Timer(const Duration(seconds: 5), () {
  //     if (mounted) {
  //       setState(() => showPtzControls = false);
  //     }
  //   });
  // }

  // void _onPanUpdate(DragUpdateDetails details, Size size) {
  //   final Offset center = Offset(size.width / 2, size.height / 2);
  //   final Offset delta = details.localPosition - center;
  //   final double distance = delta.distance;
  //   final double maxDistance = size.width / 2 - knobRadius - 10;

  //   if (distance <= maxDistance) {
  //     setState(() => knobPosition = delta);
  //   } else {
  //     final limited = Offset.fromDirection(delta.direction, maxDistance);
  //     setState(() => knobPosition = limited);
  //   }
  // }

  // void _onPanEnd(_) {
  //   setState(() => knobPosition = Offset.zero);
  // }

  void moveKnobToDirection(Offset direction, Size size) {
    final double maxDistance = size.width / 2 - knobRadius - 10;
    final Offset limited = Offset.fromDirection(direction.direction, maxDistance);
    setState(() {
      knobPosition = limited;
    });

    Future.delayed(const Duration(milliseconds: 200), () {
      setState(() => knobPosition = Offset.zero);
    });
  }

  void _showResolutionPicker() async {
    // Delegate to parent to show overlay
    widget.onShowResolutionSelector?.call();
  }

  @override
  void dispose() {
    _ptzHideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return SizedBox(
      width: screenSize.width,
      height: screenSize.height,
      child: Stack(
        children: [
          // Bottom Control Bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 80.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black54],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  BlocBuilder<VideoControlsBloc, VideoControlsState>(
                    builder: (context, state) {
                      return ControlIconWidget(
                        icon: state.isVoiceEnabled ? Icons.volume_up : Icons.volume_off,
                        isActive: state.isVoiceEnabled,
                        onTap: () {
                          widget.onMuteToggle();

                          context.read<VideoControlsBloc>().add(
                            ToggleVoiceEvent(widget.deviceId, !state.isVoiceEnabled),
                          );

                          widget.startHideControlsTimer();
                        },
                        startHideControlsTimer: widget.startHideControlsTimer,
                      );
                    },
                  ),
                  SizedBox(width: 12.w),
                  BlocBuilder<VideoControlsBloc, VideoControlsState>(
                    builder: (context, state) {
                      return ControlIconWidget(
                        icon: Icons.hd,
                        isActive: false,
                        onTap: _showResolutionPicker,
                        startHideControlsTimer: widget.startHideControlsTimer,
                      );
                    },
                  ),
                  SizedBox(width: 12.w),
                  BlocBuilder<VideoControlsBloc, VideoControlsState>(
                    builder: (context, state) {
                      return ControlIconWidget(
                        icon: Icons.camera_alt,
                        isActive: false,
                        onTap: () {
                          context.read<VideoControlsBloc>().add(
                            TakeScreenshotEvent(widget.deviceId, widget.channel, false),
                          );
                          widget.onScreenshot();
                        },
                        startHideControlsTimer: widget.startHideControlsTimer,
                      );
                    },
                  ),
                  SizedBox(width: 12.w),
                  BlocBuilder<VideoControlsBloc, VideoControlsState>(
                    builder: (context, state) {
                      return ControlIconWidget(
                        icon: Icons.videocam,
                        isActive: state.isRecording,
                        onTap: () {
                          context.read<VideoControlsBloc>().add(
                            ToggleRecordingEvent(widget.deviceId, !state.isRecording),
                          );
                          widget.onVideoRecord();
                        },
                        startHideControlsTimer: widget.startHideControlsTimer,
                      );
                    },
                  ),
                  SizedBox(width: 12.w),
                  BlocBuilder<VideoControlsBloc, VideoControlsState>(
                    builder: (context, state) {
                      return ControlIconWidget(
                        icon: Icons.mic,
                        isActive: state.isTalkEnabled,
                        onTap: () {
                          context.read<VideoControlsBloc>().add(ToggleTalkEvent(widget.deviceId, !state.isTalkEnabled));
                          widget.onMicToggle();
                        },
                        startHideControlsTimer: widget.startHideControlsTimer,
                      );
                    },
                  ),
                  SizedBox(width: 12.w),
                  BlocBuilder<PtzControlsBloc, PtzControlsState>(
                    builder: (context, state) {
                      // final bool isPtzSupported = state.isPtzSupported;
                      return ControlIconWidget(
                        icon: Icons.control_camera,
                        isActive: showPtzControls,
                        onTap: _togglePtzControls,
                        startHideControlsTimer: widget.startHideControlsTimer,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // PTZ Joystick
          if (showPtzControls)
            BlocBuilder<PtzControlsBloc, PtzControlsState>(
              builder: (context, state) {
                // if (!state.isPtzSupported) return const SizedBox.shrink();

                final bool isZoomSupported = state.isZoomSupported;
                return Positioned(
                  bottom: 100.h,
                  right: 20.w,
                  child: PtzJoystickWidget(
                    size: 300.r,
                    knobRadius: 20.r,

                    onUserInteraction: widget.startHideControlsTimer,
                    showZoomControls: isZoomSupported,
                    backgroundColor: Colors.black,
                    backgroundOpacity: 0.6,
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
