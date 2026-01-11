import 'dart:math';

import 'package:flutter/material.dart';

/// Custom painter để vẽ viền joystick
class JoystickBorderPainter extends CustomPainter {
  /// Trạng thái của các hướng
  final bool isUp, isDown, isLeft, isRight;

  /// Màu viền nền
  final Color baseColor;

  /// Màu viền khi đang active
  final Color activeColor;

  /// Độ dày của viền nền
  final double baseStrokeWidth;

  /// Độ dày của viền khi active
  final double activeStrokeWidth;

  JoystickBorderPainter({
    required this.isUp,
    required this.isDown,
    required this.isLeft,
    required this.isRight,
    this.baseColor = Colors.white30,
    this.activeColor = Colors.amber,
    this.baseStrokeWidth = 2.0,
    this.activeStrokeWidth = 4.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint basePaint =
        Paint()
          ..color = baseColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = baseStrokeWidth;

    final Paint highlightPaint =
        Paint()
          ..color = activeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = activeStrokeWidth;

    final Rect rect = Rect.fromLTWH(0, 0, size.width, size.height);

    // Vẽ viền tròn xám quanh joystick
    canvas.drawArc(rect, 0, 2 * pi - 0.01, false, basePaint);

    // Vẽ các viền active dựa vào trạng thái
    if (isUp) canvas.drawArc(rect, -pi / 2 - pi / 4, pi / 2, false, highlightPaint);
    if (isRight) canvas.drawArc(rect, 0 - pi / 4, pi / 2, false, highlightPaint);
    if (isDown) canvas.drawArc(rect, pi / 2 - pi / 4, pi / 2, false, highlightPaint);
    if (isLeft) canvas.drawArc(rect, pi - pi / 4, pi / 2, false, highlightPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
