/*
 * Lớp vẽ đa giác (Polygon Painter)
 *
 * Chức năng:
 * - Vẽ đa giác dựa trên danh sách các điểm được cung cấp
 * - Tô màu đa giác với màu cam trong suốt (30% opacity)
 * - Vẽ viền đa giác với màu cam đậm
 *
 * Cách hoạt động:
 * - Kế thừa từ CustomPainter để có thể vẽ trực tiếp lên Canvas
 * - Tạo đường dẫn (Path) từ danh sách các điểm
 * - Sử dụng hai loại Paint khác nhau:
 *   + fillPaint: để tô màu bên trong đa giác
 *   + borderPaint: để vẽ viền đa giác
 * - Luôn vẽ lại khi có thay đổi (shouldRepaint luôn trả về true)
 */

// Lớp vẽ đa giác
import 'package:flutter/material.dart';

class PolygonPainter extends CustomPainter {
  final List<Offset> points;

  PolygonPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint =
        Paint()
          ..color = Colors.orange.withOpacity(0.25) // Màu cam với độ trong suốt 25%
          ..style = PaintingStyle.fill;

    final borderPaint =
        Paint()
          ..color = Colors.orange
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round;

    final path = Path()..addPolygon(points, true);
    canvas.drawPath(path, fillPaint); // Vẽ vùng tô
    canvas.drawPath(path, borderPaint); // Vẽ viền
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
