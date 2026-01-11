import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CountdownTimerWidget extends StatelessWidget {
  final int remainingSeconds;
  final bool hasError;
  final double fontSize;

  const CountdownTimerWidget({super.key, required this.remainingSeconds, required this.hasError, this.fontSize = 24});

  @override
  Widget build(BuildContext context) {
    return Text(
      _formatTime(remainingSeconds),
      style: Theme.of(context).textTheme.displayMedium?.copyWith(
        fontSize: fontSize.sp,
        fontWeight: FontWeight.w600,
        color: hasError ? AppTheme.lightErrorColor : null,
      ),
      // style: TextStyle(
      //   fontSize: fontSize.sp,
      //   fontWeight: FontWeight.w600,
      //   color: hasError ? Colors.red : AppTheme.darkBackgroundColor,
      // ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}
