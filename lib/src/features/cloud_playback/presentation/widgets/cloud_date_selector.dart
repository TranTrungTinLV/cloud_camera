import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/cloud_playback/domain/entities/cloud_playback_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

/// Horizontal date selector widget for cloud playback
class CloudDateSelector extends StatelessWidget {
  final List<CloudDayEntity> cloudDays;
  final CloudDayEntity? selectedDay;
  final Function(CloudDayEntity) onDaySelected;

  const CloudDateSelector({super.key, required this.cloudDays, required this.selectedDay, required this.onDaySelected});

  @override
  Widget build(BuildContext context) {
    if (cloudDays.isEmpty) return SizedBox.shrink();

    return SizedBox(
      height: 72.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        itemCount: cloudDays.length,
        itemBuilder: (context, index) {
          final day = cloudDays[index];
          final isSelected = selectedDay?.timestamp == day.timestamp;
          final date = DateTime.fromMillisecondsSinceEpoch(day.timestamp * 1000);

          return GestureDetector(
            onTap: () => onDaySelected(day),
            child: Container(
              margin: EdgeInsets.only(right: 8.w),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              decoration: BoxDecoration(
                color:
                    isSelected ? const Color.fromARGB(255, 15, 15, 15).withOpacity(0.2) : Colors.grey.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color:
                      isSelected
                          ? const Color.fromARGB(255, 17, 17, 17).withOpacity(0.2)
                          : Colors.grey.withOpacity(0.2),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('dd/MM').format(date),
                    style: TextStyle(
                      color: AppTheme.getPrimaryColor(context),
                      fontWeight: FontWeight.bold,
                      fontSize: 14.sp,
                    ),
                  ),
                  Text(
                    DateFormat('EEEE', 'vi').format(date),
                    style: TextStyle(color: isSelected ? Colors.white.withOpacity(0.8) : Colors.grey, fontSize: 10.sp),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
