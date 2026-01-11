import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CloudPlaybackEventChannelManager {
  static const _eventChannel = EventChannel('tuya_cloud_playback_event');

  StreamSubscription? _subscription;
  Function(Map<String, dynamic>)? _onEvent;

  void startListening({required Function(Map<String, dynamic>) onEvent}) {
    _onEvent = onEvent;
    _subscription = _eventChannel.receiveBroadcastStream().listen(
      (event) {
        if (event is Map && _onEvent != null) {
          _onEvent!(Map<String, dynamic>.from(event));
        }
      },
      onError: (error) {
        debugPrint('Cloud playback event error: $error');
      },
    );
  }

  void stopListening() {
    _subscription?.cancel();
    _subscription = null;
    _onEvent = null;
  }
}
