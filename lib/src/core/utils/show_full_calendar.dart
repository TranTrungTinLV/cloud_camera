import 'package:camera_app/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_calendar_carousel/flutter_calendar_carousel.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Future<DateTime?> showFullCalendarDialog(BuildContext context, DateTime selectedDate) async {
  final result = await showDialog<DateTime>(
    context: context,
    builder: (context) {
      DateTime tempSelected = selectedDate;
      final localization = S.of(context);
      return AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        contentPadding: EdgeInsets.zero,
        content: StatefulBuilder(
          builder: (context, setStateDialog) {
            return SizedBox(
              width: 350.w,
              height: 500.h,
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                          onPressed: () => Navigator.pop(context),
                          child: Text(localization!.close),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                          onPressed: () => Navigator.pop(context, tempSelected),
                          child: Text(localization.confirm),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: CalendarCarousel(
                      onDayPressed: (date, _) {
                        setStateDialog(() {
                          tempSelected = date;
                        });
                      },

                      selectedDateTime: tempSelected,
                      locale: "vi_VN",
                      firstDayOfWeek: 1,
                      weekendTextStyle: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color ?? Colors.black),
                      thisMonthDayBorderColor: Colors.grey,
                      weekdayTextStyle: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 14.sp),
                      selectedDayButtonColor: Colors.orange,
                      selectedDayTextStyle: TextStyle(color: Colors.white),
                      todayButtonColor: Colors.transparent,
                      todayTextStyle: TextStyle(color: Colors.blue),
                      height: 330.h,
                      showIconBehindDayText: false,
                      // ✅ Không cho swipe tháng
                      pageScrollPhysics: NeverScrollableScrollPhysics(),
                      markedDatesMap: null,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );
  return null;
  // if (result != null) {
  //   setState(() {
  //     _selectedDate = result;
  //   });
  //   context.read<PlaybackBloc>().add(FetchPlaybackEvent(device!.did, _selectedDate));
  // }
  // return result;
}
