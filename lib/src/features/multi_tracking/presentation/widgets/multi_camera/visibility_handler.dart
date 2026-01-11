import 'package:camera_app/src/config/injection_container.dart';
import 'package:camera_app/src/features/multi_tracking/domain/usecases/multi_camera/multi_camera_usecases.dart';
import 'package:flutter/material.dart';

/// Handler xử lý visibility changes cho camera items
class VisibilityHandler {
  static void handleVisibilityChanged(String deviceId, bool isVisible) {
    final useCases = sl<MultiCameraUseCases>();

    if (isVisible) {
      debugPrint('▶️ [Visibility] Starting preview for $deviceId (P2P connected)');
      useCases.startPreview(deviceId);
    } else {
      debugPrint('⏸️ [Visibility] Stopping preview for $deviceId (keeping P2P)');
      useCases.stopPreview(deviceId);
    }
  }
}
