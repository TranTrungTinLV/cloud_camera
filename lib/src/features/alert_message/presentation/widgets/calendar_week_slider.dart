import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/app_localization_ext.dart';
import 'package:camera_app/src/features/alert_message/data/models/fillter_warning_model.dart';
import 'package:camera_app/src/features/alert_message/presentation/bloc/alert_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

class CalendarWeekSlider extends StatefulWidget {
  final DateTime initialDate;
  final DateTime? selected;
  final ValueChanged<DateTime> onSelected;
  final Color selectedColor;
  final Color unselectedColor;
  final Color textColor;
  final TextStyle? dayNumStyle;
  final TextStyle? dowStyle;
  final String msgSrcId;
  final EdgeInsetsGeometry padding;
  final int weeksBefore; // số tuần cho phép vuốt về trước
  final int weeksAfter; // số tuần cho phép vuốt về sau (so với initial)
  final List<String> alertDays;
  const CalendarWeekSlider({
    super.key,
    required this.initialDate,
    required this.onSelected,
    this.selected,
    this.selectedColor = const Color(0xFFFF8A00), // cam
    this.unselectedColor = const Color(0xFFEFEFEF),
    this.textColor = const Color(0xFF222222),
    this.dayNumStyle,
    this.dowStyle,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    this.weeksBefore = 52,
    this.weeksAfter = 52,
    required this.alertDays,
    required this.msgSrcId,
  });

  @override
  State<CalendarWeekSlider> createState() => _CalendarWeekSliderState();
}

class _CalendarWeekSliderState extends State<CalendarWeekSlider> {
  late final PageController _pc;
  late int _centerPage;
  DateTime? _selected;

  @override
  void initState() {
    super.initState();
    final init = widget.selected ?? widget.initialDate;
    // 👇 tránh chọn CN
    _selected = (init.weekday == DateTime.sunday) ? init.subtract(const Duration(days: 1)) : init;

    _centerPage = widget.weeksBefore;
    _pc = PageController(initialPage: _centerPage);
  }

