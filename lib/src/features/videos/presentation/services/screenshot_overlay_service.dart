import 'package:flutter/material.dart';

import '../widgets/screenshot_preview_overlay.dart';

/// Service để quản lý việc hiển thị screenshot overlay
class ScreenshotOverlayService {
  static ScreenshotOverlayService? _instance;
  static ScreenshotOverlayService get instance => _instance ??= ScreenshotOverlayService._();

  ScreenshotOverlayService._();

  OverlayEntry? _currentOverlay;

  /// Hiển thị screenshot preview overlay
  void showScreenshotPreview({
    required BuildContext context,
    required String screenshotPath,
    Duration displayDuration = const Duration(seconds: 5),
  }) {
    try {
      // Kiểm tra context hợp lệ
      if (!context.mounted) {
        return;
      }

      // Kiểm tra Overlay có tồn tại không
      final overlay = Overlay.maybeOf(context);
      if (overlay == null) {
        debugPrint('Không tìm thấy Overlay trong widget tree');
        return;
      }

      // Ẩn overlay hiện tại nếu có
      hideCurrentOverlay();

      // Tạo overlay mới
      _currentOverlay = OverlayEntry(
        builder:
            (context) => ScreenshotPreviewOverlay(
              screenshotPath: screenshotPath,
              displayDuration: displayDuration,
              onDismiss: () {
                hideCurrentOverlay();
              },
            ),
      );

      // Hiển thị overlay
      overlay.insert(_currentOverlay!);
    } catch (e) {
      debugPrint('Lỗi khi hiển thị screenshot overlay: $e');
    }
  }

  /// Ẩn overlay hiện tại
  void hideCurrentOverlay() {
    if (_currentOverlay != null) {
      _currentOverlay!.remove();
      _currentOverlay = null;
    }
  }

  /// Kiểm tra xem có overlay đang hiển thị không
  bool get hasActiveOverlay => _currentOverlay != null;
}
