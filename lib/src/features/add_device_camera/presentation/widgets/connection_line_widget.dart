import 'package:flutter/material.dart';

class ConnectionLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.grey[400]!
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke;

    // Draw dashed line between devices
    const dashWidth = 5.0;
    const dashSpace = 3.0;
    double startX = 140;
    double startY = 80;
    double endX = size.width - 90;
    double endY = 80;

    double currentX = startX;
    while (currentX < endX) {
      canvas.drawLine(Offset(currentX, startY), Offset(currentX + dashWidth, startY), paint);
      currentX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
