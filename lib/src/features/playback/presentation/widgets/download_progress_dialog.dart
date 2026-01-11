import 'dart:math' as math;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const double TWO_PI = 3.1415926535 * 2;

class DownloadProgressDialog extends StatelessWidget {
  final ValueNotifier<int> progressNotifier;
  final VoidCallback? onCancel;

  const DownloadProgressDialog({super.key, required this.progressNotifier, this.onCancel});

  @override
  Widget build(BuildContext context) {
    final localization = S.of(context)!;

    final size = 200.0.w;

    return WillPopScope(
      onWillPop: () async => false,
      child: ValueListenableBuilder<int>(
        valueListenable: progressNotifier,
        builder: (context, progress, _) {
          final double sweep = progress / 100;

          return AlertDialog(
            backgroundColor: Theme.of(context).colorScheme.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
            content: SizedBox(
              width: size,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    localization.loading_video ?? "",
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  SizedBox(height: 28.h),

                  /// 🌈 Custom Progress Ring UI
                  SizedBox(
                    width: size,
                    height: size,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Sweep Gradient Mask
                        Transform.rotate(
                          angle: -(math.pi / 2).sp,
                          child: ShaderMask(
                            shaderCallback: (rect) {
                              return SweepGradient(
                                startAngle: 0.0,
                                endAngle: TWO_PI,
                                stops: [sweep, sweep],
                                colors: [Colors.orange, Colors.grey.withAlpha(55)],
                                center: Alignment.center,
                              ).createShader(rect);
                            },
                            child: Container(
                              width: size,
                              height: size,
                              decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.getCard2Color(context)),
                            ),
                          ),
                        ),

                        // Inner white circle with percent text
                        Container(
                          width: size - 40,
                          height: size - 40,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.getCard2Color(context)),
                          child: Center(
                            child: Text(
                              "$progress%",
                              style: TextStyle(
                                fontSize: 30.sp,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.getTextColor(context),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 16.h),

                  // Cancel button
                  // if (onCancel != null)
                  IconButton(
                    onPressed: onCancel,
                    icon: Icon(Icons.close, size: 24.sp),
                    color: AppTheme.getSecondaryTextColor(context),
                    tooltip: 'Cancel',
                  ),

                  SizedBox(height: 12.h),

                  Text(
                    localization.please_wait ?? "",
                    style: TextStyle(fontSize: 16.sp, color: AppTheme.getSecondaryTextColor(context)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Show dialog
  static void show(BuildContext context, ValueNotifier<int> notifier, {VoidCallback? onCancel}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => DownloadProgressDialog(progressNotifier: notifier, onCancel: onCancel),
    );
  }

  /// Close dialog
  static void close(BuildContext context) {
    Navigator.of(context).pop();
  }
}
