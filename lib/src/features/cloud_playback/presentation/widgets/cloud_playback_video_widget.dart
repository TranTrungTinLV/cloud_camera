import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CloudPlaybackVideoWidget extends StatefulWidget {
  final String deviceId;
  final double? width;
  final double? height;
  final BoxFit fit;
  final bool isFullscreen;

  const CloudPlaybackVideoWidget({
    super.key,
    required this.deviceId,
    this.width,
    this.height,
    this.fit = BoxFit.cover, // Changed from contain to cover to fill space
    this.isFullscreen = false,
  });

  @override
  State<CloudPlaybackVideoWidget> createState() => _CloudPlaybackVideoWidgetState();
}

class _CloudPlaybackVideoWidgetState extends State<CloudPlaybackVideoWidget> {
  MethodChannel? _methodChannel;

  @override
  void didUpdateWidget(CloudPlaybackVideoWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // ✅ CRITICAL: Refresh layout when fullscreen state changes
    if (oldWidget.isFullscreen != widget.isFullscreen) {
      _refreshView();
    }
  }

  void _refreshView() {
    if (_methodChannel != null) {
      try {
        _methodChannel!.invokeMethod('refreshView');
      } catch (e) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewType = 'tuya_cloud_playback_view';
    final creationParams = {'deviceId': widget.deviceId, 'devId': widget.deviceId};

    return RepaintBoundary(
      child: SizedBox(
        width: widget.width ?? double.infinity,
        height: widget.height ?? 200,
        child:
            Platform.isIOS
                ? UiKitView(
                  key: ValueKey('cloud_${widget.deviceId}'), // Stable key - doesn't change on resize
                  viewType: viewType,
                  creationParams: creationParams,
                  creationParamsCodec: const StandardMessageCodec(),
                  onPlatformViewCreated: _onPlatformViewCreated,
                )
                : AndroidView(
                  key: ValueKey('cloud_${widget.deviceId}'), // Stable key - doesn't change on resize
                  viewType: viewType,
                  layoutDirection: TextDirection.ltr,
                  creationParams: creationParams,
                  creationParamsCodec: const StandardMessageCodec(),
                  onPlatformViewCreated: _onPlatformViewCreated,
                  // 🔥 Enable Hybrid Composition for better performance
                  gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
                ),
      ),
    );
  }

  void _onPlatformViewCreated(int viewId) {
    _methodChannel = MethodChannel('tuya_cloud_playback_view_$viewId');
  }
}