  @override
  void didUpdateWidget(covariant CalendarWeekSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected != null && widget.selected != _selected) {
      // ✅
      final s = widget.selected!;
      _selected = (s.weekday == DateTime.sunday) ? s.subtract(const Duration(days: 1)) : s;
      setState(() {});
    }
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AlertBloc, AlertState>(
      buildWhen:
          (prev, curr) => curr is Filtered || curr is AlertDaysLoaded || curr is MessagesLoaded,

      builder: (context, state) {
        final sel = _selected ?? widget.initialDate;
        final monthLabel = _monthLabelVi(sel);
        final activeCode = state is Filtered ? state.selectedCode : 'all';
        final selectedItem = filterItem.firstWhere(
          (item) => item.msgCode == activeCode,
          orElse: () => filterItem.first,
        );

        final selDayStr = sel.day.toString().padLeft(2, '0');
        final canFilter = widget.alertDays.contains(selDayStr);

        return Column(
          children: [
            // hàng month + icon filter (ông thay icon/btn theo app)
            Padding(
              padding: EdgeInsets.only(left: 16, right: 16, bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      monthLabel,
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: widget.padding,
              child: Row(
                spacing: 10.w,
                children: [
                  Expanded(
                    flex: 3,
                    child: SizedBox(
                      height: 70,

                      child: Builder(
                        builder: (_) {
                          final sel = _selected ?? widget.initialDate;
                          final monday = _startOfWeek(sel); // luôn về Thứ 2 của tuần đang chọn
                          final weekDays = List.generate(
                            7,
                            (i) => DateTime(monday.year, monday.month, monday.day + i),
                          ); // T2..CN

                          return SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              spacing: 5.w,
                              children:
                                  weekDays.map((d) {
                                    final isSelected = _isSameDate(d, sel);
                                    final dayString = d.day.toString().padLeft(2, '0');
                                    final hasAlert = widget.alertDays.contains(dayString);
                                    return _DayChip(
                                      day: d,
                                      hasAlert: hasAlert,
                                      isSelected: isSelected,
                                      selectedColor: widget.selectedColor,
                                      unselectedColor: widget.unselectedColor,
                                      textColor: widget.textColor,
                                      dayNumStyle: widget.dayNumStyle,
                                      dowStyle: widget.dowStyle,
                                      onTap: () {
                                        _selected = d;
                                        widget.onSelected(d);
                                        setState(() {});
                                      },
                                    );
                                  }).toList(),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  Expanded(
                    flex: 1,
                    child: Container(
                      decoration: BoxDecoration(border: Border(left: BorderSide(color: Colors.grey.shade400))),
                      child: Row(
                        spacing: 10.w,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          GestureDetector(
                            onTap:
                                !canFilter
                                    ? null
                                    : () async {
                                      String? selectedCode = await showDialog<String?>(
                                        barrierDismissible: false,
                                        context: context,
                                        builder: (context) {
                                          String? selectedId = activeCode ?? 'all';

                                          return StatefulBuilder(
                                            builder: (context, setState) {
                                              return Dialog(
                                                insetPadding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 95.h),
                                                alignment: Alignment.bottomCenter,
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                                child: Stack(
                                                  clipBehavior: Clip.none,
                                                  alignment: Alignment.topCenter,
                                                  children: [
                                                    Container(
                                                      padding: EdgeInsets.only(
                                                        left: 20.w,
                                                        right: 20.w,
                                                        top: 60.h,
                                                        bottom: 25.h,
                                                      ),
                                                      child: Column(
                                                        mainAxisSize: MainAxisSize.min,
                                                        children: [
                                                          Column(
                                                            spacing: 30,
                                                            children: [
                                                              GridView.count(
                                                                crossAxisCount: 2,
                                                                mainAxisSpacing: 20,
                                                                childAspectRatio: 4, // 👈 ép tỷ lệ ngang/dọc
                                                                crossAxisSpacing: 10,
                                                                shrinkWrap: true,
                                                                children: List.generate(filterItem.length, (index) {
                                                                  final item = filterItem[index];
                                                                  final isChecked = selectedId == item.msgCode;
                                                                  return GestureDetector(
                                                                    key: ValueKey(item.msgCode),
                                                                    onTap: () {
                                                                      setState(() {
                                                                        if (selectedId == item.msgCode) return;
                                                                        selectedId = item.msgCode; // luôn override
                                                                      });
                                                                    },
                                                                    child: Stack(
                                                                      clipBehavior: Clip.none,
                                                                      alignment: Alignment.centerLeft,
                                                                      children: [
                                                                        // 🍊 Nền cam
                                                                        Container(
                                                                          width: double.infinity,
                                                                          padding: EdgeInsets.only(
                                                                            left: 50.w,
                                                                            right: 13.3.w,
                                                                          ),
                                                                          height: 40.h,
                                                                          alignment: Alignment.centerLeft,
                                                                          decoration: BoxDecoration(
                                                                            border: Border.all(
                                                                              color: AppTheme.lightPrimaryColor,
                                                                            ),
                                                                            borderRadius: BorderRadius.circular(32),
                                                                            color:
                                                                                isChecked
                                                                                    ? AppTheme.lightPrimaryColor
                                                                                        .withOpacity(0.07)
                                                                                    : null,
                                                                          ),
                                                                          child: Row(
                                                                            mainAxisAlignment:
                                                                                MainAxisAlignment.spaceBetween,
                                                                            children: [
                                                                              Text(
                                                                                S
                                                                                    .of(context)!
                                                                                    .getTranslation(item.labelFill),
                                                                                style: const TextStyle(
                                                                                  color: AppTheme.lightPrimaryColor,
                                                                                  fontSize: 14,
                                                                                  fontWeight: FontWeight.w600,
                                                                                ),
                                                                              ),
                                                                              // !Checked
                                                                              AnimatedSwitcher(
                                                                                duration: const Duration(
                                                                                  milliseconds: 120,
                                                                                ),
                                                                                child:
                                                                                    isChecked
                                                                                        ? Container(
                                                                                          key: const ValueKey(
                                                                                            'checked',
                                                                                          ),
                                                                                          width: 20.w,
                                                                                          height: 20.h,
                                                                                          alignment: Alignment.center,
                                                                                          decoration: const BoxDecoration(
                                                                                            shape: BoxShape.circle,
                                                                                            color:
                                                                                                AppTheme
                                                                                                    .lightPrimaryColor,
                                                                                          ),
                                                                                          child: Icon(
                                                                                            Icons.check,
                                                                                            size: 17.sp,
                                                                                            color: Colors.white,
                                                                                          ),
                                                                                        )
                                                                                        : const SizedBox(
                                                                                          key: ValueKey('unchecked'),
                                                                                          width: 20,
                                                                                          height: 20,
                                                                                        ),
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                        // 🟢 Circle icon đè lên
                                                                        Positioned(
                                                                          left: 0,
                                                                          child: Container(
                                                                            width: 40,
                                                                            height: 40,
                                                                            decoration: BoxDecoration(
                                                                              color: Colors.green,
                                                                              shape: BoxShape.circle,
                                                                            ),
                                                                            child: SvgPicture.asset(item.iconFill),
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  );
                                                                }),
                                                              ),
                                                              GestureDetector(
                                                                onTap:
                                                                    () => Navigator.pop(
                                                                      context,
                                                                      selectedId ?? activeCode,
                                                                    ),
                                                                child: Container(
                                                                  padding: EdgeInsets.symmetric(vertical: 11.h),
                                                                  margin: EdgeInsets.symmetric(horizontal: 50.w),
                                                                  width: double.infinity,
                                                                  alignment: Alignment.center,
                                                                  decoration: BoxDecoration(
                                                                    borderRadius: BorderRadius.circular(32.r),
                                                                    color: AppTheme.lightPrimaryColor,
                                                                  ),
                                                                  child: Text(
                                                                    S.of(context)!.success,
                                                                    style: GoogleFonts.inter(
                                                                      fontSize: 16.sp,
                                                                      fontWeight: FontWeight.w600,
                                                                      color: Colors.white,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Positioned(
                                                      top: -20.h,
                                                      right: 10.w,
                                                      left: 10.w,
                                                      child: Container(
                                                        alignment: Alignment.center,
                                                        padding: EdgeInsets.symmetric(vertical: 12.h),
                                                        margin: EdgeInsets.symmetric(horizontal: 50.w),
                                                        decoration: BoxDecoration(
                                                          borderRadius: BorderRadius.circular(17.r),
                                                          color: Theme.of(context).cardColor,
                                                          boxShadow: [
                                                            BoxShadow(
                                                              color: Colors.black.withOpacity(0.1), // 10% opacity
                                                              offset: const Offset(0, 4), // X=0, Y=4
                                                              blurRadius: 4, // Blur=4
                                                              spreadRadius: 0, // Spread=0
                                                            ),
                                                          ],
                                                        ),
                                                        child: Text(
                                                          'Báo Động',
                                                          style: TextStyle(
                                                            fontSize: 18,
                                                            fontWeight: FontWeight.bold,
                                                            color: AppTheme.lightTextColor,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                          );
                                        },
                                      );
                                      final codeToFilter = selectedCode ?? activeCode;
                                      final now = DateTime.now();
                                      final selected = _selected ?? widget.selected ?? widget.initialDate;
                                      final isSameDay =
                                          selected.year == now.year &&
                                          selected.month == now.month &&
                                          selected.day == now.day;

                                      final selectedStartEpoch =
                                          DateTime(
                                            selected.year,
                                            selected.month,
                                            selected.day,
                                          ).millisecondsSinceEpoch ~/
                                          1000;

                                      context.read<AlertBloc>().add(
                                        SetFilterEvent(
                                          code: codeToFilter,
                                          startTime: isSameDay ? null : selectedStartEpoch,
                                          devId: widget.msgSrcId,
                                        ),
                                      );
                                    },
                            child: Container(
                              padding: EdgeInsets.all(8.sp),
                              decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
                              child: SvgPicture.asset(selectedItem.iconFill, width: 35.w, height: 35.h),
                            ),
                          ),
                          Icon(Icons.filter_list_alt, size: 15),
                        ],
                      ),
                    ),
                  ), // để cân giữa
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  static DateTime _startOfWeek(DateTime d) {
    // tuỳ: ở VN thường tuần bắt đầu Thứ 2
    final wd = d.weekday; // Mon=1..Sun=7
    return DateTime(d.year, d.month, d.day).subtract(Duration(days: wd - 1));
  }

  static bool _isSameDate(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  String _monthLabelVi(DateTime d) {
    // kiểu "2025-09" như screenshot; muốn “Tháng 9 2025” thì đổi
    final mm = d.month.toString().padLeft(2, '0');
    return "${d.year}-$mm";
  }
}

/// 1 ô nhỏ hiển thị: DOW (“Ba, Tư, Năm, …”) + số ngày (02..)
class _DayChip extends StatelessWidget {
  final DateTime day;
  final bool isSelected;
  final Color selectedColor;
  final Color unselectedColor;
  final Color textColor;
  final TextStyle? dayNumStyle;
  final TextStyle? dowStyle;
  final VoidCallback onTap;
  final bool hasAlert;
  const _DayChip({
    required this.day,
    required this.isSelected,
    required this.selectedColor,
    required this.unselectedColor,
    required this.textColor,
    required this.onTap,
    this.dayNumStyle,
    this.dowStyle,
    required this.hasAlert,
  });

  @override
  Widget build(BuildContext context) {
    final dow = _dowShortVi(day.weekday,context); // “Ba”, “Tư”, …
    final dd = day.day.toString().padLeft(2, '0');

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
// <<<<<<< playback_5
//           Container(
            
//             height: 70,
//               alignment: Alignment.center,
//               decoration: BoxDecoration(
//                 color: isSelected ? selectedColor : unselectedColor,
//                 borderRadius: BorderRadius.circular(5.r),
//                 boxShadow: isSelected ? [
//                   BoxShadow(
//                     color: const Color(0x40000000), // 25% opacity = 40 hex
//                     offset: const Offset(0, 4),     // X = 0, Y = 4
//                     blurRadius: 4,                  // Blur = 4
//                     spreadRadius: 0,                // Spread = 0
//                   )
//                 ] : null
//               ),
//             padding: EdgeInsets.symmetric(horizontal: 10.w,vertical: 7.h),
//             child: Column(
//               children: [
//                 Text(
//                   dow,
//                   style: dowStyle ?? TextStyle(fontSize: 12, color: isSelected ? Colors.white: AppTheme.getTextColor(context), fontWeight: FontWeight.w500),
//                 ),
//                 const SizedBox(height: 6),
//                 // Container(

//                 //   child:
//                   Text(
//                     dd,
//                     style:
//                         dayNumStyle ??
//                         TextStyle(
//                           fontSize: 16,
//                           color: isSelected ? Colors.white : AppTheme.getTextColor(context),
//                           fontWeight: FontWeight.w700,
//                         ),
//                   ),
//                 // ),
//               ],
//             ),
// =======
          Column(
            children: [
              Text(
                dow,
                style: dowStyle ?? TextStyle(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 6),
              Container(
                width: 52,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? selectedColor : unselectedColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  dd,
                  style:
                      dayNumStyle ??
                      TextStyle(
                        fontSize: 16,
                        color: isSelected ? Colors.white : textColor,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
// >>>>>>> tuya_sdk
          ),
          if (hasAlert)
            Positioned(
              bottom: 2,
              right: 6,
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle),
              ),
            ),
        ],
      ),
    );
  }

  String _dowShortVi(int weekday, BuildContext context) {
    // Mon..Sun => Hai, Ba, Tư, Năm, Sáu, Bảy, CN
    final localization = S.of(context);

    switch (weekday) {
      case DateTime.monday:
        return localization!.monday;
      case DateTime.tuesday:
        return localization!.tuesday;
      case DateTime.wednesday:
        return localization!.wednesday;
      case DateTime.thursday:
        return localization!.thursday;
      case DateTime.friday:
        return localization!.friday;
      case DateTime.saturday:
        return localization!.saturday;
      default:
        return localization!.sunday;
    }
  }
}
