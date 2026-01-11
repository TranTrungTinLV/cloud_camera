import 'dart:async';

import 'package:camera_app/src/config/injection_container.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/video_stream_model.dart';

abstract class VideoDataSource {
  Future<VideoStreamModel> openStream(String devId, {int timeout = 8000000000000}); // ✅ 15s cho 4G camera
  Future<bool> closeStream();

  // Multi-view support
  Future<bool> checkMultiViewSupport(String deviceId);
  Future<bool> swapVideoStreams();
}

class MockVideoDataSource implements VideoDataSource {
  static const _method = MethodChannel('tuya_camera_method');
  static const _event = EventChannel('tuya_camera_event');
  static const _multiEvent = EventChannel('tuya_multi_camera_events');

  StreamSubscription? _streamSub;
  StreamSubscription? _multiStreamSub;
  bool _isStreaming = false;

  // ✅ Debounce để tránh gửi lỗi liên tục
  String? _lastErrorMessage;
  DateTime? _lastErrorTime;
  static const _errorDebounceMs = 2000; // Không gửi lỗi giống nhau trong 2 giây

  @override
  Future<VideoStreamModel> openStream(String devId, {int timeout = 1500000000}) async {
    // ✅ Reset error state khi mở stream mới
    _lastErrorMessage = null;
    _lastErrorTime = null;

    // ✅ 15s cho 4G camera
    await _streamSub?.cancel();
    await _multiStreamSub?.cancel();

    final completer = Completer<VideoStreamModel>();
    bool completed = false;
    void completeOnce() {
      if (!completed) {
        completed = true;
        if (!completer.isCompleted) {
          completer.complete(VideoStreamModel(deviceId: devId));
        }
      }
    }

    // 1. Lắng nghe native "live_started" từ single camera channel
    _streamSub = _event.receiveBroadcastStream(devId).listen((event) {
      // 🔥 FIX: Always handle events - reconnection events come after completed
      _handleNativeEvent(event, devId, completed ? () {} : completeOnce);
    });

    // 2. Lắng nghe native events từ multi-camera channel (cho iOS multi-lens)
    _multiStreamSub = _multiEvent.receiveBroadcastStream().listen((event) {
      // 🔥 FIX: Always handle events - reconnection events come after completed
      _handleNativeEvent(event, devId, completed ? () {} : completeOnce);
    });

    // ✅ FIX: Sử dụng timeout parameter
    final timeoutDuration = Duration(milliseconds: timeout);

    // ⛑️ Fallback timeout phòng khi thiếu event
    Future.delayed(timeoutDuration, () {
      if (!completed) {
        debugPrint('⏱️ live_started timeout after ${timeout}ms, continue anyway');
        completeOnce();
      }
    });

    return completer.future;
  }

  void _handleNativeEvent(dynamic event, String devId, VoidCallback onStarted) {
    debugPrint('🔄 [FLUTTER] Raw native event received: $event, listening for devId=$devId');
    if (event is Map) {
      final ev = event['event'];
      final eDevId = (event['devId'] ?? event['deviceId'])?.toString();

      debugPrint('🔄 [FLUTTER] Parsed event: ev=$ev, eDevId=$eDevId, expected devId=$devId');
      if (eDevId != null && eDevId != devId) {
        debugPrint('🔄 [FLUTTER] Skipping event - devId mismatch');
        return;
      }

      // ⛔ NHẬN LỖI - Cải thiện hiển thị rõ ràng
      if (ev == "live_error" || ev == "error") {
        final code = event["code"] ?? event["errorCode"];
        final message = event["message"] ?? event["errorMessage"];
        String errorMessage;
        if (code != null && message != null) {
          errorMessage = "($code) $message";
        } else if (code != null) {
          errorMessage = "(code: $code)";
        } else if (message != null) {
          errorMessage = message.toString();
        } else {
          errorMessage = "connection_error";
        }

        // ✅ Debounce: Không gửi lỗi giống nhau trong khoảng thời gian ngắn
        final now = DateTime.now();
        if (_lastErrorMessage == errorMessage &&
            _lastErrorTime != null &&
            now.difference(_lastErrorTime!).inMilliseconds < _errorDebounceMs) {
          debugPrint('⚠️ [MockVideoDataSource] Debounced duplicate error: $errorMessage');
          return;
        }

        _lastErrorMessage = errorMessage;
        _lastErrorTime = now;

        sl<VideoControlsBloc>().add(VideoStreamErrorEvent(errorMessage));
      }

      // ✅ NHẬN KHỞI CHẠY (Hỗ trợ cả live_started và previewStarted)
      if (ev == 'live_started' || ev == 'previewStarted') {
        debugPrint('✔️ Stream started ($ev) for $devId');
        // ✅ Reset error state khi stream khởi động thành công
        _lastErrorMessage = null;
        _lastErrorTime = null;
        sl<VideoControlsBloc>().add(const FirstFrameRenderedEvent());
        onStarted();
      }
      // 🔥 AUTO-RECONNECT: Handle reconnection events
      if (ev == 'live_reconnecting') {
        final reason = event['reason']?.toString() ?? 'Connection lost';
        final attempt = (event['attempt'] as num?)?.toInt() ?? 1;
        final maxAttempts = (event['maxAttempts'] as num?)?.toInt() ?? 5;
        debugPrint('🔄 [FLUTTER] Live reconnecting event received: reason=$reason, attempt=$attempt/$maxAttempts, devId=$eDevId');
        sl<VideoControlsBloc>().add(LiveReconnectingEvent(
          reason: reason,
          attempt: attempt,
          maxAttempts: maxAttempts,
        ));
        debugPrint('🔄 [FLUTTER] LiveReconnectingEvent dispatched to BLoC');
      }

      if (ev == 'live_reconnected') {
        debugPrint('✅ Live reconnected');
        sl<VideoControlsBloc>().add(const LiveReconnectedEvent());
      }

      if (ev == 'live_connection_failed') {
        final message = event['message']?.toString() ?? 'Connection failed';
        debugPrint('❌ Live connection failed: $message');
        sl<VideoControlsBloc>().add(LiveConnectionFailedEvent(message));
      }
    }
  }

  @override
  Future<bool> closeStream() async {
    debugPrint('🛑 [MockVideoDataSource] closeStream called');

    // 1. Cancel event listener (sẽ trigger onCancel ở native)
    await _streamSub?.cancel();
    _streamSub = null;
    _isStreaming = false;

    debugPrint('✅ [MockVideoDataSource] Stream closed');
    return true;
  }

  @override
  Future<bool> checkMultiViewSupport(String deviceId) async {
    try {
      final result = await _method.invokeMethod<Map>('checkMultiViewSupport', {'deviceId': deviceId});

      final isSupported = result?['isSupported'] as bool? ?? false;
      debugPrint('🎥 [MockVideoDataSource] Multi-view support: $isSupported');
      return isSupported;
    } catch (e) {
      debugPrint('❌ [MockVideoDataSource] Failed to check multi-view support: $e');
      return false;
    }
  }

  @override
  Future<bool> swapVideoStreams() async {
    // TODO: Implement khi native đã support multi-view đầy đủ
    debugPrint('⚠️ [MockVideoDataSource] swapVideoStreams not implemented yet');
    return false;
  }
}
