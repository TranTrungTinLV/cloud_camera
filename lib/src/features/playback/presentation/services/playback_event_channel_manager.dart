import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Singleton EventChannel Manager để tránh multiple instances
class PlaybackEventChannelManager {
  static final PlaybackEventChannelManager _instance = PlaybackEventChannelManager._internal();

  factory PlaybackEventChannelManager() => _instance;

  PlaybackEventChannelManager._internal();

  static const _eventChannel = EventChannel('tuya_playback_event');
  StreamSubscription? _subscription;
  final Set<Function(dynamic)> _listeners = {};

  void addListener(Function(dynamic) listener) {
    _listeners.add(listener);

    // Chỉ tạo subscription khi có listener đầu tiên
    if (_listeners.length == 1 && _subscription == null) {
      _startListening();
    }
  }

  void removeListener(Function(dynamic) listener) {
    _listeners.remove(listener);

    // Hủy subscription khi không còn listener nào
    if (_listeners.isEmpty) {
      _stopListening();
    }
  }

  void _startListening() {
    _subscription = _eventChannel.receiveBroadcastStream().listen(
      (event) {
        // Normalize event data to Map<String, dynamic>
        final Map<String, dynamic> normalizedEvent;
        try {
          if (event is Map<String, dynamic>) {
            normalizedEvent = event;
          } else if (event is Map) {
            normalizedEvent = Map<String, dynamic>.from(event);
          } else {
            debugPrint("❌ [EventChannelManager] Invalid event type, skipping: ${event.runtimeType}");
            return;
          }
        } catch (e) {
          return;
        }
        // Broadcast normalized event to all listeners
        for (final listener in _listeners) {
          try {
            listener(normalizedEvent);
          } catch (e) {
            debugPrint("❌ [EventChannelManager] Error in listener: $e");
          }
        }
      },
      onError: (e) {
        // Broadcast error event to all listeners
        final errorEvent = {'event': 'error', 'error': e.toString()};
        for (final listener in _listeners) {
          try {
            listener(errorEvent);
          } catch (e) {
            debugPrint("❌ [EventChannelManager] Error broadcasting error: $e");
          }
        }
      },
      onDone: () {
        debugPrint("📡 [EventChannelManager] EventChannel done");
      },
      cancelOnError: false,
    );
  }

  void _stopListening() {
    _subscription?.cancel();
    _subscription = null;
  }

  void forceCleanup() {
    _listeners.clear();
    _stopListening();
  }
}
