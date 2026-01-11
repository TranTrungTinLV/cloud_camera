/// -------------------------------------------------------------------------
/// 📁 File: lib/src/widgets/loaddings/loading_overlay_widget.dart
///
/// ✅ Mục đích:
/// Widget loading overlay tái sử dụng với kích thước phụ thuộc vào widget cha
///
/// ✅ Chức năng chính:
/// - Hiển thị loading overlay với kích thước tự động theo widget cha
/// - Tùy chỉnh màu sắc, text, icon
/// - Animation mượt mà khi xuất hiện/biến mất
/// - Tái sử dụng cho nhiều màn hình
/// -------------------------------------------------------------------------
library;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LoadingOverlayWidget extends StatelessWidget {
  final Widget child;
  final bool isLoading;
  final String? loadingText;
  final Color? overlayColor;
  final Color? loadingBackgroundColor;
  final Color? loadingTextColor;
  final double? loadingIconSize;
  final Duration? animationDuration;
  final BorderRadius? borderRadius;

  const LoadingOverlayWidget({
    super.key,
    required this.child,
    required this.isLoading,
    this.loadingText,
    this.overlayColor,
    this.loadingBackgroundColor,
    this.loadingTextColor,
    this.loadingIconSize,
    this.animationDuration,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Widget cha
        child,

        // Loading overlay - positioned to cover the entire parent widget
        if (isLoading)
          Positioned.fill(
            child: AnimatedOpacity(
              opacity: isLoading ? 1.0 : 0.0,
              duration: animationDuration ?? const Duration(milliseconds: 250),
              child: SizedBox(
                // Overlay background phủ toàn bộ widget
                width: double.infinity,
                height: double.infinity,
                child: Center(
                  child: Container(
                    padding: EdgeInsets.all(20.w),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: loadingIconSize ?? 24.w,
                          height: loadingIconSize ?? 24.h,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              loadingTextColor ?? Theme.of(context).primaryColor,
                            ),
                          ),
                        ),
                        if (loadingText != null) ...[
                          SizedBox(height: 12.h),
                          Text(
                            loadingText!,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                              color: loadingTextColor ?? Theme.of(context).textTheme.bodyLarge?.color,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Extension để dễ dàng sử dụng LoadingOverlayWidget
extension LoadingOverlayExtension on Widget {
  Widget withLoadingOverlay({
    required bool isLoading,
    String? loadingText,
    Color? overlayColor,
    Color? loadingBackgroundColor,
    Color? loadingTextColor,
    double? loadingIconSize,
    Duration? animationDuration,
    BorderRadius? borderRadius,
  }) {
    return LoadingOverlayWidget(
      isLoading: isLoading,
      loadingText: loadingText,
      overlayColor: overlayColor,
      loadingBackgroundColor: loadingBackgroundColor,
      loadingTextColor: loadingTextColor,
      loadingIconSize: loadingIconSize,
      animationDuration: animationDuration,
      borderRadius: borderRadius,
      child: this,
    );
  }
}
