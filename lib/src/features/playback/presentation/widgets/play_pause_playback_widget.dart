import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/playback/presentation/bloc/playback_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class PlayPausePlaybackWidget extends StatefulWidget {
  PlayPausePlaybackWidget({
    super.key,
    required this.isPlay,
    required this.animationController,
    required this.deviceId,
    required this.channel,
  });
  bool isPlay;
  final AnimationController animationController;
  final String deviceId;
  final int channel;
  @override
  State<PlayPausePlaybackWidget> createState() => _PlayPausePlaybackWidgetState();
}

class _PlayPausePlaybackWidgetState extends State<PlayPausePlaybackWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      width: 120,
      padding: EdgeInsets.all(8.sp),
      decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.lightTextColor),
      child: GestureDetector(
        onTap: () {
          setState(() {
            widget.isPlay = !widget.isPlay;
            widget.isPlay ? widget.animationController.forward() : widget.animationController.reverse();
          });
          if (widget.isPlay) {
            final formatter = DateFormat('yyyyMMdd HH:mm:ss');
            final startStr = formatter.format(DateTime(2025, 5, 30, 6, 30)); // test static
            final endStr = formatter.format(DateTime(2025, 5, 30, 7, 0)); // test static

            context.read<PlaybackBloc>().add(
              StartPlaybackEvent(
                did: widget.deviceId,
                channel: widget.channel,
                size: 1,
                recordType: 'motion',
                startTime: startStr,
                endTime: endStr,
                cmd: 'main',
              ),
            );
          } else {
            context.read<PlaybackBloc>().add(ClosePlaybackEvent(widget.deviceId, widget.channel));
          }
        },
        child: AnimatedIcon(
          icon: AnimatedIcons.play_pause,
          color: AppTheme.lightSurfaceColor,
          size: 25.sp,
          progress: widget.animationController,
        ),
      ),
    );
  }
}
