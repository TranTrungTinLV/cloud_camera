/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/videos/presentation/widgets/live_view/main_control_bar_widget.dart
///
/// ✅ Mục đích:
/// Widget hiển thị thanh control chính trong Live View với animation cho mic
///
/// ✅ Chức năng chính:
/// - Hiển thị 4 nút control chính: Camera, Video, Mic, PTZ
/// - Xử lý các tương tác người dùng
/// - Hiển thị trạng thái active/inactive
/// - Animation pulse cho mic khi đang nói
///
/// ✅ Sử dụng:
/// MainControlBarWidget(
///   device: deviceEntity,
///   videoControlsState: state,
///   onScreenshotTap: () => {},
///   onVideoTap: () => {},
///   onMicTap: () => {},
///   onMoreTap: () => {},
/// )
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MainControlBarWidget extends StatefulWidget {
  final TuyaCameraEntity device;
  final VideoControlsState videoControlsState;
  final VoidCallback? onScreenshotTap;
  final VoidCallback? onVideoTap;
  final VoidCallback? onMicTap;
  final VoidCallback? onMoreTap;
  final bool isSpeaking;
  final bool isActive;

  const MainControlBarWidget({
    super.key,
    required this.device,
    required this.videoControlsState,
    this.onScreenshotTap,
    this.onVideoTap,
    this.onMicTap,
    this.onMoreTap,
    required this.isActive,
    this.isSpeaking = false,
  });

  @override
  State<MainControlBarWidget> createState() => _MainControlBarWidgetState();
}

class _MainControlBarWidgetState extends State<MainControlBarWidget> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _waveController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _waveAnimation;

  @override
  void initState() {
    super.initState();

    // Animation controller cho pulse effect
    _pulseController = AnimationController(duration: const Duration(milliseconds: 1000), vsync: this);

    // Animation controller cho wave effect
    _waveController = AnimationController(duration: const Duration(milliseconds: 1500), vsync: this);

    // Pulse animation (scale effect)
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));

    // Wave animation (opacity effect)
    _waveAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _waveController, curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(MainControlBarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Kiểm tra trạng thái mic và speaking
    if (widget.videoControlsState.isTalkEnabled) {
      // Bắt đầu animation khi mic enable và đang nói
      _startSpeakingAnimation();
    } else {
      // Dừng animation khi không nói hoặc mic disable
      _stopSpeakingAnimation();
    }
  }

  void _startSpeakingAnimation() {
    _pulseController.repeat(reverse: true);
    _waveController.repeat(reverse: true);
  }

  void _stopSpeakingAnimation() {
    _pulseController.stop();
    _waveController.stop();
    _pulseController.reset();
    _waveController.reset();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 0.w, vertical: 2.h),
      padding: EdgeInsets.symmetric(vertical: 16.h),
      decoration: BoxDecoration(
        color: isDarkMode ? Color(0xff4F4F4F) : Colors.white,
        borderRadius: BorderRadius.circular(04.r),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,

        children: [
          // Camera/Screenshot button
          _buildControlBarItem(
            imagePath: 'assets/images/live/camera-solid.png',
            isEnabled: widget.videoControlsState.isSnapShot,
            onTap: widget.onScreenshotTap ?? () {},
            isActive: widget.isActive,
          ),

          // Video recording button - đơn giản hơn
          _buildRecordingButton(onTap: widget.onVideoTap ?? () {}),

          // Mic button with animation
          _buildAnimatedMicButton(),

          // PTZ/More button
          _buildControlBarItem(
            imagePath: 'assets/images/live/ptz_small.png',
            onTap: widget.onMoreTap ?? () {},
            isActive: widget.isActive,
          ),
        ],
      ),
    );
  }

  Widget _buildRecordingButton({required VoidCallback onTap}) {
    final isRecording = widget.videoControlsState.isRecording;
    final s = widget.videoControlsState;
    final canRecordNow = s.hasActiveStream && !s.isStreamLoading && !s.isControlLoading;
    return GestureDetector(
      // onTap:
      onTap: !widget.isActive ? null : onTap,
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.all(1.sp),
        decoration: BoxDecoration(
          color: isRecording ? Colors.red.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(25.r),
        ),
        child: Icon(
          isRecording ? Icons.stop : Icons.videocam,
          size: 32.sp,
          color:
              !widget.isActive
                  ? Colors.grey.shade300
                  : isRecording
                  ? AppTheme.lightPrimaryColor
                  : AppTheme.getThirdTextColor(context),
        ),
      ),
    );
  }

  Widget _buildAnimatedMicButton() {
    final isTalkEnabled = widget.videoControlsState.isTalkEnabled;
    return GestureDetector(
      onTap: widget.isActive ? widget.onMicTap ?? () {} : null,
      child: SizedBox(
        width: 32.w,
        height: 32.h,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Wave effect khi đang nói
            if (isTalkEnabled)
              AnimatedBuilder(
                animation: _waveAnimation,
                builder: (context, child) {
                  return SizedBox(
                    width: 54.w + (8.w * _waveAnimation.value),
                    height: 54.h + (8.h * _waveAnimation.value),
                  );
                },
              ),

            // Pulse effect cho mic button
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return SizedBox(
                  width: 54.w,
                  height: 54.h,
                  child: Image.asset(
                    'assets/images/live/ri_mic.png',
                    width: 32.sp,
                    height: 32.sp,
                    color:
                        !widget.isActive
                            ? Colors.grey.shade300
                            : isTalkEnabled
                            ? AppTheme.lightPrimaryColor
                            : AppTheme.getThirdTextColor(context),
                  ),
                );
              },
            ),

            // Indicator dots ở giữa và trên mic (z-index cao nhất)
            if (isTalkEnabled)
              Positioned(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(6, (index) {
                    return AnimatedBuilder(
                      animation: _waveController,
                      builder: (context, child) {
                        final delay = index * 0.2;
                        final animationValue = (_waveAnimation.value + delay) % 1.0;
                        return Container(
                          margin: EdgeInsets.symmetric(horizontal: 1.w),
                          width: 2.w,
                          height: 5.w + (2.w * animationValue),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 132, 10, 2),
                            borderRadius: BorderRadius.circular(1.r),
                          ),
                        );
                      },
                    );
                  }),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlBarItem({
    required String imagePath,
    required VoidCallback onTap,
    bool isActive = false,
    bool isEnabled = false,
  }) {
    return GestureDetector(
      onTap: widget.isActive ? onTap : null,
      child: Container(
        width: 32.w,
        height: 32.h,
        decoration: BoxDecoration(color: Colors.transparent, borderRadius: BorderRadius.circular(25.r)),
        child: Image.asset(
          imagePath,
          width: 24.sp,
          height: 24.sp,
          color:
              isActive
                  ? AppTheme.getThirdTextColor(context)
                  : isEnabled
                  ? AppTheme.lightPrimaryColor
                  : Colors.grey.shade300,
        ),
      ),
    );
  }
}
