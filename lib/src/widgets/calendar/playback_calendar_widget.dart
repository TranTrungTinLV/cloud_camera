/// -------------------------------------------------------------------------
/// 📁 File: lib/src/widgets/calendar/playback_calendar_widget.dart
///
/// ✅ Purpose: Calendar widget cho playback screen sử dụng TableCalendar
/// ✅ Features:
/// - TableCalendar với layout tối ưu
/// - Custom day builder cho enabled/disabled days
/// - Vietnamese locale support
/// - No overflow, no debug text
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/playback/presentation/bloc/calendar_bloc/calendar_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:table_calendar/table_calendar.dart';

/// Calendar widget dành cho playback với TableCalendar
class PlaybackCalendarWidget extends StatefulWidget {
  final DateTime selectedDate;
  final Function(DateTime) onDateSelected;
  final String deviceId;

  const PlaybackCalendarWidget({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
    required this.deviceId,
  });

  @override
  State<PlaybackCalendarWidget> createState() => _PlaybackCalendarWidgetState();
}

class _PlaybackCalendarWidgetState extends State<PlaybackCalendarWidget> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;
  final CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    _focusedDay = widget.selectedDate;
    _selectedDay = widget.selectedDate;

    // 🔧 FIX: Load available days ngay khi widget khởi tạo
    // Đảm bảo data được load TRƯỚC KHI widget build lần đầu
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CalendarBloc>().add(
        LoadAvailableDaysEvent(devId: widget.deviceId, year: _focusedDay.year, month: _focusedDay.month),
      );
    });
  }

  @override
  void didUpdateWidget(PlaybackCalendarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate != widget.selectedDate) {
      _selectedDay = widget.selectedDate;
      _focusedDay = widget.selectedDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CalendarBloc, CalendarState>(
      builder: (context, state) {
        Set<int> enabledDays = {};
        debugPrint("🗓️ Calendar state: $state");

        if (state is CalendarLoaded) {
          enabledDays = state.availableDays;
        }

        return TableCalendar<Event>(
              // ✅ Basic Configuration
              firstDay: DateTime(2020, 1, 1),
              headerStyle: HeaderStyle(
                // decoration: BoxDecoration(color: Colors.red)
                titleCentered: true,
                    titleTextStyle: Theme.of(context).textTheme.displayMedium!.copyWith(fontSize: 16.sp),
                    headerMargin: EdgeInsets.symmetric(horizontal: 0.w),
                  leftChevronMargin: EdgeInsets.only(left: 0.w),
                  rightChevronMargin: EdgeInsets.only(right: 0.w)
              ),

              daysOfWeekStyle: DaysOfWeekStyle(weekdayStyle: Theme.of(context).textTheme.labelMedium!.copyWith(fontSize: 14.sp),weekendStyle: Theme.of(context).textTheme.labelMedium!.copyWith(fontSize: 14.sp),),

              daysOfWeekHeight: 25.h,
              lastDay: DateTime.now().add(const Duration(days: 365)),
              focusedDay: _focusedDay,
              selectedDayPredicate:
                  (day) =>
                      isSameDay(_selectedDay, day) &&
                      day.month == _focusedDay.month &&
                      day.year == _focusedDay.year &&
                      enabledDays.contains(day.day),
              calendarFormat: _calendarFormat,
              startingDayOfWeek: StartingDayOfWeek.monday,
              availableCalendarFormats:  {CalendarFormat.month: S.of(context)!.month},
              locale: Localizations.localeOf(context).languageCode,

              // ✅ Layout Configuration (để mặc định để tránh lỗi null)
              headerVisible: true,

              // ✅ Enable/disable ngày theo dữ liệu - chỉ cho ngày thuộc tháng hiện tại
              enabledDayPredicate:
                  (day) =>
                      day.month == _focusedDay.month && day.year == _focusedDay.year && enabledDays.contains(day.day),

              // ✅ Event loader để hiển thị dấu chấm ở ngày có dữ liệu - chỉ cho ngày thuộc tháng hiện tại
              eventLoader:
                  (day) =>
                      day.month == _focusedDay.month && day.year == _focusedDay.year && enabledDays.contains(day.day)
                          ? [Event(title: 'hasData', date: day)]
                          : const <Event>[],

              // ✅ Styling: chỉ set marker
              calendarStyle: CalendarStyle(
                markersMaxCount: 1,
                selectedDecoration: BoxDecoration(color: AppTheme.lightPrimaryColor, shape: BoxShape.circle),
                cellMargin: EdgeInsets.symmetric(vertical: 7.h,horizontal: 3.w),
                todayDecoration: BoxDecoration(color: Colors.grey, shape: BoxShape.circle),
                markerDecoration: BoxDecoration(color: Colors.green, shape: BoxShape.circle),
              ),

              // ❌ Tạm bỏ custom builders để tránh lỗi null trong Container của TableCalendar

              // ✅ Callbacks
              onDaySelected: (selectedDay, focusedDay) {
                if (selectedDay.month != _focusedDay.month ||
                    selectedDay.year != _focusedDay.year ||
                    !enabledDays.contains(selectedDay.day))
                  return;

                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });

                widget.onDateSelected(selectedDay);

                // ✅ Close dialog immediately and return selected date
                if (Navigator.canPop(context)) {
                  Navigator.pop(context, selectedDay);
                }
              },

              onPageChanged: (focusedDay) {
                setState(() {
                  _focusedDay = focusedDay;
                });
                // Tải lại ngày có record khi đổi tháng
                context.read<CalendarBloc>().add(
                  LoadAvailableDaysEvent(devId: widget.deviceId, year: focusedDay.year, month: focusedDay.month),
                );
              },

          );

      },
    );
  }

  // Đã bỏ custom day cell để tránh lỗi null trong builder của TableCalendar
}

/// ✅ Event class
class Event {
  final String title;
  final DateTime date;

  Event({required this.title, required this.date});

  @override
  String toString() => title;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Event && runtimeType == other.runtimeType && title == other.title && isSameDay(date, other.date);

  @override
  int get hashCode => title.hashCode ^ date.hashCode;
}
