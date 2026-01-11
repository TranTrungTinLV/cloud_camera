import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ToastMessage {
  static void showDevToast({required String message, required BuildContext context}) {
    Fluttertoast.showToast(
      msg: message,
      backgroundColor: AppTheme.lightTextColor,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      textColor: AppTheme.lightSurfaceColor, // hoặc AppTheme.lightSurfaceColor
    );
  }

  static void showErrorToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      backgroundColor: AppTheme.lightErrorColor,
      gravity: ToastGravity.BOTTOM,
      textColor: AppTheme.lightSurfaceColor, // hoặc AppTheme.lightSurfaceColor
    );
  }

  static void showSuccessToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      backgroundColor: Colors.green,
      gravity: ToastGravity.BOTTOM,
      textColor: AppTheme.lightSurfaceColor,
    );
  }
}
