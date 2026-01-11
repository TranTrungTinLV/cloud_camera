import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';

import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/widgets/toast/toast_message.dart';
import '../../domain/entities/cloud_playback_entity.dart';
import '../bloc/cloud_playback_bloc.dart';
import 'cloud_playback_video_widget.dart';

class CloudPlaybackContent extends StatefulWidget {
  final String deviceId;
  final String? deviceName;

  const CloudPlaybackContent({
    super.key,
    required this.deviceId,
    this.deviceName,
  });

  @override
  State<CloudPlaybackContent> createState() => _CloudPlaybackContentState();
}

class _CloudPlaybackContentState extends State<CloudPlaybackContent> {
  late CloudPlaybackBloc _bloc;
  CloudDayEntity? _selectedDay;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _bloc = GetIt.I<CloudPlaybackBloc>();
    _loadCloudData();
  }

  void _loadCloudData() {
    _bloc.add(LoadCloudDataEvent(widget.deviceId));
    _isInitialized = true;
  }

  @override
  void dispose() {
    _bloc.add(DestroyCloudPlaybackEvent(widget.deviceId));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: BlocConsumer<CloudPlaybackBloc, CloudPlaybackState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ToastMessage.showErrorToast(state.errorMessage!);
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            child: Column(
              children: [
                // Video Player
                _buildVideoSection(state),
                // Controls
                _buildControls(state),
                // Cloud State Info
                _buildCloudStateInfo(state),
                // Days List or Timeline
                _buildDaysSection(state),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildVideoSection(CloudPlaybackState state) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        children: [
          Container(
            color: Colors.black,
            child: CloudPlaybackVideoWidget(deviceId: widget.deviceId),
          ),
          if (state.status == CloudPlaybackStatus.loading)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.5),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                            AppTheme.getPrimaryColor(context)),
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        'Loading...',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          // Current time overlay
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(4.r),
              ),
              child: Text(
                state.formattedCurrentTime,
                style: TextStyle(color: Colors.white, fontSize: 14.sp),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls(CloudPlaybackState state) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade800, width: 0.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Mute button
          _buildControlButton(
            icon: state.isMuted ? Icons.volume_off : Icons.volume_up,
            label: state.isMuted ? 'Unmute' : 'Mute',
            onTap: () {
              _bloc.add(SetCloudMuteEvent(widget.deviceId, !state.isMuted));
            },
          ),

          // Play/Pause button
          _buildControlButton(
            icon: state.isPlaying && !state.isPaused
                ? Icons.pause_circle_filled
                : Icons.play_circle_filled,
            label: state.isPlaying && !state.isPaused ? 'Pause' : 'Play',
            iconSize: 40,
            onTap: () {
              if (state.isPlaying && !state.isPaused) {
                _bloc.add(PauseCloudVideoEvent(widget.deviceId));
              } else if (state.isPaused) {
                _bloc.add(ResumeCloudVideoEvent(widget.deviceId));
              } else if (state.timePieces.isNotEmpty) {
                final piece = state.timePieces.first;
                _bloc.add(PlayCloudVideoEvent(
                  deviceId: widget.deviceId,
                  startTime: piece.startTime,
                  endTime: piece.endTime,
                ));
              }
            },
          ),

          // Stop button
          _buildControlButton(
            icon: Icons.stop_circle,
            label: 'Stop',
            onTap: () {
              _bloc.add(StopCloudVideoEvent(widget.deviceId));
            },
          ),

          // Speed button
          _buildControlButton(
            icon: Icons.speed,
            label: '${state.currentSpeed}x',
            onTap: () => _showSpeedMenu(context, state),
          ),

          // Snapshot button
          _buildControlButton(
            icon: Icons.camera_alt,
            label: 'Capture',
            onTap: () {
              _bloc.add(TakeCloudSnapshotEvent(widget.deviceId));
              ToastMessage.showSuccessToast('Snapshot saved');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    double iconSize = 24,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.all(8.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: iconSize.sp),
            SizedBox(height: 4.h),
            Text(
              label,
              style: TextStyle(color: Colors.white70, fontSize: 10.sp),
            ),
          ],
        ),
      ),
    );
  }

  void _showSpeedMenu(BuildContext context, CloudPlaybackState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Text(
              'Playback Speed',
              style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
          ),
          ...[1, 2, 4].map((speed) => ListTile(
                leading: Icon(
                  state.currentSpeed == speed
                      ? Icons.check_circle
                      : Icons.circle_outlined,
                  color: state.currentSpeed == speed
                      ? AppTheme.getPrimaryColor(context)
                      : Colors.grey,
                ),
                title: Text('${speed}x',
                    style: TextStyle(color: Colors.white, fontSize: 14.sp)),
                onTap: () {
                  _bloc.add(
                      SetCloudPlaybackSpeedEvent(widget.deviceId, speed));
                  Navigator.pop(context);
                },
              )),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }

  Widget _buildCloudStateInfo(CloudPlaybackState state) {
    String stateText = '';
    Color stateColor = Colors.grey;

    if (state.cloudState != null) {
      switch (state.cloudState!.state) {
        case 'no_service':
          stateText = 'No cloud service';
          stateColor = Colors.red;
          break;
        case 'no_data':
          stateText = 'No cloud data';
          stateColor = Colors.orange;
          break;
        case 'valid_data':
          stateText = 'Cloud data available';
          stateColor = Colors.green;
          break;
        case 'expired_data':
          stateText = 'Service expired (data available)';
          stateColor = Colors.orange;
          break;
        case 'expired_no_data':
          stateText = 'Service expired (no data)';
          stateColor = Colors.red;
          break;
        default:
          stateText = state.isSupported ? 'Loading...' : 'Cloud not supported';
          stateColor = Colors.grey;
      }
    } else if (!_isInitialized) {
      stateText = 'Initializing...';
    } else {
      stateText = 'Loading cloud data...';
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade800, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 10.w,
            height: 10.w,
            decoration: BoxDecoration(
              color: stateColor,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              stateText,
              style: TextStyle(color: Colors.white70, fontSize: 12.sp),
            ),
          ),
          Text(
            '${state.cloudDays.length} days',
            style: TextStyle(color: Colors.white70, fontSize: 12.sp),
          ),
        ],
      ),
    );
  }

  Widget _buildDaysSection(CloudPlaybackState state) {
    if (state.cloudDays.isEmpty) {
      return Container(
        padding: EdgeInsets.all(32.w),
        child: Column(
          children: [
            Icon(Icons.cloud_off, size: 48.sp, color: Colors.grey),
            SizedBox(height: 16.h),
            Text(
              'No cloud recordings available',
              style: TextStyle(color: Colors.white70, fontSize: 14.sp),
            ),
            SizedBox(height: 8.h),
            Text(
              'Subscribe to cloud storage to view recordings',
              style: TextStyle(color: Colors.grey, fontSize: 12.sp),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.all(12.w),
          child: Text(
            'Available Recordings',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: state.cloudDays.length,
          itemBuilder: (context, index) {
            final day = state.cloudDays[index];
            final isSelected = _selectedDay?.timestamp == day.timestamp;

            return ListTile(
              selected: isSelected,
              selectedTileColor: AppTheme.getPrimaryColor(context).withOpacity(0.2),
              leading: Icon(
                Icons.calendar_today,
                color: isSelected
                    ? AppTheme.getPrimaryColor(context)
                    : Colors.white54,
                size: 20.sp,
              ),
              title: Text(
                day.uploadDay.isNotEmpty
                    ? day.uploadDay
                    : DateFormat('yyyy-MM-dd').format(day.date),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              subtitle: Text(
                'Duration: ${_formatDuration(day.sumDuration)}',
                style: TextStyle(color: Colors.white70, fontSize: 12.sp),
              ),
              trailing: Icon(
                Icons.chevron_right,
                color: Colors.white54,
                size: 20.sp,
              ),
              onTap: () {
                setState(() {
                  _selectedDay = day;
                });
                // Load timeline for selected day
                _bloc.add(LoadCloudTimelineEvent(widget.deviceId, day.timestamp));
              },
            );
          },
        ),
        // Show timeline if a day is selected and has time pieces
        if (_selectedDay != null && state.timePieces.isNotEmpty)
          _buildTimelineSection(state),
      ],
    );
  }

  Widget _buildTimelineSection(CloudPlaybackState state) {
    return Container(
      margin: EdgeInsets.all(12.w),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Timeline - ${state.timePieces.length} segments',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (state.isTimelineLoading)
            Padding(
              padding: EdgeInsets.only(top: 8.h),
              child: const LinearProgressIndicator(minHeight: 2),
            ),
          SizedBox(height: 12.h),
          SizedBox(
            height: 60.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: state.timePieces.length,
              itemBuilder: (context, index) {
                final piece = state.timePieces[index];
                return GestureDetector(
                  onTap: () {
                    _bloc.add(PlayCloudVideoEvent(
                      deviceId: widget.deviceId,
                      startTime: piece.startTime,
                      endTime: piece.endTime,
                    ));
                  },
                  child: Container(
                    margin: EdgeInsets.only(right: 8.w),
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: AppTheme.getPrimaryColor(context).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6.r),
                      border: Border.all(
                        color: AppTheme.getPrimaryColor(context),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _formatTime(piece.startTime),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          _formatDuration(piece.duration),
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 10.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else if (minutes > 0) {
      return '${minutes}m ${secs}s';
    } else {
      return '${secs}s';
    }
  }

  String _formatTime(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    return DateFormat('HH:mm').format(date);
  }
}
