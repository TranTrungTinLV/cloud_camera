/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/playback/presentation/widgets/tuya_timeline_widget.dart
///
/// ✅ Purpose: Native Tuya Timeline widget using iOS ThingTimelineView
/// ✅ Main features:
/// - Display video timeline with segments
/// - Handle drag and scroll events
/// - Support time selection
/// - Native iOS rendering for smooth performance
/// -------------------------------------------------------------------------
library;

import 'dart:io';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/features/playback/domain/entities/playback_entity.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 🔥 EagerGestureRecognizer: Always wins gesture competition
/// This ensures native timeline view receives ALL touch events
/// without being intercepted by parent scroll widgets (TabView, SingleChildScrollView)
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

class TuyaTimelineWidget extends StatefulWidget {
  final String deviceId;
  final DateTime selectedDate;
  final List<PlaybackListEntity> segments;
  final double currentTime; // Seconds from start of day
  final ValueChanged<double>? onTimeChanged;
  final ValueChanged<double>? onSeekConfirmed;
  final ValueChanged<int>? onUnitModeChanged; // Callback when unit mode changes
  final double height;
  final int unitMode; // Current unit mode (60, 600, 1800)

  // Timeline configuration
  final Map<String, dynamic>? config;

  const TuyaTimelineWidget({
    super.key,
    required this.deviceId,
    required this.selectedDate,
    required this.segments,
    required this.currentTime,
    this.onTimeChanged,
    this.onSeekConfirmed,
    this.onUnitModeChanged,
    this.height = 100,
    this.unitMode = 60,
    this.config,
  });

  @override
  State<TuyaTimelineWidget> createState() => _TuyaTimelineWidgetState();
}

class _TuyaTimelineWidgetState extends State<TuyaTimelineWidget> {
  MethodChannel? _methodChannel;
  bool _isDragging = false;
  final double _lastLoggedTime = -999; // Track last logged time to reduce spam

  @override
  void didUpdateWidget(TuyaTimelineWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Update segments if changed
    if (!listEquals(oldWidget.segments, widget.segments)) {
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
      _setCurrentTime(widget.currentTime, animated: false);
    }
  }

  void _onPlatformViewCreated(int viewId) {
    _methodChannel = MethodChannel('tuya_timeline_view_$viewId');
    _methodChannel!.setMethodCallHandler(_handleMethodCall);

    // Initial setup
    _updateSegments();
    _updateDate();
    _setCurrentTime(widget.currentTime, animated: false);
    _setUnitMode(widget.unitMode);
  }

  Future<dynamic> _handleMethodCall(MethodCall call) async {
    try {
      switch (call.method) {
        case 'onDragStart':
          _handleDragStart(call.arguments);
          break;
        case 'onDragEnd':
          _handleDragEnd(call.arguments);
          break;
        case 'onScroll':
          _handleScroll(call.arguments);
          break;
        case 'onScrollEnd':
          _handleScrollEnd(call.arguments);
          break;
        case 'onScaleChange':
          _handleScaleChange(call.arguments);
          break;
        default:
          debugPrint('⚠️ [TuyaTimeline] Unhandled method: ${call.method}');
      }
    } catch (e) {
      debugPrint('❌ [TuyaTimeline] Error handling method call: $e');
    }
  }

  void _handleDragStart(dynamic args) {
    setState(() {
      _isDragging = true;
    });
  }

  void _handleDragEnd(dynamic args) {
    setState(() {
      _isDragging = false;
    });
  }

