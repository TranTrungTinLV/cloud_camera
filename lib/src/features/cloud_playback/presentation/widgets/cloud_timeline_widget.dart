/// -------------------------------------------------------------------------
/// 📁 File: cloud_timeline_widget.dart
///
/// ✅ Purpose: Native Tuya Timeline widget for cloud playback
/// ✅ Features:
/// - Display cloud video timeline with segments
/// - Handle drag and scroll events
/// - Trigger cloud video seek
/// -------------------------------------------------------------------------
library;

import 'dart:io';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/features/cloud_playback/domain/entities/cloud_playback_entity.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// EagerGestureRecognizer: Always wins gesture competition
class _EagerGestureRecognizer extends OneSequenceGestureRecognizer {
  @override
  void addPointer(PointerDownEvent event) {
    startTrackingPointer(event.pointer);
    resolve(GestureDisposition.accepted);
  }

  @override
  void handleEvent(PointerEvent event) {}

  @override
  String get debugDescription => 'eager';

  @override
  void didStopTrackingLastPointer(int pointer) {}
}

class CloudTimelineWidget extends StatefulWidget {
  final String deviceId;
  final DateTime selectedDate;
  final List<CloudTimePieceEntity> timePieces;
  final double currentTime; // Seconds from start of day
  final ValueChanged<double>? onTimeChanged;
  final ValueChanged<double>? onSeekConfirmed;
  final double height;
  final int unitMode;

  const CloudTimelineWidget({
    super.key,
    required this.deviceId,
    required this.selectedDate,
    required this.timePieces,
    required this.currentTime,
    this.onTimeChanged,
    this.onSeekConfirmed,
    this.height = 100,
    this.unitMode = 60,
  });

  @override
  State<CloudTimelineWidget> createState() => _CloudTimelineWidgetState();
}

class _CloudTimelineWidgetState extends State<CloudTimelineWidget> {
  MethodChannel? _methodChannel;
  bool _isDragging = false;

  @override
  void didUpdateWidget(CloudTimelineWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Update segments if changed
    if (!listEquals(oldWidget.timePieces, widget.timePieces)) {
      _updateSegments();
    }

    // Update date if changed
    if (oldWidget.selectedDate != widget.selectedDate) {
      _updateDate();
    }

    // Update unit mode if changed
    if (oldWidget.unitMode != widget.unitMode) {
      _setUnitMode(widget.unitMode);
    }

    // Update current time if changed and not dragging
    if (oldWidget.currentTime != widget.currentTime && !_isDragging) {
      _setCurrentTime(widget.currentTime);
    }
  }

  void _onPlatformViewCreated(int viewId) {
    _methodChannel = MethodChannel('tuya_timeline_view_$viewId');
    _methodChannel!.setMethodCallHandler(_handleMethodCall);

    // Initial setup
    _updateSegments();
    _updateDate();
    _setCurrentTime(widget.currentTime);
    _setUnitMode(widget.unitMode);
  }

  Future<dynamic> _handleMethodCall(MethodCall call) async {
    try {
      switch (call.method) {
        case 'onDragStart':
          _handleDragStart();
          break;
        case 'onDragEnd':
          _handleDragEnd();
          break;
        case 'onScroll':
          _handleScroll(call.arguments);
          break;
        case 'onScrollEnd':
          _handleScrollEnd(call.arguments);
          break;
        default:
          debugPrint('⚠️ [CloudTimeline] Unhandled method: ${call.method}');
      }
    } catch (e) {
      debugPrint('❌ [CloudTimeline] Error handling method call: $e');
    }
  }

  void _handleDragStart() {
    setState(() {
      _isDragging = true;
    });
  }

  void _handleDragEnd() {
    setState(() {
      _isDragging = false;
    });
  }

  void _handleScroll(dynamic args) {
    if (args is Map) {
      final timeInterval = args['timeInterval'] as double?;
      if (timeInterval != null) {
        widget.onTimeChanged?.call(timeInterval);
      }
    }
  }

  void _handleScrollEnd(dynamic args) {
    if (args is Map) {
      final timeInterval = args['timeInterval'] as double?;
      if (timeInterval != null) {
        widget.onSeekConfirmed?.call(timeInterval);
      }
    }
  }

  Future<void> _updateSegments() async {
    if (_methodChannel == null) return;

    try {
      // Convert CloudTimePieceEntity to segment format for native
      final segments = widget.timePieces.map((piece) {
        return {
          'startTime': piece.startTime,
          'endTime': piece.endTime,
          'recordType': 0, // Cloud recording type
        };
      }).toList();

      await _methodChannel!.invokeMethod('updateSegments', {'segments': segments});
      debugPrint('✅ [CloudTimeline] Updated ${segments.length} segments');
    } catch (e) {
      debugPrint('❌ [CloudTimeline] Error updating segments: $e');
    }
  }

  Future<void> _updateDate() async {
    if (_methodChannel == null) return;

    try {
      await _methodChannel!.invokeMethod('setDate', {
        'timestamp': widget.selectedDate.millisecondsSinceEpoch / 1000,
      });
    } catch (e) {
      debugPrint('❌ [CloudTimeline] Error updating date: $e');
    }
  }

  Future<void> _setCurrentTime(double timeInterval) async {
    if (_methodChannel == null) return;

    try {
      await _methodChannel!.invokeMethod('setCurrentTime', {
        'timeInterval': timeInterval,
        'animated': false,
      });
    } catch (e) {
      debugPrint('❌ [CloudTimeline] Error setting current time: $e');
    }
  }

  Future<void> _setUnitMode(int unitMode) async {
    if (_methodChannel == null) return;

    try {
      await _methodChannel!.invokeMethod('setUnitMode', {'unitMode': unitMode});
    } catch (e) {
      debugPrint('❌ [CloudTimeline] Error setting unit mode: $e');
    }
  }

  Map<String, dynamic> _creationParams() {
    return {
      'deviceId': widget.deviceId,
      'date': widget.selectedDate.millisecondsSinceEpoch / 1000,
      'config': _getDefaultConfig(),
    };
  }

  Map<String, dynamic> _getDefaultConfig() {
    return {
      'spacePerUnit': 60,
      'unitMode': 10,
      'tickMarkColor': '#888888',
      'contentColor': '#007AFF',
      'midLineColor': '#249c5c',
      'bubbleTextColor': '#34eba8',
      'timeHeaderHeight': 10.0,
      'smallRulerHeight': 1.0,
    };
  }

  @override
  Widget build(BuildContext context) {
    if (!Platform.isIOS && !Platform.isAndroid) {
      return Container(
        height: widget.height,
        color: Colors.grey[300],
        child: Center(child: Text(S.of(context)!.unsupport_platform)),
      );
    }

    return SizedBox(
      height: widget.height,
      child: Platform.isIOS
          ? UiKitView(
              viewType: 'tuya_timeline_view',
              creationParams: _creationParams(),
              creationParamsCodec: const StandardMessageCodec(),
              onPlatformViewCreated: _onPlatformViewCreated,
              gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                Factory<_EagerGestureRecognizer>(_EagerGestureRecognizer.new),
              },
            )
          : AndroidView(
              viewType: 'timeline_view',
              creationParams: _creationParams(),
              creationParamsCodec: const StandardMessageCodec(),
              onPlatformViewCreated: _onPlatformViewCreated,
              gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                Factory<_EagerGestureRecognizer>(_EagerGestureRecognizer.new),
              },
            ),
    );
  }

  @override
  void dispose() {
    _methodChannel?.setMethodCallHandler(null);
    super.dispose();
  }
}
