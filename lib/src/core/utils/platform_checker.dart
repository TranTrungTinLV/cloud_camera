import 'dart:io';
import 'package:flutter/foundation.dart';

/// Utility class to check platform-specific conditions
class PlatformChecker {
  /// Check if running on iOS Simulator
  /// 
  /// Note: This is an approximation as Flutter doesn't have a direct API
  /// to detect simulator. We use a combination of checks.
  static bool get isIOSSimulator {
    if (!kIsWeb && Platform.isIOS) {
      // On iOS, we can check environment variables or use platform channel
      // For now, return false in release mode (assuming release builds are on real devices)
      return kDebugMode;
    }
    return false;
  }

  /// Check if running on Android Emulator
  static bool get isAndroidEmulator {
    if (!kIsWeb && Platform.isAndroid) {
      // Similar approximation for Android
      return kDebugMode;
    }
    return false;
  }

  /// Check if running on any emulator/simulator
  static bool get isEmulator {
    return isIOSSimulator || isAndroidEmulator;
  }

  /// Get a warning message for simulator limitations
  static String get simulatorWarningMessage {
    if (Platform.isIOS) {
      return 'Camera live view may not work properly on iOS Simulator due to hardware limitations. Please test on a real device for best results.';
    } else if (Platform.isAndroid) {
      return 'Camera live view may have limited functionality on Android Emulator. Please test on a real device.';
    }
    return 'Emulator detected. Some features may not work as expected.';
  }
}