  void _handleScroll(dynamic args) {
    if (args is Map) {
      final timeInterval = args['timeInterval'] as double?;

      if (timeInterval != null) {
        // Notify parent about time change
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

  void _handleScaleChange(dynamic args) {
    if (args is Map) {
      final unitMode = args['unitMode'] as int?;
      if (unitMode != null) {
        // Notify parent để update UI buttons
        widget.onUnitModeChanged?.call(unitMode);
      }
    }
  }

  Future<void> _updateSegments() async {
    if (_methodChannel == null) return;

    try {
      // Convert PlaybackListEntity to segment format for native
      final segments =
          widget.segments.map((segment) {
            return {
              'startTime': segment.startTime.millisecondsSinceEpoch / 1000,
              'endTime': segment.endTime.millisecondsSinceEpoch / 1000,
              'recordType': segment.recordType,
            };
          }).toList();

      await _methodChannel!.invokeMethod('updateSegments', {'segments': segments});
    } catch (e) {
      debugPrint('❌ [TuyaTimeline] Error updating segments: $e');
    }
  }

  Future<void> _updateDate() async {
    if (_methodChannel == null) return;

    try {
      await _methodChannel!.invokeMethod('setDate', {'timestamp': widget.selectedDate.millisecondsSinceEpoch / 1000});
    } catch (e) {
      debugPrint('❌ [TuyaTimeline] Error updating date: $e');
    }
  }

  Future<void> _setCurrentTime(double timeInterval, {bool animated = false}) async {
    if (_methodChannel == null) return;

    try {
      await _methodChannel!.invokeMethod('setCurrentTime', {'timeInterval': timeInterval, 'animated': animated});

      // // Only log if time changed by at least 10 seconds to reduce spam
      // if ((timeInterval - _lastLoggedTime).abs() >= 10) {
      //   final hours = (timeInterval ~/ 3600).toString().padLeft(2, '0');
      //   final minutes = ((timeInterval % 3600) ~/ 60).toString().padLeft(2, '0');
      //   final seconds = (timeInterval % 60).toInt().toString().padLeft(2, '0');
      //   _lastLoggedTime = timeInterval;
      // }
    } catch (e) {
      debugPrint('❌ [TuyaTimeline] Error setting current time: $e');
    }
  }

  Future<void> _setUnitMode(int unitMode) async {
    if (_methodChannel == null) return;

    try {
      await _methodChannel!.invokeMethod('setUnitMode', {'unitMode': unitMode});
    } catch (e) {
      debugPrint('❌ [TuyaTimeline] Error setting unit mode: $e');
    }
  }

  Future<void> enableSelectionMode({int minLength = 10, int maxLength = 300}) async {
    if (_methodChannel == null) return;

    try {
      await _methodChannel!.invokeMethod('enableSelectionMode', {'minLength': minLength, 'maxLength': maxLength});
      debugPrint('✅ [TuyaTimeline] Selection mode enabled (min: ${minLength}s, max: ${maxLength}s)');
    } catch (e) {
      debugPrint('❌ [TuyaTimeline] Error enabling selection mode: $e');
    }
  }

  Future<void> disableSelectionMode() async {
    if (_methodChannel == null) return;

    try {
      await _methodChannel!.invokeMethod('disableSelectionMode');
      debugPrint('✅ [TuyaTimeline] Selection mode disabled');
    } catch (e) {
      debugPrint('❌ [TuyaTimeline] Error disabling selection mode: $e');
    }
  }

  Future<Map<String, dynamic>?> finishSelection() async {
    if (_methodChannel == null) return null;

    try {
      final result = await _methodChannel!.invokeMethod('finishSelection');
      debugPrint('✅ [TuyaTimeline] Selection finished: $result');
      return Map<String, dynamic>.from(result as Map);
    } catch (e) {
      debugPrint('❌ [TuyaTimeline] Error finishing selection: $e');
      return null;
    }
  }

  Map<String, dynamic> _creationParams() {
    return {
      'deviceId': widget.deviceId,
      'date': widget.selectedDate.millisecondsSinceEpoch / 1000,
      'config': widget.config ?? _getDefaultConfig(),
    };
  }

  @override
  Widget build(BuildContext context) {
    // Only support iOS for now
    if (!Platform.isIOS && !Platform.isAndroid) {
      return Container(
        height: widget.height,
        color: Colors.grey[300],
        child: Center(child: Text(S.of(context)!.unsupport_platform)),
      );
    }

    // Only log occasionally during build to reduce spam (every 30 seconds)
    widget.currentTime.toInt();

    return SizedBox(
      height: widget.height,
      child:
          Platform.isIOS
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

  Map<String, dynamic> _getDefaultConfig() {
    return {
      'spacePerUnit': 60,
      'unitMode': 10, // 60 seconds per unit
      'tickMarkColor': '#888888', //màu của thanh xung quanh
      'contentColor': '#007AFF',
      'midLineColor': '#249c5c',
      'bubbleTextColor': '#34eba8',
      // 'showTimeText': true,
      // 'showShortMark': true,
      'timeHeaderHeight': 10.0,
      'smallRulerHeight': 1.0,
    };
  }

  @override
  void dispose() {
    _methodChannel?.setMethodCallHandler(null);
    super.dispose();
  }
}
