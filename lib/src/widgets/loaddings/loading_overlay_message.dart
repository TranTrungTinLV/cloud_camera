import 'package:flutter/material.dart';

/// Simple loading overlay with semi-transparent background and orange spinner
/// Used to indicate loading state across the application
class LoadingOverlayMessageWidget extends StatelessWidget {
  final Color? backgroundColor;
  final Color? spinnerColor;

  const LoadingOverlayMessageWidget({super.key, this.backgroundColor, this.spinnerColor});
  @override
  Widget build(BuildContext context) {
    return Container(
      child: Center(
        child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(spinnerColor ?? Colors.orange)),
      ),
    );
  }
}
