/// -------------------------------------------------------------------------
/// 📁 File: lib/src/widgets/loaddings/standalone_loading_widget.dart
///
/// ✅ Mục đích:
/// Widget loading độc lập không có child, có thể sử dụng như một widget riêng biệt
///
/// ✅ Chức năng chính:
/// - Hiển thị loading với kích thước tùy chỉnh
/// - Tùy chỉnh màu sắc, text, icon, background
/// - Animation mượt mà khi xuất hiện/biến mất
/// - Có thể sử dụng như widget độc lập trong layout
/// - Hỗ trợ fullscreen hoặc kích thước cố định
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StandaloneLoadingWidget extends StatelessWidget {
  final bool isVisible;
  final String? loadingText;
  final Color? backgroundColor;
  final Color? loadingTextColor;
  final Color? progressColor;
  final double? loadingIconSize;
  final Duration? animationDuration;
  final BorderRadius? borderRadius;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final double? width;
  final double? height;
  final bool isFullScreen;
  final BoxShadow? boxShadow;
  final IconData? customIcon;
  final Widget? customLoadingWidget;

  const StandaloneLoadingWidget({
    super.key,
    this.isVisible = true,
    this.loadingText,
    this.backgroundColor,
    this.loadingTextColor,
    this.progressColor,
    this.loadingIconSize,
    this.animationDuration,
    this.borderRadius,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.isFullScreen = false,
    this.boxShadow,
    this.customIcon,
    this.customLoadingWidget,
  });

  /// Factory constructor cho fullscreen loading
  factory StandaloneLoadingWidget.fullScreen({
    bool isVisible = true,
    String? loadingText,
    Color? backgroundColor,
    Color? loadingTextColor,
    Color? progressColor,
    double? loadingIconSize,
    Duration? animationDuration,
    Widget? customLoadingWidget,
  }) {
    return StandaloneLoadingWidget(
      isVisible: isVisible,
      loadingText: loadingText,
      loadingTextColor: loadingTextColor ?? Colors.white,
      progressColor: progressColor ?? AppTheme.lightPrimaryColor,
      loadingIconSize: loadingIconSize,
      animationDuration: animationDuration,
      isFullScreen: true,
      customLoadingWidget: customLoadingWidget,
    );
  }

  /// Factory constructor cho card loading
  factory StandaloneLoadingWidget.card({
    bool isVisible = true,
    String? loadingText,
    Color? backgroundColor,
    Color? loadingTextColor,
    Color? progressColor,
    double? loadingIconSize,
    Duration? animationDuration,
    double? width,
    double? height,
    EdgeInsets? padding,
    EdgeInsets? margin,
    BorderRadius? borderRadius,
    Widget? customLoadingWidget,
  }) {
    return StandaloneLoadingWidget(
      isVisible: isVisible,
      loadingText: loadingText,
      backgroundColor: backgroundColor ?? Colors.white,
      loadingTextColor: loadingTextColor,
      progressColor: progressColor,
      loadingIconSize: loadingIconSize,
      animationDuration: animationDuration,
      width: width,
      height: height,
      padding: padding ?? EdgeInsets.all(24.w),
      margin: margin ?? EdgeInsets.all(16.w),
      borderRadius: borderRadius ?? BorderRadius.circular(12.r),
      boxShadow: BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, spreadRadius: 2),
      customLoadingWidget: customLoadingWidget,
    );
  }

  /// Factory constructor cho inline loading (nhỏ gọn)
  factory StandaloneLoadingWidget.inline({
    bool isVisible = true,
    String? loadingText,
    Color? loadingTextColor,
    Color? progressColor,
    double? loadingIconSize,
    Duration? animationDuration,
    EdgeInsets? padding,
    Widget? customLoadingWidget,
  }) {
    return StandaloneLoadingWidget(
      isVisible: isVisible,
      loadingText: loadingText,
      loadingTextColor: loadingTextColor,
      progressColor: progressColor,
      loadingIconSize: loadingIconSize ?? 20.w,
      animationDuration: animationDuration,
      padding: padding ?? EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      customLoadingWidget: customLoadingWidget,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!isVisible) {
      return const SizedBox.shrink();
    }

    Widget loadingContent = _buildLoadingContent(context);

    if (isFullScreen) {
      return _buildFullScreenLoading(loadingContent);
    }

    return _buildContainerLoading(loadingContent);
  }

  Widget _buildFullScreenLoading(Widget loadingContent) {
    return AnimatedOpacity(
      opacity: isVisible ? 1.0 : 0.0,
      duration: animationDuration ?? const Duration(milliseconds: 250),
      child: SizedBox(width: double.infinity, height: double.infinity, child: Center(child: loadingContent)),
    );
  }

  Widget _buildContainerLoading(Widget loadingContent) {
    return AnimatedOpacity(
      opacity: isVisible ? 1.0 : 0.0,
      duration: animationDuration ?? const Duration(milliseconds: 250),
      child: Container(
        width: width,
        height: height,
        margin: margin,
        padding: padding ?? EdgeInsets.all(20.w),
        child: Center(child: loadingContent),
      ),
    );
  }

  Widget _buildLoadingContent(BuildContext context) {
    // Nếu có custom loading widget thì sử dụng nó
    if (customLoadingWidget != null) {
      return customLoadingWidget!;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Loading Icon
        if (customIcon != null)
          Icon(customIcon, size: loadingIconSize ?? 40.w, color: progressColor ?? Theme.of(context).primaryColor)
        else
          SizedBox(
            width: loadingIconSize ?? 40.w,
            height: loadingIconSize ?? 40.h,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(progressColor ?? Theme.of(context).primaryColor),
            ),
          ),

        // Loading Text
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
    );
  }
}

/// Extension cho việc hiển thị loading dialog
extension StandaloneLoadingExtension on BuildContext {
  /// Hiển thị loading dialog fullscreen
  void showLoadingDialog({
    String? loadingText,
    Color? backgroundColor,
    Color? loadingTextColor,
    Color? progressColor,
    bool barrierDismissible = false,
    Widget? customLoadingWidget,
  }) {
    showDialog(
      context: this,
      barrierDismissible: barrierDismissible,
      barrierColor: Colors.transparent,
      builder:
          (context) => StandaloneLoadingWidget.fullScreen(
            loadingText: loadingText,
            backgroundColor: backgroundColor,
            loadingTextColor: loadingTextColor,
            progressColor: progressColor,
            customLoadingWidget: customLoadingWidget,
          ),
    );
  }

  /// Ẩn loading dialog
  void hideLoadingDialog() {
    Navigator.of(this).pop();
  }
}

// how to use this?
// Fullscreen Loading:
// StandaloneLoadingWidget.fullScreen(
//   loadingText: "Đang tải dữ liệu...",
//   backgroundColor: Colors.black.withOpacity(0.8),
//   loadingTextColor: Colors.white,
// )
//  Card Loading:
// dartStandaloneLoadingWidget.card(
//   loadingText: "Đang xử lý...",
//   width: 200,
//   height: 150,
// )
//  Inline Loading:
// dartStandaloneLoadingWidget.inline(
//   loadingText: "Loading...",
//   loadingIconSize: 16,
// )
