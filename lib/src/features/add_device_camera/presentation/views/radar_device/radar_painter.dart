import 'dart:math' as math;

import 'package:flutter/material.dart';

class RadarPainter extends CustomPainter {
  final double sweepAngle; // Góc quét hiện tại của radar

  RadarPainter(this.sweepAngle);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2); // Tâm của radar
    final radius = size.width / 2; // Bán kính radar

    // Vẽ nền tròn với hiệu ứng phát sáng nhẹ
    final backgroundPaint =
        Paint()
          ..color = const Color(0xFF2A2A2A).withOpacity(0.2)
          ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, backgroundPaint);

    // Vẽ các vòng tròn đồng tâm (grid lines) - mỏng và mờ hơn như ảnh 2
    final circlePaint =
        Paint()
          ..color = const Color(0xFF3A3A3A).withOpacity(0.15) // Mờ hơn
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8; // Mỏng hơn

    // Vẽ 4 vòng tròn từ trong ra ngoài
    for (int i = 1; i <= 4; i++) {
      canvas.drawCircle(center, radius * i / 4, circlePaint);
    }

    // Vẽ đường thẳng tham chiếu (dạng dấu +) - mờ hơn
    final linePaint =
        Paint()
          ..color = const Color(0xFF3A3A3A).withOpacity(0.1) // Rất mờ
          ..strokeWidth = 0.8; // Mỏng hơn

    // Đường ngang
    canvas.drawLine(Offset(center.dx - radius, center.dy), Offset(center.dx + radius, center.dy), linePaint);

    // Đường dọc
    canvas.drawLine(Offset(center.dx, center.dy - radius), Offset(center.dx, center.dy + radius), linePaint);

    // PHẦN CHÍNH: Vẽ tia quét radar với hiệu ứng mượt mà
    final sweepRect = Rect.fromCircle(center: center, radius: radius);
    final sweepAngleWidth = math.pi / 1.5; // Độ rộng của tia quét (góc)

    final sweepPaint = Paint()..style = PaintingStyle.fill;

    // Vẽ tia quét với gradient mượt mà như ảnh 2
    // Tăng số lượng steps để làm mịn hơn
    const int gradientSteps = 100; // Tăng từ 20 lên 100 để mượt hơn

    for (int i = 0; i < gradientSteps; i++) {
      final stepRatio = i / (gradientSteps - 1);
      // Tính góc của lớp hiện tại
      final currentAngle = sweepAngle - sweepAngleWidth * stepRatio;

      final opacity = math.exp(-stepRatio * 3.0);

      // Đặt màu với độ mờ tương ứng
      sweepPaint.color = const Color.fromARGB(255, 81, 240, 81).withOpacity(0.9 * opacity);

      // Tính độ rộng của mỗi lớp (nhỏ hơn để mịn hơn)
      final sliceWidth = sweepAngleWidth / gradientSteps;

      // Vẽ từng lát nhỏ với overlap nhiều hơn để tạo hiệu ứng mượt
      canvas.drawArc(
        sweepRect,
        currentAngle,
        sliceWidth * 2.0, // Tăng overlap để không có khoảng trống
        true, // useCenter = true để tạo hình quạt
        sweepPaint,
      );
    }

    // Vẽ đường sáng ở mép đầu của tia quét (leading edge)
    final leadingEdgePaint =
        Paint()
          ..color = const Color.fromARGB(255, 81, 240, 81).withOpacity(0.9)
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round;

    // Tính điểm cuối của đường leading edge
    final leadingEdgeEnd = Offset(center.dx + radius * math.cos(sweepAngle), center.dy + radius * math.sin(sweepAngle));

    // Vẽ đường từ tâm đến mép
    canvas.drawLine(center, leadingEdgeEnd, leadingEdgePaint);
  }

  @override
  bool shouldRepaint(covariant RadarPainter oldDelegate) => oldDelegate.sweepAngle != sweepAngle; // Chỉ vẽ lại khi góc thay đổi
}

// Widget radar hoàn chỉnh với animation tự động
class RadarWidget extends StatefulWidget {
  const RadarWidget({super.key});

  @override
  State<RadarWidget> createState() => _RadarWidgetState();
}

class _RadarWidgetState extends State<RadarWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller; // Controller điều khiển animation
  late Animation<double> _animation; // Animation cho góc quay

  @override
  void initState() {
    super.initState();

    // Tạo controller với thời gian quay 1 vòng là 3 giây
    _controller = AnimationController(duration: const Duration(seconds: 3), vsync: this);

    // Tạo animation quay từ 0 đến 2π (360 độ)
    _animation = Tween<double>(begin: 0, end: 2 * math.pi).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.linear, // Quay đều, tăng
      ),
    );

    // Bắt đầu quay và lặp lại vô hạn
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose(); // Nhớ dispose controller khi không dùng
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return CustomPaint(
          painter: RadarPainter(_animation.value), // Truyền góc hiện tại
          size: const Size(300, 300), // Kích thước radar 300x300
        );
      },
    );
  }
}
