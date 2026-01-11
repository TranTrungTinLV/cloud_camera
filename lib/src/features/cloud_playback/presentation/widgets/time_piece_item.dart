import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/cloud_playback/domain/entities/cloud_playback_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

/// Widget for displaying a single time piece item (continuous recording)
class TimePieceItem extends StatelessWidget {
  final CloudTimePieceEntity piece;
  final int index;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onDownload;
  final VoidCallback onDelete;

  const TimePieceItem({
    super.key,
    required this.piece,
    required this.index,
    required this.isSelected,
    required this.onTap,
    required this.onDownload,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final duration = piece.endTime - piece.startTime;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 6.h),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.getPrimaryColor(context).withOpacity(0.05) : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? AppTheme.getPrimaryColor(context) : Colors.grey.withOpacity(0.2),
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: Offset(0, 2))],
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${_formatTimestampWithSeconds(piece.startTime)} - ${_formatTimestampWithSeconds(piece.endTime)}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 12.sp,
                        color: isSelected ? AppTheme.getPrimaryColor(context) : null,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      _formatDurationDetailed(duration),
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: AppTheme.getPrimaryColor(context),
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // 🛠 Buttons: Download & Delete
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.download, color: AppTheme.getIconColor(context), size: 18.sp),
                    onPressed: onDownload,
                    padding: EdgeInsets.all(6.w),
                    constraints: BoxConstraints(minWidth: 32.w, minHeight: 32.h),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline, color: AppTheme.getIconColor(context), size: 18.sp),
                    onPressed: onDelete,
                    padding: EdgeInsets.all(6.w),
                    constraints: BoxConstraints(minWidth: 32.w, minHeight: 32.h),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Format timestamp to HH:mm:ss
  String _formatTimestampWithSeconds(int timestamp) {
    if (timestamp == 0) return '00:00:00';
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    return DateFormat('HH:mm:ss').format(date);
  }

  /// Format duration to 1h 20m 30s or 30s
  String _formatDurationDetailed(int duration) {
    final hours = duration ~/ 3600;
    final minutes = (duration % 3600) ~/ 60;
    final seconds = duration % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }
}
