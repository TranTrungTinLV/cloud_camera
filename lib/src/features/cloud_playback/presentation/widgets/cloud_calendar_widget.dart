/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/cloud_playback/presentation/widgets/cloud_calendar_widget.dart
///
/// ✅ Purpose: Calendar widget cho cloud playback sử dụng TableCalendar
/// ✅ Features:
/// - TableCalendar với layout tối ưu
/// - Sử dụng cloudDays từ CloudPlaybackBloc thay vì CalendarBloc
/// - Vietnamese locale support
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/cloud_playback/domain/entities/cloud_playback_entity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:table_calendar/table_calendar.dart';

/// Calendar widget dành cho cloud playback với TableCalendar
class CloudCalendarWidget extends StatefulWidget {
  final DateTime selectedDate;
  final Function(DateTime) onDateSelected;
  final List<CloudDayEntity> cloudDays;

  const CloudCalendarWidget({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
    required this.cloudDays,
  });

  @override
  State<CloudCalendarWidget> createState() => _CloudCalendarWidgetState();
}

class _CloudCalendarWidgetState extends State<CloudCalendarWidget> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;
  final CalendarFormat _calendarFormat = CalendarFormat.month;

  // Map từ cloudDays thành Map<String, Set<int>> theo năm-tháng
  Map<String, Set<int>> _enabledDaysMap = {};

  @override
  void initState() {
    super.initState();
    _focusedDay = widget.selectedDate;
    _selectedDay = widget.selectedDate;
    _buildEnabledDaysMap();
  }

  @override
  void didUpdateWidget(CloudCalendarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate != widget.selectedDate) {
      _selectedDay = widget.selectedDate;
      _focusedDay = widget.selectedDate;
    }
    if (oldWidget.cloudDays != widget.cloudDays) {
      _buildEnabledDaysMap();
    }
  }

  /// Convert cloudDays (timestamp) thành map của ngày theo tháng
  void _buildEnabledDaysMap() {
    _enabledDaysMap.clear();
    for (final cloudDay in widget.cloudDays) {
      final date = DateTime.fromMillisecondsSinceEpoch(cloudDay.timestamp * 1000);
      final key = '${date.year}-${date.month}';
      if (!_enabledDaysMap.containsKey(key)) {
        _enabledDaysMap[key] = {};
      }
      _enabledDaysMap[key]!.add(date.day);
    }
  }

  Set<int> _getEnabledDaysForMonth(int year, int month) {
    final key = '$year-$month';
    return _enabledDaysMap[key] ?? {};
  }

  @override
  Widget build(BuildContext context) {
    final enabledDays = _getEnabledDaysForMonth(_focusedDay.year, _focusedDay.month);

    return TableCalendar<Event>(
      // ✅ Basic Configuration
      firstDay: DateTime(2020, 1, 1),
      headerStyle: HeaderStyle(
        titleCentered: true,
        titleTextStyle: Theme.of(context).textTheme.displayMedium!.copyWith(fontSize: 16.sp),
        headerMargin: EdgeInsets.symmetric(horizontal: 0.w),
        leftChevronMargin: EdgeInsets.only(left: 0.w),
        rightChevronMargin: EdgeInsets.only(right: 0.w),
      ),

      daysOfWeekStyle: DaysOfWeekStyle(
        weekdayStyle: Theme.of(context).textTheme.labelMedium!.copyWith(fontSize: 14.sp),
        weekendStyle: Theme.of(context).textTheme.labelMedium!.copyWith(fontSize: 14.sp),
      ),

      daysOfWeekHeight: 25.h,
      lastDay: DateTime.now().add(const Duration(days: 365)),
      focusedDay: _focusedDay,
      selectedDayPredicate: (day) =>
          isSameDay(_selectedDay, day) &&
          day.month == _focusedDay.month &&
          day.year == _focusedDay.year &&
          enabledDays.contains(day.day),
      calendarFormat: _calendarFormat,
      startingDayOfWeek: StartingDayOfWeek.monday,
      availableCalendarFormats: {CalendarFormat.month: S.of(context)!.month},
      locale: Localizations.localeOf(context).languageCode,

      // ✅ Layout Configuration
      headerVisible: true,

      // ✅ Enable/disable ngày theo dữ liệu - chỉ cho ngày thuộc tháng hiện tại
      enabledDayPredicate: (day) =>
          day.month == _focusedDay.month &&
          day.year == _focusedDay.year &&
          enabledDays.contains(day.day),

      // ✅ Event loader để hiển thị dấu chấm ở ngày có dữ liệu
      eventLoader: (day) =>
          day.month == _focusedDay.month &&
          day.year == _focusedDay.year &&
          enabledDays.contains(day.day)
              ? [Event(title: 'hasData', date: day)]
              : const <Event>[],

      // ✅ Styling
      calendarStyle: CalendarStyle(
        markersMaxCount: 1,
        selectedDecoration: BoxDecoration(
          color: AppTheme.lightPrimaryColor,
          shape: BoxShape.circle,
        ),
        cellMargin: EdgeInsets.symmetric(vertical: 7.h, horizontal: 3.w),
        todayDecoration: BoxDecoration(
          color: Colors.grey,
          shape: BoxShape.circle,
        ),
        markerDecoration: BoxDecoration(
          color: Colors.green,
          shape: BoxShape.circle,
        ),
      ),

      // ✅ Callbacks
      onDaySelected: (selectedDay, focusedDay) {
        if (selectedDay.month != _focusedDay.month ||
            selectedDay.year != _focusedDay.year ||
            !enabledDays.contains(selectedDay.day)) {
          return;
        }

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
        // Cloud days đã được load sẵn, không cần gọi API
      },
    );
  }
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
      other is Event &&
      runtimeType == other.runtimeType &&
      title == other.title &&
      isSameDay(date, other.date);

  @override
  int get hashCode => title.hashCode ^ date.hashCode;
}
