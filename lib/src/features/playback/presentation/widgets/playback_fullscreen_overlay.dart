/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/playback/presentation/widgets/playback_fullscreen_overlay.dart
///
/// ✅ Mục đích:
/// Overlay widget cho fullscreen playback - KHÔNG dùng Navigator
///
/// ✅ Chức năng chính:
/// - Hiển thị controls overlay trên toàn màn hình
/// - Giữ nguyên AndroidView bên dưới (không rebuild)
/// - Auto-hide controls sau 3 giây
/// - Integration với PlaybackBloc
/// -------------------------------------------------------------------------
library;

import 'dart:async';
import 'dart:ui' as ui;

import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/map_speed_to_text.dart';
import 'package:camera_app/src/features/playback/data/mocks/playback_mock_data.dart';
import 'package:camera_app/src/features/playback/domain/entities/playback_entity.dart';
import 'package:camera_app/src/features/playback/presentation/bloc/playback_bloc.dart';
import 'package:camera_app/src/features/playback/presentation/controllers/playback_overlay_controller.dart';
import 'package:camera_app/src/features/playback/presentation/widgets/tuya_timeline_widget.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_event.dart';
import 'package:camera_app/src/features/videos/presentation/control_videos_routers/control_widget_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconify_flutter/iconify_flutter.dart';

class PlaybackFullscreenOverlay extends StatefulWidget {
  final String deviceId;
  final int channel;
  final DateTime selectedDate;
  final String cameraName;
  final List<PlaybackListEntity> segments;
  final TuyaTimelineWidget timeline;
  final VoidCallback? onClose;

  const PlaybackFullscreenOverlay({
    super.key,
    required this.deviceId,
    required this.channel,
    required this.selectedDate,
    required this.cameraName,
    this.segments = const [],
    required this.timeline,
    this.onClose,
  });

  @override
  State<PlaybackFullscreenOverlay> createState() => _PlaybackFullscreenOverlayState();
}

class _PlaybackFullscreenOverlayState extends State<PlaybackFullscreenOverlay> with TickerProviderStateMixin {
  // UI State
  bool _showControls = true;
  bool _isPlaying = true;
  bool _isMuted = false;
  bool _isRecording = false;

  // Animation Controllers
  late AnimationController _playPauseController;

  // Speed Control
  final List<int> _supportedSpeeds = [1, 2, 4, 8];
  int _currentSpeedIndex = 0;
  String _currentSpeedText = "1×";

  // Timers
  Timer? _hideControlsTimer;

  // Blocs
  PlaybackBloc? _playbackBloc;
  VideoControlsBloc? _videoControlsBloc;

