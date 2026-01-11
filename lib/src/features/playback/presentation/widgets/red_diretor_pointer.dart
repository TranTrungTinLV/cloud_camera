import 'package:camera_app/src/features/playback/domain/entities/playback_entity.dart';
import 'package:flutter/material.dart';

class RedIndicatorPainter extends CustomPainter {
  final double currentValue;
  final double totalDuration;
  final Color backgroundColor;
  final List<PlaybackListEntity> segments;

  RedIndicatorPainter({
    required this.currentValue,
    required this.totalDuration,
    required this.segments,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // ✅ Vẫn giữ loop segments để xử lý clamp hoặc log
    for (var segment in segments) {
      try {
        final startOfDay = DateTime(segment.startTime.year, segment.startTime.month, segment.startTime.day);
        final startSec = segment.startTime.difference(startOfDay).inSeconds.toDouble();
        final endSec = segment.endTime.difference(startOfDay).inSeconds.toDouble();
        final clampedStartSec = startSec.clamp(0.0, totalDuration);
        final clampedEndSec = endSec.clamp(0.0, totalDuration);
        if (clampedStartSec >= clampedEndSec) continue;

        // Không vẽ gì ở đây, chỉ future-proof hoặc debug
        // debugPrint('Segment hợp lệ từ $clampedStartSec đến $clampedEndSec');
      } catch (e) {
        debugPrint('Lỗi vẽ phân đoạn: $e');
      }
    }

    // 🔴 Vẽ thanh đỏ
    final currentX = (currentValue / totalDuration) * size.width;

    canvas.drawLine(
      Offset(currentX, 0),
      Offset(currentX, size.height),
      Paint()
        ..color = Colors.red
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant RedIndicatorPainter oldDelegate) {
    return segments != oldDelegate.segments ||
        totalDuration != oldDelegate.totalDuration ||
        currentValue != oldDelegate.currentValue ||
        backgroundColor != oldDelegate.backgroundColor;
  }
}
