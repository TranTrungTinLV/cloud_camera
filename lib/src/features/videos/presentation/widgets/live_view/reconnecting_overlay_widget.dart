/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/videos/presentation/widgets/live_view/reconnecting_overlay_widget.dart
///
/// ✅ Mục đích:
/// Widget overlay hiển thị trạng thái đang kết nối lại khi mất kết nối
///
/// ✅ Sử dụng:
/// ReconnectingOverlayWidget(
///   message: "Connection lost (1/5)",
///   isVisible: true,
/// )
/// -------------------------------------------------------------------------
library;

import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../generated/l10n.dart';
import '../../../../../core/theme/app_theme.dart';

class ReconnectingOverlayWidget extends StatelessWidget {
  final String? message;
  final bool isVisible;

  const ReconnectingOverlayWidget({
    super.key,
    this.message,
    required this.isVisible,
  });

  @override
  Widget build(BuildContext context) {
    if (!isVisible) return const SizedBox.shrink();
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated reconnecting icon
            SizedBox(
              width: 48.w,
              height: 48.w,
              child: CircularProgressIndicator(
                strokeWidth: 3.w,
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.getPrimaryColor(context)),
              ),
            ),
            SizedBox(height: 16.h),
            // Title
            DefaultTextStyle(
              style: TextStyle(fontSize: 14.sp),
              child: AnimatedTextKit(
                animatedTexts: [
                  TyperAnimatedText(
                    S.of(context)!.connecting,
                    textStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 14.sp,
                      color: AppTheme.getBackgroundColor(context),
                    ),
                  ),
                ],
                repeatForever: true,
              ),
            ),
            if (message != null) ...[
              SizedBox(height: 8.h),
              // Subtitle with reason
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  message!,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
