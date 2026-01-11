/// -------------------------------------------------------------------------
/// 📁 File: lib/src/widgets/alert/custom_top_alert.dart
///
/// ✅ Mục đích:
/// Widget hiển thị thông báo ở góc phải trên cùng màn hình với hiệu ứng slide in/out
///
/// ✅ Tính năng:
/// - Hiển thị thông báo ở góc phải trên cùng
/// - Hiệu ứng slide in từ phải sang trái và slide out ngược lại
/// - Tự động ẩn sau một khoảng thời gian
/// - Có thể đóng bằng cách tap vào nút close
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomTopAlert extends StatefulWidget {
  final String message;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;
  final Duration duration;
  final VoidCallback? onClose;

  const
  CustomTopAlert({
    super.key,
    required this.message,
    this.backgroundColor = Colors.red,
    this.textColor = Colors.white,
    this.icon,
    this.duration = const Duration(seconds: 4),
    this.onClose,
  });

  @override
  State<CustomTopAlert> createState() => _CustomTopAlertState();
}

class _CustomTopAlertState extends State<CustomTopAlert> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(duration: const Duration(milliseconds: 300), vsync: this);

    _slideAnimation = Tween<Offset>(
      begin: const Offset(1.0, 0.0), // Bắt đầu từ bên phải
      end: Offset.zero, // Kết thúc ở vị trí bình thường
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeInOut));

    // Bắt đầu animation slide in
    _animationController.forward();

    // Tự động ẩn sau duration
    Future.delayed(widget.duration, () {
      if (mounted) {
        _hideAlert();
      }
    });
  }

  void _hideAlert() async {
    await _animationController.reverse();
    if (widget.onClose != null) {
      widget.onClose!();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnimation,
      child: Container(
        margin: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 10.h, right: 16.w, left: 16.w),
        padding: EdgeInsets.all(16.sp),
        decoration: BoxDecoration(
          color: widget.backgroundColor,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.2), spreadRadius: 0, blurRadius: 8, offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.icon != null) ...[
              Icon(widget.icon, color: widget.textColor, size: 20.sp),
              SizedBox(width: 12.w),
            ],
            Expanded(
              child: Text(
                widget.message,
                style: TextStyle(color: widget.textColor, fontSize: 14.sp, fontWeight: FontWeight.w500),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: 8.w),
            GestureDetector(
              onTap: _hideAlert,
              child: Container(
                padding: EdgeInsets.all(4.sp),
                decoration: BoxDecoration(
                  color: widget.textColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4.r),
                ),
                child: Icon(Icons.close, color: widget.textColor, size: 16.sp),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lớp quản lý hiển thị alert
class TopAlertManager {
  static OverlayEntry? _currentOverlay;

  static void showAlert(
    BuildContext context, {
    required String message,
    Color backgroundColor = Colors.red,
    Color textColor = Colors.white,
    IconData? icon = Icons.error,
    Duration duration = const Duration(seconds: 4),
  }) {
    // Ẩn alert hiện tại nếu có
    hideCurrentAlert();

    _currentOverlay = OverlayEntry(
      builder:
          (context) => Positioned(
            top: 0,
            right: 0,
            left: 0,
            child: Material(
              color: Colors.transparent,
              child: CustomTopAlert(
                message: message,
                backgroundColor: backgroundColor,
                textColor: textColor,
                icon: icon,
                duration: duration,
                onClose: () {
                  hideCurrentAlert();
                },
              ),
            ),
          ),
    );

    Overlay.of(context).insert(_currentOverlay!);
  }

  static void showError(BuildContext context, String message) {
    showAlert(
      context,
      message: message,
      backgroundColor: AppTheme.lightErrorColor,
      textColor: Colors.white,
      icon: Icons.error,
    );
  }

  static void showSuccess(BuildContext context, String message) {
    showAlert(
      context,
      message: message,
      backgroundColor: Colors.green,
      textColor: Colors.white,
      icon: Icons.check_circle,
    );
  }

  static void showWarning(BuildContext context, String message) {
    showAlert(context, message: message, backgroundColor: Colors.orange, textColor: Colors.white, icon: Icons.warning);
  }

  static void hideCurrentAlert() {
    if (_currentOverlay != null) {
      _currentOverlay!.remove();
      _currentOverlay = null;
    }
  }
}
