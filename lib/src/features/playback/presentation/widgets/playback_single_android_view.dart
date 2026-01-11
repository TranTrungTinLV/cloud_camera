/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/playback/presentation/widgets/playback_single_android_view.dart
///
/// ✅ Mục đích:
/// Singleton AndroidView manager - duy trì một AndroidView duy nhất cho cả normal và fullscreen
///
/// ✅ Chức năng chính:
/// - Tạo và quản lý một AndroidView singleton
/// - Hỗ trợ chuyển đổi giữa normal và fullscreen mode
/// - Giữ nguyên playback state khi chuyển mode
/// -------------------------------------------------------------------------
library;

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PlaybackSingleAndroidView extends StatefulWidget {
  final String deviceId;
  final int channel;
  final DateTime selectedDate;
  final bool autoStart;
  final VoidCallback? onNativeViewCreated;

  const PlaybackSingleAndroidView({
    super.key,
    required this.deviceId,
    required this.channel,
    required this.selectedDate,
    this.autoStart = false,
    this.onNativeViewCreated,
  });

  @override
  State<PlaybackSingleAndroidView> createState() => _PlaybackSingleAndroidViewState();
}

class _PlaybackSingleAndroidViewState extends State<PlaybackSingleAndroidView> {
  static Widget? _sharedAndroidView;
  static String? _currentDeviceId;
  static DateTime? _currentDate;
  bool _isViewReady = false;

  @override
  void initState() {
    super.initState();
    _initializeOrReuseAndroidView();
  }

  void _initializeOrReuseAndroidView() {
    // Check if we need to create a new AndroidView or can reuse existing one
    final needNewView =
        _sharedAndroidView == null || _currentDeviceId != widget.deviceId || _currentDate != widget.selectedDate;

    if (needNewView) {
      debugPrint('🎬 Creating new AndroidView for ${widget.deviceId}');
      _createAndroidView();
    } else {
      debugPrint('♻️ Reusing existing AndroidView for ${widget.deviceId}');
      // Reuse existing view
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) {
          setState(() => _isViewReady = true);
          widget.onNativeViewCreated?.call();
        }
      });
    }
  }

  void _createAndroidView() {
    final creationParams = {
      'devId': widget.deviceId,
      'mode': 'playback',
      'showLogo': false,
      'channel': widget.channel,
      'year': widget.selectedDate.year,
      'month': widget.selectedDate.month,
      'day': widget.selectedDate.day,
      'autoStart': widget.autoStart,
    };

    _currentDeviceId = widget.deviceId;
    _currentDate = widget.selectedDate;

    _sharedAndroidView =
        Platform.isAndroid
            ? AndroidView(
              
              viewType: 'tuya_camera_view',
              creationParams: creationParams,
              creationParamsCodec: const StandardMessageCodec(),
              // Enable gestures for pinch zoom
              gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                Factory<ScaleGestureRecognizer>(() => ScaleGestureRecognizer()),
                Factory<PanGestureRecognizer>(() => PanGestureRecognizer()),
                Factory<TapGestureRecognizer>(() => TapGestureRecognizer()),
              },
              onPlatformViewCreated: (int viewId) {
                debugPrint('✅ AndroidView created with ID: $viewId');
                if (mounted) {
                  setState(() => _isViewReady = true);
                  widget.onNativeViewCreated?.call();
                }
              },
            )
            : UiKitView(
              viewType: 'tuya_playback_view',
              layoutDirection: TextDirection.ltr,
              creationParams: creationParams,
              creationParamsCodec: const StandardMessageCodec(),
              onPlatformViewCreated: (int viewId) {
                debugPrint('✅ iOS View created with ID: $viewId');
                if (mounted) {
                  setState(() => _isViewReady = true);
                  widget.onNativeViewCreated?.call();
                }
              },
            );
  }

  @override
  Widget build(BuildContext context) {
    if (_sharedAndroidView == null) {
      return Container(color: Colors.black, child: const Center(child: CircularProgressIndicator(color: Colors.white)));
    }

    return AnimatedOpacity(
      opacity: _isViewReady ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      child: _sharedAndroidView!,
    );
  }

  /// Static method to get the current shared AndroidView
  static Widget? getSharedView() => _sharedAndroidView;

  /// Static method to clear the shared view (call when disposing)
  static void clearSharedView() {
    debugPrint('🗑️ Clearing shared AndroidView');
    _sharedAndroidView = null;
    _currentDeviceId = null;
    _currentDate = null;
  }

  @override
  void dispose() {
    // Don't clear the shared view on dispose if we're just changing screens
    // Only clear it when completely done with playback
    super.dispose();
  }
}