  @override
  void initState() {
    super.initState();

    // Setup animation controller
    _playPauseController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    // Mặc định set animation thành playing
    _playPauseController.value = 1.0;

    // Start hide controls timer
    _startHideControlsTimer();

    // Get blocs from context in post frame callback
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _playbackBloc = context.read<PlaybackBloc>();
        _videoControlsBloc = context.read<VideoControlsBloc>();

        // Đảm bảo playback tiếp tục khi vào fullscreen
        _playbackBloc?.add(PausePlaybackEvent(widget.deviceId, false));
        // ✅ Native MATCH_PARENT layout handles resize automatically - no API call needed
      }
    });
  }

  @override
  void dispose() {
    debugPrint('🔄 [PlaybackFullscreenOverlay] Disposing overlay');

    _hideControlsTimer?.cancel();
    _playPauseController.dispose();

    super.dispose();
  }

  void _startHideControlsTimer() {
    _hideControlsTimer?.cancel();
    _hideControlsTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showControls = false;
        });
      }
    });
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
      if (_showControls) {
        _startHideControlsTimer();
      }
    });
  }

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _playPauseController.forward();
      } else {
        _playPauseController.reverse();
      }
    });

    _playbackBloc?.add(PausePlaybackEvent(widget.deviceId, !_isPlaying));
    _startHideControlsTimer();
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
    });

    _videoControlsBloc?.add(ToggleVoiceEvent(widget.deviceId, !_isMuted));
    _startHideControlsTimer();
  }

  void _captureScreenshot() {
    _videoControlsBloc?.add(TakeScreenshotEvent(widget.deviceId, widget.channel, false));
    _startHideControlsTimer();
  }

  void _captureVideo() {
    setState(() {
      _isRecording = !_isRecording;
    });

    _videoControlsBloc?.add(ToggleRecordingEvent(widget.deviceId, _isRecording));
    _startHideControlsTimer();
  }

  void _toggleSpeed() {
    setState(() {
      _currentSpeedIndex = (_currentSpeedIndex + 1) % _supportedSpeeds.length;
      final speed = _supportedSpeeds[_currentSpeedIndex];
      _currentSpeedText = mapSpeedToText(speed);
    });

    _playbackBloc?.add(SetPlaybackSpeedEvent(widget.deviceId, _supportedSpeeds[_currentSpeedIndex]));
    _startHideControlsTimer();
  }

  void _closeFullscreen() {
    PlaybackOverlayController.instance.removeFullscreen();
    widget.onClose?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: _toggleControls,
        child: Container(
          color: Colors.black87, // Nền đen bán trong suốt
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Transparent overlay for gesture detection
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: _toggleControls,
                  child: Container(color: Colors.transparent),
                ),
              ),

              // Controls Overlay
              if (_showControls) ..._buildControlsOverlay(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildControlsOverlay() {
    final filtered = featurePlayBack.where((e) {
      final type = e.toFeatureType();
      return type == FeatureType.audio || type == FeatureType.speed;
    }).toList();

    return [
      // Close button (top right)
      Positioned(
        top: 16.h,
        right: 16.w,
        child: SafeArea(
          child: GestureDetector(
            onTap: _closeFullscreen,
            child: Container(
              width: 32.r,
              height: 32.r,
              decoration: BoxDecoration(
                color: Colors.black54,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.close, color: Colors.white, size: 12.sp),
            ),
          ),
        ),
      ),

      // Camera name (top left)
      Positioned(
        top: 16.h,
        left: 16.w,
        child: SafeArea(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Text(
              widget.cameraName,
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),

      // Timeline at bottom
      Positioned(
        bottom: 60.h, // Đẩy lên một chút để tránh controls
        left: 0,
        right: 0,
        child: Container(
          color: Colors.black54,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: widget.timeline, // Dùng chung timeline widget
        ),
      ),

      // Bottom controls
      Positioned(
        bottom: 16.h,
        left: 16.w,
        right: 16.w,
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left side: Play/Pause + Feature buttons
              Row(
                children: [
                  // Play/Pause button
                  GestureDetector(
                    onTap: _togglePlayPause,
                    child: Container(
                      padding: EdgeInsets.all(6.sp),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.lightTextColor,
                      ),
                      child: AnimatedIcon(
                        icon: AnimatedIcons.play_pause,
                        color: AppTheme.lightSurfaceColor,
                        size: 12.sp,
                        progress: _playPauseController,
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),

                  // Audio button
                  if (filtered.isNotEmpty)
                    GestureDetector(
                      onTap: _toggleMute,
                      child: Container(
                        padding: EdgeInsets.all(4.sp),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isMuted
                              ? Colors.red.withOpacity(0.7)
                              : AppTheme.lightSurfaceColor,
                        ),
                        child: _buildIcon(
                          filtered.first.iconPlayBack ?? "",
                          AppTheme.lightTextColor,
                        ),
                      ),
                    ),
                  SizedBox(width: 10.w),

                  // Speed button
                  GestureDetector(
                    onTap: _toggleSpeed,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 4.sp,
                        vertical: 2.sp,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.r),
                        color: AppTheme.lightSurfaceColor,
                      ),
                      child: Text(
                        _currentSpeedText,
                        style: GoogleFonts.inter(
                          color: AppTheme.lightTextColor,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Right side: Screenshot, Record, Exit fullscreen
              Row(
                children: [
                  // Screenshot button
                  GestureDetector(
                    onTap: _captureScreenshot,
                    child: Container(
                      padding: EdgeInsets.all(4.sp),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.lightSurfaceColor,
                      ),
                      child: Icon(
                        Icons.camera_alt,
                        color: AppTheme.lightTextColor,
                        size: 14.sp,
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),

                  // Record button
                  GestureDetector(
                    onTap: _captureVideo,
                    child: Container(
                      padding: EdgeInsets.all(4.sp),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _isRecording ? Colors.red : AppTheme.lightSurfaceColor,
                      ),
                      child: Icon(
                        Icons.videocam,
                        color: AppTheme.lightTextColor,
                        size: 14.sp,
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),

                  // Exit fullscreen button
                  GestureDetector(
                    onTap: _closeFullscreen,
                    child: Container(
                      padding: EdgeInsets.all(4.sp),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.lightSurfaceColor,
                      ),
                      child: Icon(
                        Icons.fullscreen_exit,
                        color: AppTheme.lightTextColor,
                        size: 14.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ];
  }

  Widget _buildIcon(Object icon, [Color? colour]) {
    if (icon is IconData) {
      return Icon(icon, size: 14.sp, color: colour ?? AppTheme.lightSurfaceColor);
    } else if (icon is String) {
      return Iconify(icon, size: 14.sp, color: colour ?? AppTheme.lightSurfaceColor);
    } else {
      return Icon(Icons.error, size: 14.sp, color: Colors.red);
    }
  }
}
