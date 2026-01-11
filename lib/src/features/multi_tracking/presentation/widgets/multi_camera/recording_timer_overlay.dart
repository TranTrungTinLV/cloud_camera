import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Widget hiển thị timer khi đang ghi hình
class RecordingTimerOverlay extends StatefulWidget {
  final double recordingStartTime; // Unix timestamp

  const RecordingTimerOverlay({
    super.key,
    required this.recordingStartTime,
  });

  @override
  State<RecordingTimerOverlay> createState() => _RecordingTimerOverlayState();
}

class _RecordingTimerOverlayState extends State<RecordingTimerOverlay> {
  Timer? _timer;
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void didUpdateWidget(RecordingTimerOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.recordingStartTime != widget.recordingStartTime) {
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _updateElapsed();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        _updateElapsed();
      }
    });
  }

  void _updateElapsed() {
    final now = DateTime.now().millisecondsSinceEpoch / 1000;
    final elapsed = now - widget.recordingStartTime;
    setState(() {
      _elapsed = Duration(seconds: elapsed.toInt());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.fiber_manual_record,
            color: Colors.white,
            size: 12.sp,
          ),
          SizedBox(width: 6.w),
          Text(
            _formatDuration(_elapsed),
            style: TextStyle(
              color: Colors.white,
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
