/// -------------------------------------------------------------------------
/// 📁 File: snapshot_preview_overlay.dart
/// ✅ Purpose: Imou-style snapshot preview overlay with animated thumbnail
/// -------------------------------------------------------------------------
library;

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Snapshot preview overlay widget (Imou style)
/// Shows animated thumbnail of captured image with slide-in + auto-dismiss
class SnapshotPreviewOverlay extends StatefulWidget {
  final String imagePath;
  final VoidCallback? onDismiss;
  final VoidCallback? onTap;
  final Duration displayDuration;
  final Duration animationDuration;

  const SnapshotPreviewOverlay({
    super.key,
    required this.imagePath,
    this.onDismiss,
    this.onTap,
    this.displayDuration = const Duration(seconds: 3),
    this.animationDuration = const Duration(milliseconds: 300),
  });

  @override
  State<SnapshotPreviewOverlay> createState() => _SnapshotPreviewOverlayState();

  /// Show snapshot preview as overlay
  static OverlayEntry? _currentOverlay;

  static void show(
    BuildContext context,
    String imagePath, {
    VoidCallback? onTap,
    Duration displayDuration = const Duration(seconds: 3),
  }) {
    // Remove existing overlay if any
    dismiss();

    final overlay = Overlay.of(context);
    debugPrint("image::::$imagePath");
    _currentOverlay = OverlayEntry(
      builder: (context) => SnapshotPreviewOverlay(
        imagePath: imagePath,
        onDismiss: dismiss,
        onTap: onTap,
        displayDuration: displayDuration,
      ),
    );

    overlay.insert(_currentOverlay!);
  }

  static void dismiss() {
    _currentOverlay?.remove();
    _currentOverlay = null;
  }
}

class _SnapshotPreviewOverlayState extends State<SnapshotPreviewOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    // Slide from right
    _slideAnimation = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));

    // Fade in
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    // Scale bounce
    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    ));

    // Start animation
    _controller.forward();

    // Auto dismiss after display duration
    Future.delayed(widget.displayDuration, () {
      if (mounted) {
        _dismissWithAnimation();
      }
    });
  }

  void _dismissWithAnimation() async {
    await _controller.reverse();
    widget.onDismiss?.call();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 120.h,
      right: 16.w,
      child: SlideTransition(
        position: _slideAnimation,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: GestureDetector(
              onTap: () {
                widget.onTap?.call();
                _dismissWithAnimation();
              },
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: Stack(
                    children: [
                      // Thumbnail image
                      Image.file(
                        File(widget.imagePath),
                        width: 100.w,
                        height: 75.h,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 100.w,
                            height: 75.h,
                            color: Colors.grey[800],
                            child: Icon(
                              Icons.image_not_supported,
                              color: Colors.white54,
                              size: 24.sp,
                            ),
                          );
                        },
                      ),

                      // Gradient overlay
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.5),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Check icon badge
                      Positioned(
                        top: 6.h,
                        right: 6.w,
                        child: Container(
                          width: 20.sp,
                          height: 20.sp,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 12.sp,
                          ),
                        ),
                      ),

                      // "Saved" label
                      Positioned(
                        bottom: 6.h,
                        left: 6.w,
                        child: Text(
                          'Saved',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.5),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
