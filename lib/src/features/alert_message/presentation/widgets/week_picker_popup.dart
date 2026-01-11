import 'package:camera_app/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class WeekPickerPopup extends StatefulWidget {
  final DateTime initialDate;
  final Function(DateTime) onWeekSelected;
  final List<String> alertDays;

  const WeekPickerPopup({
    super.key,
    required this.initialDate,
    required this.onWeekSelected,
    this.alertDays = const [],
  });

  @override
  State<WeekPickerPopup> createState() => _WeekPickerPopupState();
}

class _WeekPickerPopupState extends State<WeekPickerPopup> {
  late DateTime _currentMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _currentMonth = DateTime(widget.initialDate.year, widget.initialDate.month, 1);
    _selectedDate = widget.initialDate;
  }

  List<List<DateTime>> _getWeeksInMonth(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);

    // Find the first Monday of the calendar view
    DateTime startDate = firstDay.subtract(Duration(days: (firstDay.weekday - 1) % 7));

    List<List<DateTime>> weeks = [];
    DateTime currentDate = startDate;

    while (currentDate.isBefore(lastDay) || currentDate.month == month.month) {
      List<DateTime> week = [];
      for (int i = 0; i < 7; i++) {
        week.add(currentDate);
        currentDate = currentDate.add(Duration(days: 1));
      }
      weeks.add(week);

      // Break if we've covered the month
      if (week.last.isAfter(lastDay) && week.last.month != month.month) {
        break;
      }
    }

    return weeks;
  }

  bool _hasAlert(DateTime date) {
    final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return widget.alertDays.contains(dateStr);
  }

  bool _isInSameWeek(DateTime date1, DateTime date2) {
    final monday1 = date1.subtract(Duration(days: (date1.weekday - 1) % 7));
    final monday2 = date2.subtract(Duration(days: (date2.weekday - 1) % 7));
    return monday1.isAtSameMomentAs(monday2);
  }

  List<DateTime> _getWeekDays(DateTime date) {
    final monday = date.subtract(Duration(days: (date.weekday - 1) % 7));
    return List.generate(7, (index) => monday.add(Duration(days: index)));
  }

  String _getWeekDisplayText(DateTime date) {
    final weekDays = _getWeekDays(date);
    final startDay = weekDays.first.day.toString().padLeft(2, '0');
    final endDay = weekDays.last.day.toString().padLeft(2, '0');

    if (weekDays.first.month == weekDays.last.month) {
      return '$startDay - $endDay';
    } else {
      return '${weekDays.first.month.toString().padLeft(2, '0')}-$startDay / ${weekDays.last.month.toString().padLeft(2, '0')}-$endDay';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Build day headers manually
    List<Widget> dayHeaders = [];
    List<String> dayNames = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    for (int i = 0; i < dayNames.length; i++) {
      dayHeaders.add(
        Container(
          width: 40.w,
          alignment: Alignment.center,
          child: Text(
            dayNames[i],
            style: GoogleFonts.inter(fontSize: 12.sp, fontWeight: FontWeight.w500, color: Colors.grey[600]),
          ),
        ),
      );
    }

    // Build week widgets manually
    List<List<DateTime>> weeksInMonth = _getWeeksInMonth(_currentMonth);
    List<Widget> weekWidgets = [];

    for (int weekIndex = 0; weekIndex < weeksInMonth.length; weekIndex++) {
      List<DateTime> week = weeksInMonth[weekIndex];
      final isSelectedWeek = _isInSameWeek(week.first, _selectedDate);

      // Build day widgets for this week
      List<Widget> dayWidgets = [];
      for (int dayIndex = 0; dayIndex < week.length; dayIndex++) {
        DateTime date = week[dayIndex];
        final isCurrentMonth = date.month == _currentMonth.month;
        final hasAlert = _hasAlert(date);
        final isToday = _isSameDay(date, DateTime.now());

        List<Widget> stackChildren = [
          Text(
            date.day.toString(),
            style: GoogleFonts.inter(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color:
                  isToday
                      ? Colors.white
                      : isCurrentMonth
                      ? Colors.black87
                      : Colors.grey[400],
            ),
          ),
        ];

        if (hasAlert) {
          stackChildren.add(
            Positioned(
              right: 2,
              top: 2,
              child: Container(
                width: 6.w,
                height: 6.h,
                decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle),
              ),
            ),
          );
        }

        dayWidgets.add(
          Container(
            width: 32.w,
            height: 32.h,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: isToday ? Colors.orange : null, shape: BoxShape.circle),
            child: Stack(alignment: Alignment.center, children: stackChildren),
          ),
        );
      }

      weekWidgets.add(
        GestureDetector(
          onTap: () {
            setState(() {
              _selectedDate = week.first;
            });
          },
          child: Container(
            margin: EdgeInsets.symmetric(vertical: 2.h),
            padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 4.w),
            decoration: BoxDecoration(
              color: isSelectedWeek ? Colors.orange.withOpacity(0.1) : null,
              borderRadius: BorderRadius.circular(8.r),
              border: isSelectedWeek ? Border.all(color: Colors.orange, width: 1) : null,
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: dayWidgets),
          ),
        ),
      );
    }

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Container(
        width: 350.w,
        padding: EdgeInsets.all(20.sp),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with month navigation
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () {
                    setState(() {
                      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
                    });
                  },
                  icon: Icon(Icons.chevron_left, size: 24.sp),
                ),
                Text(
                  '${S.of(context)!.month} ${_currentMonth.month}/${_currentMonth.year}',
                  style: GoogleFonts.inter(fontSize: 18.sp, fontWeight: FontWeight.w600),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
                    });
                  },
                  icon: Icon(Icons.chevron_right, size: 24.sp),
                ),
              ],
            ),

            SizedBox(height: 16.h),

            // Days of week header
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: dayHeaders),

            SizedBox(height: 8.h),

            // Calendar weeks
            Column(children: weekWidgets),

            SizedBox(height: 20.h),

            // Selected week display
            Container(
              padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
              decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8.r)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    S.of(context)!.selected_week,
                    style: GoogleFonts.inter(fontSize: 14.sp, color: Colors.grey[600]),
                  ),
                  Text(
                    _getWeekDisplayText(_selectedDate),
                    style: GoogleFonts.inter(fontSize: 14.sp, fontWeight: FontWeight.w600, color: Colors.orange),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20.h),

            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    S.of(context)!.cancel,
                    style: GoogleFonts.inter(fontSize: 14.sp, color: Colors.grey[600]),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    widget.onWeekSelected(_selectedDate);
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                    padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                  ),
                  child: Text(
                    S.of(context)!.choose,
                    style: GoogleFonts.inter(fontSize: 14.sp, color: Colors.white, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year && date1.month == date2.month && date1.day == date2.day;
  }
}
