import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/alert_message/presentation/widgets/encrypted_image.dart';
import 'package:camera_app/src/features/cloud_playback/domain/entities/cloud_playback_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

/// Widget for displaying a single time event item with thumbnail
class TimeEventItem extends StatelessWidget {
  final CloudTimeEventEntity event;
  final VoidCallback onTap;
  final VoidCallback onDownload;
  final VoidCallback onDelete;

  const TimeEventItem({
    super.key,
    required this.event,
    required this.onTap,
    required this.onDownload,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final hasSnapshot = event.snapshotUrl.isNotEmpty;
    final duration = event.endTime - event.startTime;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.grey.withOpacity(0.2)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: Offset(0, 2))],
        ),
        child: Row(
          children: [
            // 📸 Thumbnail
            ClipRRect(
              borderRadius: BorderRadius.only(topLeft: Radius.circular(12.r), bottomLeft: Radius.circular(12.r)),
              child:
                  hasSnapshot
                      ? EncryptedImage(
                        attachPicOrUrl: event.snapshotUrl,
                        width: 120.w,
                        height: 90.h,
                        fit: BoxFit.cover,
                        isEncryption: event.isEncrypted,
                        borderRadius: BorderRadius.zero,
                        placeholder: Container(
                          width: 120.w,
                          height: 90.h,
                          color: Colors.grey.shade300,
                          child: Center(
                            child: CircularProgressIndicator(color: AppTheme.getPrimaryColor(context), strokeWidth: 2),
                          ),
                        ),
                        errorWidget: Container(
                          width: 120.w,
                          height: 90.h,
                          color: Colors.grey.shade400,
                          child: Icon(Icons.broken_image, color: Colors.white),
                        ),
                      )
                      : Container(
                        width: 120.w,
                        height: 90.h,
                        color: Colors.grey.shade300,
                        child: Icon(Icons.videocam, color: Colors.white, size: 32.sp),
                      ),
            ),

            // 📝 Info & Actions
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Time range
                    Text(
                      '${_formatTimestampWithSeconds(event.startTime)} - ${_formatTimestampWithSeconds(event.endTime)}',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold, fontSize: 13.sp),
                    ),
                    SizedBox(height: 4.h),

                    // Duration & Desc
                    Row(
                      children: [
                        Icon(Icons.timer, size: 12.sp, color: Colors.grey),
                        SizedBox(width: 4.w),
                        Text(
                          _formatDurationDetailed(event.duration),
                          style: TextStyle(fontSize: 11.sp, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // 🛠 Buttons: Download & Delete
            Column(
              children: [
                IconButton(icon: Icon(Icons.download, color: Colors.green, size: 22.sp), onPressed: onDownload),
                IconButton(icon: Icon(Icons.delete_outline, color: Colors.red[400], size: 22.sp), onPressed: onDelete),
              ],
            ),
            SizedBox(width: 4.w),
          ],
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
