import 'dart:async';
import 'package:flutter/material.dart';

/// Service to track app initialization state
/// Use this to wait for app to be fully ready before performing navigation
class AppReadinessService {
  static final AppReadinessService _instance = AppReadinessService._internal();
  factory AppReadinessService() => _instance;
  AppReadinessService._internal();

  final Completer<void> _appReadyCompleter = Completer<void>();
  bool _isReady = false;

  /// Returns true if app is fully initialized
  bool get isReady => _isReady;

  /// Future that completes when app is fully initialized
  Future<void> get onReady => _appReadyCompleter.future;

  /// Call this when app is fully initialized (after first frame is rendered)
  void markAsReady() {
    if (!_isReady) {
      _isReady = true;
      if (!_appReadyCompleter.isCompleted) {
        _appReadyCompleter.complete();
        debugPrint('✅ [AppReadinessService] App is now ready for navigation');
      }
    }
  }
}
