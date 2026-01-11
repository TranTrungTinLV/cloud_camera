import 'package:flutter/material.dart';
import 'package:flutter_in_app_pip/flutter_in_app_pip.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// ✅ Optimized PiP Manager với smooth animations và better performance
class LivePipManager {
  static final LivePipManager instance = LivePipManager._internal();
  LivePipManager._internal();

  bool isActive = false;
  Widget? _cachedPipContent;  // ✅ Cache content để avoid rebuilds

  Future<void> startPiP(
    Widget pipContent, {
    VoidCallback? onClosed,
    VoidCallback? onFullscreenTap,
  }) async {
    if (isActive) {
      debugPrint('⚠️ PiP already active');
      return;
    }

    // ✅ Cache content
    _cachedPipContent = pipContent;
    isActive = true;

    // ✅ Start PiP with optimized widget
    PictureInPicture.startPiP(
      pipWidget: PiPWidget(
        onPiPClose: () {
          isActive = false;
          _cachedPipContent = null;
          onClosed?.call();
        },
        pipBorderRadius: 12.r,  // ✅ Responsive radius
        elevation: 10,
        child: _OptimizedPipContent(
          pipContent: pipContent,
          onFullscreen: onFullscreenTap,
          onClose: () {
            stopPiP();
            onClosed?.call();
          },
        ),
      ),
    );
  }

  Future<void> stopPiP() async {
    if (!isActive) return;
    
    PictureInPicture.stopPiP();
    isActive = false;
    _cachedPipContent = null;
    debugPrint('✅ PiP stopped');
  }

  /// Check if content is cached
  bool get hasContent => _cachedPipContent != null;
}

/// ✅ Optimized PiP content widget với RepaintBoundary
class _OptimizedPipContent extends StatelessWidget {
  final Widget pipContent;
  final VoidCallback? onFullscreen;
  final VoidCallback onClose;

  const _OptimizedPipContent({
    required this.pipContent,
    this.onFullscreen,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Stack(
        children: [
          // ✅ Video content - full area
          Positioned.fill(
            child: pipContent,
          ),
          
          // ✅ Control buttons - optimized layout
          Positioned(
            top: 8.h,
            right: 8.w,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Fullscreen button
                if (onFullscreen != null)
                  _PipButton(
                    icon: Icons.fullscreen_outlined,
                    onTap: onFullscreen!,
                  ),
                SizedBox(width: 8.w),
                // Close button
                _PipButton(
                  icon: Icons.close,
                  onTap: onClose,
                  color: Colors.red.shade400,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ✅ Reusable PiP button with animation
class _PipButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;

  const _PipButton({
    required this.icon,
    required this.onTap,
    this.color,
  });

  @override
  State<_PipButton> createState() => _PipButtonState();
}

class _PipButtonState extends State<_PipButton> 
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    _controller.forward().then((_) {
      _controller.reverse();
      widget.onTap();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: GestureDetector(
        onTap: _handleTap,
        child: Container(
          padding: EdgeInsets.all(8.sp),
          decoration: BoxDecoration(
            color: widget.color ?? Colors.black.withOpacity(0.6),
            shape: BoxShape.circle,
          ),
          child: Icon(
            widget.icon,
            size: 20.sp,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
