import 'dart:ui';

import 'package:flutter/material.dart';

/// Custom painter để vẽ icon shield (lá chắn)
class ShieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.white.withOpacity(0.3)
          ..style = PaintingStyle.fill;

    final path = Path();

    // Draw shield shape
    path.moveTo(size.width * 0.5, size.height * 0.2);
    path.lineTo(size.width * 0.3, size.height * 0.3);
    path.lineTo(size.width * 0.3, size.height * 0.6);
    path.quadraticBezierTo(size.width * 0.3, size.height * 0.8, size.width * 0.5, size.height * 0.85);
    path.quadraticBezierTo(size.width * 0.7, size.height * 0.8, size.width * 0.7, size.height * 0.6);
    path.lineTo(size.width * 0.7, size.height * 0.3);
    path.close();

    canvas.drawPath(path, paint);

    // Draw dotted border
    final borderPaint =
        Paint()
          ..color = Colors.white.withOpacity(0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;

    final dashPath = Path();
    double dashWidth = 3;
    double dashSpace = 3;
    double distance = 0;

    for (PathMetric pathMetric in path.computeMetrics()) {
      while (distance < pathMetric.length) {
        dashPath.addPath(pathMetric.extractPath(distance, distance + dashWidth), Offset.zero);
        distance += dashWidth + dashSpace;
      }
    }

    canvas.drawPath(dashPath, borderPaint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
