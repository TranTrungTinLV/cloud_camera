/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/videos/presentation/widgets/live_view/recording_bottom_overlay_widget.dart
///
/// ✅ Mục đích:
/// Widget hiển thị recording animation và timer ở bottom của video section
/// Được sử dụng như overlay, không cần Positioned bên trong
///
/// ✅ Chức năng chính:
/// - Hiển thị animation pulse cho recording indicator
/// - Đếm giây thời gian quay video
/// - Hiệu ứng visual feedback khi đang quay
/// - Tự động ẩn khi dừng recording
/// - Được positioned từ widget cha
///
/// ✅ Sử dụng:
/// RecordingBottomOverlayWidget(
///   isRecording: true,
///   recordingDuration: Duration(seconds: 30),
/// )
/// -------------------------------------------------------------------------
library;

import 'dart:async';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class RecordingBottomOverlayWidget extends StatefulWidget {
  final bool isRecording;
  final Duration recordingDuration;
  final String? deviceId;

  const RecordingBottomOverlayWidget({
    super.key,
    required this.isRecording,
    required this.recordingDuration,
    this.deviceId,
  });

  @override
  State<RecordingBottomOverlayWidget> createState() => _RecordingBottomOverlayWidgetState();
}

class _RecordingBottomOverlayWidgetState extends State<RecordingBottomOverlayWidget> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _blinkController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _blinkAnimation;

  Timer? _timer;
  Duration _currentDuration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    if (widget.isRecording) {
      _startRecordingAnimations();
      _startTimer();
    }
  }

  void _initializeAnimations() {
    // Pulse animation cho recording indicator
    _pulseController = AnimationController(duration: const Duration(milliseconds: 1000), vsync: this);
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));

    // Blink animation cho timer background
    _blinkController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
    _blinkAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _blinkController, curve: Curves.easeInOut));
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && widget.isRecording) {
        setState(() {
          _currentDuration = _currentDuration + const Duration(seconds: 1);
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void didUpdateWidget(RecordingBottomOverlayWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isRecording != oldWidget.isRecording) {
      if (widget.isRecording) {
        _startRecordingAnimations();
        _startTimer();
        _currentDuration = Duration.zero;
      } else {
        _stopRecordingAnimations();
        _timer?.cancel();
        _currentDuration = Duration.zero;
      }
    }
  }

  void _startRecordingAnimations() {
    _pulseController.repeat(reverse: true);
    _blinkController.repeat(reverse: true);
  }

  void _stopRecordingAnimations() {
    _pulseController.stop();
    _blinkController.stop();
    _pulseController.reset();
    _blinkController.reset();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    _blinkController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    // Widget này sẽ được ẩn/hiện từ widget cha thông qua conditional rendering
    final localization = S.of(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      margin: EdgeInsets.only(top: 10.h),

      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Recording indicator với pulse animation

          // Timer với blink animation
          AnimatedBuilder(
            animation: _blinkAnimation,
            builder: (context, child) {
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: Colors.black12.withOpacity(0.7 + (0.3 * _blinkAnimation.value)),
                  borderRadius: BorderRadius.circular(8.r),
                  border: BoxBorder.all(color: AppTheme.getTextError(context)),
                ),

                child: Text(
                  _formatDuration(_currentDuration),
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: MediaQuery.of(context).orientation == Orientation.landscape ? 4.sp : 10.sp,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 1.0,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
