import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 🔥 Native System PiP Controller Service
/// Controls native Android/iOS Picture-in-Picture mode
class PipControllerService {
  static final PipControllerService instance = PipControllerService._internal();
  PipControllerService._internal();

  static const MethodChannel _channel = MethodChannel('pip_controller');

  /// Callback khi PiP mode changes (được gọi từ native)
  Function(bool isInPipMode)? onPipModeChanged;

  /// Initialize service and setup method call handler
  Future<void> initialize() async {
    _channel.setMethodCallHandler(_handleMethodCall);
    debugPrint('✅ [PipController] Service initialized');
  }

  /// Handle method calls from native
  Future<void> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onPipModeChanged':
        final bool isInPipMode = call.arguments as bool;
        debugPrint('📺 [PipController] PiP mode changed: $isInPipMode');
        onPipModeChanged?.call(isInPipMode);
        break;
      default:
        debugPrint('⚠️ [PipController] Unknown method: ${call.method}');
    }
  }

  /// Check if PiP is supported on this device
  Future<bool> isPiPSupported() async {
    try {
      final bool? supported = await _channel.invokeMethod('isPiPSupported');
      return supported ?? false;
    } catch (e) {
      debugPrint('❌ [PipController] Error checking PiP support: $e');
      return false;
    }
  }

  /// Enable PiP for current screen (LiveViewScreen)
  Future<bool> enablePiP() async {
    try {
      final bool? result = await _channel.invokeMethod('enablePiP');
      debugPrint('✅ [PipController] PiP enabled');
      return result ?? false;
    } catch (e) {
      debugPrint('❌ [PipController] Error enabling PiP: $e');
      return false;
    }
  }

  /// Disable PiP (called when leaving LiveViewScreen)
  Future<bool> disablePiP() async {
    try {
      final bool? result = await _channel.invokeMethod('disablePiP');
      debugPrint('🚫 [PipController] PiP disabled');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }
}
