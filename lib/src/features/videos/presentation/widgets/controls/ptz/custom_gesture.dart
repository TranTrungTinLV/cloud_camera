import 'package:flutter/gestures.dart';

/// Custom Pan Gesture Recognizer cho joystick
/// Đảm bảo joystick không bị ảnh hưởng bởi các gesture khác
class CustomPanGestureRecognizer extends PanGestureRecognizer {
  @override
  void rejectGesture(int pointer) {
    acceptGesture(pointer); // Ép nhận gesture, không nhường cho scroll
  }
}
