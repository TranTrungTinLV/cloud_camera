/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/videos/presentation/services/optimized_pip_manager.dart
///
/// ✅ Purpose: Comprehensive PiP manager with platform-specific optimizations
/// ✅ Features:
/// - Platform-specific configuration (Android/iOS)
/// - Proper lifecycle management (setup → start → stop → dispose)
/// - State monitoring with callbacks
/// - Error handling
/// - Auto-enter mode support
/// - Resource cleanup
/// -------------------------------------------------------------------------

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pip/pip.dart';

/// PiP state enum for internal tracking
enum PipManagerState {
  inactive,
  initializing,
  active,
  failed,
}

/// Configuration for PiP
class PipConfig {
  // Common
  final bool autoEnterEnabled;
  
  // Android specific
  final int aspectRatioX;
  final int aspectRatioY;
  final bool seamlessResizeEnabled;
  
  // iOS specific
  final int? contentView;
  final int? sourceContentView;
  final int preferredContentWidth;
  final int preferredContentHeight;
  final int controlStyle; // 0: all controls, 1: no forward/back, 2: minimal (recommended), 3: no controls

  const PipConfig({
    this.autoEnterEnabled = false,
    // Android defaults
    this.aspectRatioX = 16,
    this.aspectRatioY = 9,
    this.seamlessResizeEnabled = true,
    // iOS defaults
    this.contentView,
    this.sourceContentView,
    this.preferredContentWidth = 480,
    this.preferredContentHeight = 270,
    this.controlStyle = 2, // Recommended: hide play/pause and progress bar
  });

  /// Get platform-specific PipOptions
  PipOptions toPipOptions() {
    if (Platform.isAndroid) {
      return PipOptions(
        autoEnterEnabled: autoEnterEnabled,
        aspectRatioX: aspectRatioX,
        aspectRatioY: aspectRatioY,
        seamlessResizeEnabled: seamlessResizeEnabled,
      );
    } else if (Platform.isIOS) {
      return PipOptions(
        autoEnterEnabled: autoEnterEnabled,
        contentView: contentView,
        sourceContentView: sourceContentView,
        preferredContentWidth: preferredContentWidth,
        preferredContentHeight: preferredContentHeight,
        controlStyle: controlStyle,
      );
    }
    return PipOptions();
  }
}

/// Optimized PiP Manager - Singleton
class OptimizedPipManager {
  static final OptimizedPipManager _instance = OptimizedPipManager._internal();
  static OptimizedPipManager get instance => _instance;
  
  OptimizedPipManager._internal();

  // Core
  final Pip _pip = Pip();
  PipManagerState _state = PipManagerState.inactive;
  PipConfig? _config;
  
  // State callbacks
  VoidCallback? _onPipStarted;
  VoidCallback? _onPipStopped;
  void Function(String error)? _onPipFailed;
  
  // Getters
  bool get isActive => _state == PipManagerState.active;
  bool get isSupported => _pip.isSupported() as bool? ?? false;
  PipManagerState get state => _state;

  /// Initialize PiP with configuration
  Future<bool> initialize({
    required PipConfig config,
    VoidCallback? onPipStarted,
    VoidCallback? onPipStopped,
    void Function(String error)? onPipFailed,
  }) async {
    try {
      // 1. Check device support
      final supported = await _pip.isSupported();
      if (!supported) {
        debugPrint('⚠️ [PiP] Device does not support PiP');
        return false;
      }

      // 2. Save config and callbacks
      _config = config;
      _onPipStarted = onPipStarted;
      _onPipStopped = onPipStopped;
      _onPipFailed = onPipFailed;

      // 3. Setup with platform-specific options
      _state = PipManagerState.initializing;
      final setupSuccess = await _pip.setup(config.toPipOptions());
      
      if (!setupSuccess) {
        _state = PipManagerState.failed;
        debugPrint('❌ [PiP] Setup failed');
        _onPipFailed?.call('Setup failed');
        return false;
      }

      // 4. Register state observer
      await _pip.registerStateChangedObserver(
        PipStateChangedObserver(
          onPipStateChanged: _handleStateChange,
        ),
      );

      debugPrint('✅ [PiP] Initialized successfully');
      return true;
    } catch (e) {
      _state = PipManagerState.failed;
      debugPrint('❌ [PiP] Initialize error: $e');
      _onPipFailed?.call(e.toString());
      return false;
    }
  }

