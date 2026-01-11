import 'package:camera_app/generated/l10n.dart';
import 'package:flutter/material.dart';

class ErrorViewWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorViewWidget({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 48, color: Colors.grey),
          SizedBox(height: 16),
          Text(S.of(context)!.error_occurred, style: TextStyle(fontSize: 16)),
          SizedBox(height: 8),
          Text(message, style: TextStyle(fontSize: 14, color: Colors.grey)),
          SizedBox(height: 16),
          ElevatedButton(onPressed: onRetry, child: Text(S.of(context)!.retry)),
        ],
      ),
    );
  }
}
