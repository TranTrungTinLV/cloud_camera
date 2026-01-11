import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Widget overlay hiển thị preview ảnh screenshot ở góc màn hình trong 5 giây
class ScreenshotPreviewOverlay extends StatefulWidget {
  final String screenshotPath;
  final VoidCallback? onDismiss;
  final Duration displayDuration;

  const ScreenshotPreviewOverlay({
    super.key,
    required this.screenshotPath,
    this.onDismiss,
    this.displayDuration = const Duration(seconds: 5),
  });

  @override
  State<ScreenshotPreviewOverlay> createState() => _ScreenshotPreviewOverlayState();
}

class _ScreenshotPreviewOverlayState extends State<ScreenshotPreviewOverlay> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  Timer? _dismissTimer;
  late int totalDurationMs;

  @override
  void initState() {
    super.initState();

    totalDurationMs = widget.displayDuration.inMilliseconds;

    _animationController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeInOut));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(1.2, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack));

    // Bắt đầu animation
    _animationController.forward();

    // Tự động ẩn sau thời gian quy định
    _dismissTimer = Timer(widget.displayDuration, () {
      if (mounted) {
        _dismissWithAnimation();
      }
    });
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  void _dismissWithAnimation() {
    _animationController.reverse().then((_) {
      if (mounted) {
        widget.onDismiss?.call();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 60.h, // Vị trí từ top
      left: 16.w, // Vị trí từ right (góc phải)
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(12.r),
                child: Container(
                  width: 120.w,
                  height: 80.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Ảnh screenshot
                      ClipRRect(borderRadius: BorderRadius.circular(10.r), child: _buildImageWidget()),
                      // Icon đóng
                      Positioned(
                        top: 4.h,
                        right: 4.w,
                        child: GestureDetector(
                          onTap: _dismissWithAnimation,
                          child: Container(
                            padding: EdgeInsets.all(2.sp),
                            decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), shape: BoxShape.circle),
                            child: Icon(Icons.close, color: Colors.white, size: 14.sp),
                          ),
                        ),
                      ),
                      // Progress indicator
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: TweenAnimationBuilder<double>(
                          duration: widget.displayDuration,
                          tween: Tween(begin: 1.0, end: 0.0),
                          builder: (context, value, child) {
                            return LinearProgressIndicator(
                              value: value,
                              backgroundColor: Colors.transparent,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                const Color.fromARGB(255, 19, 234, 23).withOpacity(0.8),
                              ),
                              minHeight: 2.h,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildImageWidget() {
    try {
      final file = File(widget.screenshotPath);
      debugPrint("snapShotIMG:::::$file");
      if (file.existsSync()) {
        return Image.file(
          file,
          width: 120.w,
          height: 80.h,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildErrorWidget();
          },
        );
      } else {
        return _buildErrorWidget();
      }
    } catch (e) {
      return _buildErrorWidget();
    }
  }

  Widget _buildErrorWidget() {
    return Container(
      width: 120.w,
      height: 80.h,
      color: Colors.grey.shade300,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_not_supported, color: Colors.grey.shade600, size: 24.sp),
          SizedBox(height: 4.h),
          Text(
            'Không thể tải ảnh',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 8.sp),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
