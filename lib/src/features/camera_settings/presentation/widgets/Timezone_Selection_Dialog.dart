/// -------------------------------------------------------------------------
/// 📁 Timezone_Selection_Dialog.dart
///
/// ✅ Mục đích:
/// Hiển thị dialog chọn múi giờ cho người dùng.
///
/// ✅ Chi tiết:
/// - Dùng ListView để liệt kê danh sách timezones.
/// - Khi chọn một timezone thì gọi `onTimezoneSelected` và đóng dialog.
///
/// ✅ Tiện ích kèm theo:
/// - `findClosestTimezone`: tìm múi giờ gần nhất theo hệ thống hiện tại.
/// - `formatTimezoneDisplay`: hiển thị timezone ở định dạng "GMT +07:00".
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/constants/time_zone.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TimezoneSelectionDialog extends StatelessWidget {
  final int selectedTimezone;
  final Function(int) onTimezoneSelected;

  const TimezoneSelectionDialog({super.key, required this.selectedTimezone, required this.onTimezoneSelected});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      child: Container(
        width: 300.w,
        height: 400.h,
        padding: EdgeInsets.all(16.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(S.of(context)!.select_time_zone, style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
            SizedBox(height: 16.h),
            Expanded(
              child: ListView.builder(
                itemCount: timezones.length,
                itemBuilder: (context, index) {
                  final tz = timezones[index];
                  final isSelected = selectedTimezone == tz['value'];

                  return ListTile(
                    title: Text(tz['name']),
                    trailing: isSelected ? Icon(Icons.check, color: Colors.green) : null,
                    selected: isSelected,
                    onTap: () {
                      onTimezoneSelected(tz['value'].toInt());
                      Navigator.of(context).pop();
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Phương thức tiện ích để tìm múi giờ gần nhất với múi giờ hiện tại
int findClosestTimezone() {
  final currentOffset = DateTime.now().timeZoneOffset.inHours;
  double minDifference = double.infinity;
  int closestIndex = 0;

  for (int i = 0; i < timezones.length; i++) {
    final difference = (currentOffset - timezones[i]['value']).abs().toDouble();
    if (difference < minDifference) {
      minDifference = difference;
      closestIndex = i;
    }
  }

  return timezones[closestIndex]['value'].toInt();
}

// Phương thức để hiển thị timezone theo định dạng GMT +/-XX:00
String formatTimezoneDisplay(int timezone) {
  final sign = timezone >= 0 ? '+' : '-';
  return 'GMT $sign${timezone.abs().toString().padLeft(2, '0')}:00';
}