  /// Start PiP mode
  Future<bool> startPiP() async {
    try {
      // Validate state
      if (_state == PipManagerState.active) {
        debugPrint('⚠️ [PiP] Already active');
        return true;
      }

      if (_config == null) {
        debugPrint('❌ [PiP] Not initialized. Call initialize() first');
        return false;
      }

      // Check if already in PiP
      final isAlreadyActive = await _pip.isActived();
      if (isAlreadyActive) {
        _state = PipManagerState.active;
        return true;
      }

      // Start PiP
      final success = await _pip.start();
      
      if (success) {
        _state = PipManagerState.active;
        debugPrint('✅ [PiP] Started successfully');
        _onPipStarted?.call();
        return true;
      } else {
        _state = PipManagerState.failed;
        debugPrint('❌ [PiP] Start failed');
        _onPipFailed?.call('Start failed');
        return false;
      }
    } catch (e) {
      _state = PipManagerState.failed;
      debugPrint('❌ [PiP] Start error: $e');
      _onPipFailed?.call(e.toString());
      return false;
    }
  }

  /// Stop PiP mode
  Future<void> stopPiP() async {
    try {
      if (_state != PipManagerState.active) {
        debugPrint('⚠️ [PiP] Not active, nothing to stop');
        return;
      }

      await _pip.stop();
      _state = PipManagerState.inactive;
      debugPrint('✅ [PiP] Stopped successfully');
      _onPipStopped?.call();
    } catch (e) {
      debugPrint('❌ [PiP] Stop error: $e');
      _onPipFailed?.call(e.toString());
    }
  }

  /// Dispose PiP resources
  Future<void> dispose() async {
    try {
      // Stop if active
      if (_state == PipManagerState.active) {
        await stopPiP();
      }

      // Unregister observer
      await _pip.unregisterStateChangedObserver();

      // Dispose PiP
      await _pip.dispose();

      // Clear state
      _state = PipManagerState.inactive;
      _config = null;
      _onPipStarted = null;
      _onPipStopped = null;
      _onPipFailed = null;

      debugPrint('✅ [PiP] Disposed successfully');
    } catch (e) {
      debugPrint('❌ [PiP] Dispose error: $e');
    }
  }

  /// Handle state changes from observer
  void _handleStateChange(PipState state, String? error) {
    switch (state) {
      case PipState.pipStateStarted:
        _state = PipManagerState.active;
        debugPrint('📺 [PiP] State: Started');
        _onPipStarted?.call();
        break;
        
      case PipState.pipStateStopped:
        _state = PipManagerState.inactive;
        debugPrint('⏹️ [PiP] State: Stopped');
        _onPipStopped?.call();
        break;
        
      case PipState.pipStateFailed:
        _state = PipManagerState.failed;
        debugPrint('❌ [PiP] State: Failed - $error');
        _onPipFailed?.call(error ?? 'Unknown error');
        break;
    }
  }

  /// Check if auto-enter is supported
  Future<bool> isAutoEnterSupported() async {
    try {
      return await _pip.isAutoEnterSupported();
    } catch (e) {
      debugPrint('❌ [PiP] isAutoEnterSupported error: $e');
      return false;
    }
  }

  /// Update configuration (requires re-setup)
  Future<bool> updateConfig(PipConfig config) async {
    try {
      _config = config;
      final success = await _pip.setup(config.toPipOptions());
      
      if (success) {
        debugPrint('✅ [PiP] Config updated');
        return true;
      } else {
        debugPrint('❌ [PiP] Config update failed');
        return false;
      }
    } catch (e) {
      debugPrint('❌ [PiP] updateConfig error: $e');
      return false;
    }
  }
}
