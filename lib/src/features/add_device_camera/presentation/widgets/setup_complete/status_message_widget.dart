import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StatusMessageWidget extends StatelessWidget {
  final String message;
  final bool isCompleted;
  final bool hasError;

  const StatusMessageWidget({super.key, required this.message, required this.isCompleted, required this.hasError});

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: TextStyle(fontSize: 14.sp, color: _getTextColor(), height: 1.5),
      textAlign: TextAlign.center,
    );
  }

  Color _getTextColor() {
    if (hasError) return Colors.red;
    if (isCompleted) return AppTheme.lightSecondButtonColor;
    return AppTheme.lightSecondButtonColor;
  }
}
