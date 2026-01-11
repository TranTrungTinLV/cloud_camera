/// -------------------------------------------------------------------------
/// 📁 File: orientation_service.dart
///
/// ✅ Service quản lý orientation logic
/// - Tách biệt orientation control khỏi UI
/// - Single Responsibility Principle
/// - Testable và reusable
/// -------------------------------------------------------------------------
library;

import 'package:flutter/services.dart';

enum AppOrientation {
  portraitOnly,
  landscapeOnly,
  all,
}

class OrientationService {
  static final OrientationService _instance = OrientationService._internal();
  static OrientationService get instance => _instance;
  
  OrientationService._internal();
  
  /// Set orientation mode
  Future<void> setOrientation(AppOrientation mode) async {
    switch (mode) {
      case AppOrientation.portraitOnly:
        await SystemChrome.setPreferredOrientations([
          DeviceOrientation.portraitUp,
          DeviceOrientation.portraitDown,
        ]);
        break;
        
      case AppOrientation.landscapeOnly:
        await SystemChrome.setPreferredOrientations([
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
        break;
        
      case AppOrientation.all:
        await SystemChrome.setPreferredOrientations([
          DeviceOrientation.portraitUp,
          DeviceOrientation.portraitDown,
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
        break;
    }
  }
  
  /// Reset to default (all orientations)
  Future<void> resetOrientation() async {
    await setOrientation(AppOrientation.all);
  }
  
  /// Lock to landscape (for fullscreen)
  Future<void> lockLandscape() async {
    await setOrientation(AppOrientation.landscapeOnly);
  }
  
  /// Lock to portrait
  Future<void> lockPortrait() async {
    await setOrientation(AppOrientation.portraitOnly);
  }
}
