import 'dart:io';

import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/playback/domain/entities/playback_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TimelineWidget extends StatefulWidget {
  final double currentValue; // Giây hiện tại trong ngày
  final double totalDuration; // Tổng thời gian (thường là 86400 giây)
  final ValueChanged<double> onChanged; // Callback khi kéo
  final ValueChanged<double> onSeekConfirmed; // Callback khi thả
  final List<PlaybackListEntity> segments; // Danh sách phân đoạn
  final double totalWidth; // Chiều rộng timeline

  final ScrollController scrollController;
  const TimelineWidget({
    super.key,
    required this.currentValue,
    required this.totalDuration,
    required this.onChanged,
    required this.onSeekConfirmed,
    required this.segments,
    required this.totalWidth,
    required this.scrollController,
  });

  @override
  State<TimelineWidget> createState() => _TimelineWidgetState();
}

class _TimelineWidgetState extends State<TimelineWidget> {
  bool _isDragging = false;
  double _hoverValue = 0.0;
  @override
  void initState() {
    super.initState();
    _hoverValue = widget.currentValue;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SizedBox(
          height: Platform.isAndroid ? 80.h : 100.h,
          child: Stack(
            children: [
              // Timeline Scroll
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                controller: widget.scrollController,
                child: Container(
                  width: widget.totalWidth,
                  height: 80.h,
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  color: AppTheme.lightSecondButtonColor,
                  child: Listener(
                    onPointerDown: (event) {
                      // 🧠 Có thể dùng để debug hoặc track
                    },
                    child: CustomPaint(
                      painter: TimelinePainter(
                        segments: widget.segments,
                        totalDuration: widget.totalDuration,
                        currentValue: widget.currentValue,
                        getColor:
                            (segment) =>
                                segment.recordType == 'all'
                                    ? AppTheme.lightSecondaryColor.withOpacity(0.8)
                                    : AppTheme.lightSecondButtonColor.withOpacity(0.8),
                        backgroundColor: Colors.transparent,
                      ),
                      size: Size(widget.totalWidth - 40.w, 60.h),
                    ),
                  ),
                ),
              ),

              // Gesture Layer riêng biệt (không chạm vào red line)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onHorizontalDragStart: (_) {
                    setState(() {
                      _isDragging = true;
                      _hoverValue = _valueFromOffset();
                    });
                  },
                  onHorizontalDragUpdate: (details) {
                    final dx = details.primaryDelta;
                    if (dx == null) return;

                    final scrollPos = widget.scrollController.position.pixels;
                    final target = scrollPos - dx;
                    widget.scrollController.jumpTo(
                      target.clamp(
                        widget.scrollController.position.minScrollExtent,
                        widget.scrollController.position.maxScrollExtent,
                      ),
                    );

                    // Cập nhật tooltip thời gian khi kéo
                    setState(() {
                      _hoverValue = _valueFromOffset();
                    });
                    // Thông báo cho parent để cập nhật red line theo thời gian hover
                    widget.onChanged(_hoverValue);
                  },
                  onHorizontalDragEnd: (_) {
                    final value = _valueFromOffset();
                    widget.onSeekConfirmed(value); // ✅ Seek lúc thả tay
                    setState(() {
                      _isDragging = false;
                    });
                  },
                ),
              ),
            ],
          ),
        ),

        // ✅ RED LINE vẽ đè riêng, không bị ảnh hưởng gesture
        Positioned.fill(
          child: IgnorePointer(
            child: Container(
              width: widget.totalWidth,
              height: 80.h,
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: CustomPaint(
                painter: RedIndicatorPainter(currentValue: widget.currentValue, totalDuration: widget.totalDuration),
              ),
            ),
          ),
        ),

        // ✅ Tooltip thời gian khi kéo (cố định ở top center để tránh tính toán tọa độ phức tạp)
        if (_isDragging)
          Positioned(
            top: 4.h,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(6.r)),
                child: Text(
                  _formatTime(_hoverValue.clamp(0, widget.totalDuration)),
                  style: TextStyle(color: Colors.white, fontSize: 12.sp, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // Tính giá trị thời gian (giây) theo vị trí scroll hiện tại
  double _valueFromOffset() {
    if (!widget.scrollController.hasClients) return widget.currentValue;
    final offset = widget.scrollController.offset;
    final maxExtent = widget.scrollController.position.maxScrollExtent;
    if (maxExtent <= 0) return widget.currentValue;
    return (offset / maxExtent) * widget.totalDuration;
  }

  String _formatTime(double seconds) {
    final hours = (seconds ~/ 3600).toInt();
    final minutes = ((seconds % 3600) ~/ 60).toInt();
    final secs = (seconds % 60).toInt();
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
}

class TimelinePainter extends CustomPainter {
  final List<PlaybackListEntity> segments;
  final double totalDuration;
  final double currentValue;
  final Color Function(PlaybackListEntity) getColor;
  final Color backgroundColor;

  TimelinePainter({
    required this.segments,
    required this.totalDuration,
    required this.currentValue,
    required this.getColor,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Vẽ nền
    final backgroundPaint = Paint()..color = backgroundColor;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), backgroundPaint);

    // Vẽ phân đoạn
    final segmentPaint = Paint()..strokeCap = StrokeCap.butt;
    for (var segment in segments) {
      try {
        final startOfDay = DateTime(segment.startTime.year, segment.startTime.month, segment.startTime.day);
        final startSec = segment.startTime.difference(startOfDay).inSeconds.toDouble();
        final endSec = segment.endTime.difference(startOfDay).inSeconds.toDouble();
        final clampedStartSec = startSec.clamp(0.0, totalDuration);
        final clampedEndSec = endSec.clamp(0.0, totalDuration);
        if (clampedStartSec >= clampedEndSec) continue;

        final startX = (clampedStartSec / totalDuration) * size.width;
        final endX = (clampedEndSec / totalDuration) * size.width;
        segmentPaint.color = getColor(segment);
        canvas.drawRect(Rect.fromLTWH(startX, 0, endX - startX, size.height), segmentPaint);
      } catch (e) {
        debugPrint('Lỗi vẽ phân đoạn: $e');
      }
    }

    // Vẽ mốc thời gian
    final markerPaint =
        Paint()
          ..color = AppTheme.lightTextColor
          ..strokeWidth = 1.w;
    for (int i = 0; i <= 1440; i++) {
      final x = (i / 1440) * size.width;
      final isHour = i % 60 == 0;
      final is20Minute = i % 20 == 0 && !isHour;

      if (isHour || is20Minute) {
        final paintHeight = isHour ? 20.h : 10.h;

        // 🔥 Mốc phút (vạch) nằm giữa
        final yOffset = isHour ? 0.0 : size.height / 2.0 - paintHeight / 2.0;

        canvas.drawLine(Offset(x, yOffset), Offset(x, yOffset + paintHeight), markerPaint);

        // 🔥 Label giờ (23:00...) nằm cuối
        if (isHour) {
          final text = '${(i ~/ 60).toString().padLeft(2, '0')}:00';
          final textPainter = TextPainter(
            text: TextSpan(text: text, style: TextStyle(color: AppTheme.lightTextColor, fontSize: 12.sp)),
            textDirection: TextDirection.ltr,
          )..layout();

          textPainter.paint(canvas, Offset(x - textPainter.width / 2, size.height - textPainter.height - 4.h));
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant TimelinePainter oldDelegate) {
    return segments != oldDelegate.segments ||
        totalDuration != oldDelegate.totalDuration ||
        // currentValue != oldDelegate.currentValue
        //  ||
        backgroundColor != oldDelegate.backgroundColor;
  }
}

class RedIndicatorPainter extends CustomPainter {
  final double currentValue;
  final double totalDuration;

  RedIndicatorPainter({required this.currentValue, required this.totalDuration});

  @override
  void paint(Canvas canvas, Size size) {
    final x = (currentValue / totalDuration) * size.width;
    final paint =
        Paint()
          ..color = Colors.red
          ..strokeWidth = 2;

    canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant RedIndicatorPainter oldDelegate) {
    return currentValue != oldDelegate.currentValue;
  }
}

// Extension hỗ trợ
extension DateTimeExtension on DateTime {
  double get secondsFromStartOfDay {
    final startOfDay = DateTime(year, month, day);
    return difference(startOfDay).inSeconds.toDouble();
  }
}

