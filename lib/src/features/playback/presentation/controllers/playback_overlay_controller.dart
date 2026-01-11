/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/playback/presentation/controllers/playback_overlay_controller.dart
///
/// ✅ Mục đích:
/// Quản lý overlay fullscreen cho playback video
///
/// ✅ Chức năng chính:
/// - Hiển thị/ẩn overlay fullscreen
/// - Giữ nguyên AndroidView khi fullscreen
/// - Quản lý orientation và system UI
/// -------------------------------------------------------------------------
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PlaybackOverlayController {
  static PlaybackOverlayController? _instance;
  OverlayEntry? _overlayEntry;

  static PlaybackOverlayController get instance {
    _instance ??= PlaybackOverlayController._internal();
    return _instance!;
  }

  PlaybackOverlayController._internal();

  /// Hiển thị overlay fullscreen
  void showFullscreen({
    required BuildContext context,
    required Widget overlayWidget,
    VoidCallback? onDismiss,
  }) {
    if (_overlayEntry != null) {
      removeFullscreen();
    }

    // Chuyển sang landscape và ẩn system UI
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _overlayEntry = OverlayEntry(
      builder: (_) => WillPopScope(
        onWillPop: () async {
          removeFullscreen();
          onDismiss?.call();
          return false;
        },
        child: overlayWidget,
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  /// Ẩn overlay fullscreen
  void removeFullscreen() {
    _overlayEntry?.remove();
    _overlayEntry = null;

    // Khôi phục orientation và system UI
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
  }

  bool get isFullscreen => _overlayEntry != null;

  void dispose() {
    removeFullscreen();
    _instance = null;
  }
}
