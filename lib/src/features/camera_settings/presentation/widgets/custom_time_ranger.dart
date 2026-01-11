import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomSleepTimeWidget extends StatefulWidget {
  final Function(TimeOfDay, TimeOfDay, List<String>)? onSave;
  final TimeOfDay? initialStartTime;
  final TimeOfDay? initialEndTime;
  final List<String>? initialSelectedDays;

  const CustomSleepTimeWidget({
    super.key,
    this.onSave,
    this.initialStartTime,
    this.initialEndTime,
    this.initialSelectedDays,
  });

  @override
  // ignore: library_private_types_in_public_api
  _CustomSleepTimeWidgetState createState() => _CustomSleepTimeWidgetState();
}

class _CustomSleepTimeWidgetState extends State<CustomSleepTimeWidget> {
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;

  late List<String> _daysOfWeek;
  late List<String> _selectedDays;
  late String _everyDay;

  // Color scheme using app theme
  late Color primaryColor;
  late Color lightColor;

  // Mapping giữa tên hiển thị và mã ngày
  final Map<String, String> _dayCodeMapping = {
    'monday': 'monday',
    'tuesday': 'tuesday',
    'wednesday': 'wednesday',
    'thursday': 'thursday',
    'friday': 'friday',
    'saturday': 'saturday',
    'sunday': 'sunday',
    'everyday': 'everyday',
  };

  @override
  void initState() {
    super.initState();

    // Khởi tạo với giá trị được cung cấp hoặc mặc định
    _startTime = widget.initialStartTime ?? const TimeOfDay(hour: 20, minute: 0);
    _endTime = widget.initialEndTime ?? const TimeOfDay(hour: 8, minute: 0);
    _selectedDays = widget.initialSelectedDays != null ? List<String>.from(widget.initialSelectedDays!) : [];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Use app theme colors
    primaryColor = AppTheme.lightPrimaryColor;
    lightColor = AppTheme.lightPrimaryColor.withOpacity(0.1);

    // Initialize localized values
    final localizations = S.of(context);
    _daysOfWeek = [
      localizations?.monday ?? "Monday",
      localizations?.tuesday ?? "Tuesday",
      localizations?.wednesday ?? "Wednesday",
      localizations?.thursday ?? "Thursday",
      localizations?.friday ?? "Friday",
      localizations?.saturday ?? "Saturday",
      localizations?.sunday ?? "Sunday",
    ];

    _everyDay = localizations?.every_day ?? "Every day";

    // Chuyển đổi mã ngày sang tên hiển thị khi đã có initialSelectedDays
    if (widget.initialSelectedDays != null && widget.initialSelectedDays!.isNotEmpty) {
      _selectedDays = _convertCodesToDaysOfWeek(widget.initialSelectedDays!);
    }

    // Mặc định nếu chưa có ngày nào được chọn
    if (_selectedDays.isEmpty) {
      _selectedDays = [_everyDay];
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 8.h, bottom: 16.h),
            child: Text(
              localizations?.custom_sleep_time ?? "Custom sleep time",
              style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 18.sp, fontWeight: FontWeight.bold),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: [
                  Text(
                    localizations?.start_time ?? "Start time",
                    style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500),
                  ),
                  SizedBox(height: 12.h),
                  _buildTimePickerButton(_startTime, (newTime) {
                    setState(() {
                      _startTime = newTime;
                    });
                  }),
                ],
              ),
              Text(
                localizations?.to ?? "to",
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
              ),
              Column(
                children: [
                  Text(
                    localizations?.end_time ?? "End time",
                    style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500),
                  ),
                  SizedBox(height: 12.h),
                  _buildTimePickerButton(_endTime, (newTime) {
                    setState(() {
                      _endTime = newTime;
                    });
                  }),
                ],
              ),
            ],
          ),
          SizedBox(height: 24.h),
          Text(
            localizations?.repeat_during_the_week ?? "Repeat during the week",
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500),
          ),
          SizedBox(height: 16.h),
          _buildWeekdaySelector(),
          SizedBox(height: 24.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text(localizations?.back ?? "Back", style: TextStyle(fontSize: 14.sp, color: Colors.grey[600])),
              ),
              ElevatedButton(
                onPressed: () {
                  if (widget.onSave != null) {
                    // Chuyển đổi các ngày đã chọn sang mã cho API
                    List<String> selectedDayCodes = _convertSelectedDaysToCodes();
                    widget.onSave!(_startTime, _endTime, selectedDayCodes);
                  }
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                  padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
                ),
                child: Text(
                  localizations?.save ?? "Save",
                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Chuyển đổi từ tên hiển thị sang mã ngày
  List<String> _convertSelectedDaysToCodes() {
    if (_selectedDays.contains(_everyDay)) {
      return ['everyday'];
    }

    List<String> codes = [];
    for (int i = 0; i < _daysOfWeek.length; i++) {
      if (_selectedDays.contains(_daysOfWeek[i])) {
        // Thêm mã tương ứng với tên ngày
        String dayCode = _dayCodeMapping.keys.elementAt(i);
        codes.add(dayCode);
      }
    }
    return codes.isEmpty ? ['everyday'] : codes; // Mặc định là everyday nếu không chọn ngày nào
  }

  // Chuyển đổi từ mã ngày sang tên hiển thị
  List<String> _convertCodesToDaysOfWeek(List<String> dayCodes) {
    if (dayCodes.contains('everyday')) {
      return [_everyDay];
    }

    List<String> displayNames = [];
    final Map<String, int> codeToIndex = {
      'monday': 0,
      'tuesday': 1,
      'wednesday': 2,
      'thursday': 3,
      'friday': 4,
      'saturday': 5,
      'sunday': 6,
    };

    for (String code in dayCodes) {
      if (codeToIndex.containsKey(code) && codeToIndex[code]! < _daysOfWeek.length) {
        displayNames.add(_daysOfWeek[codeToIndex[code]!]);
      }
    }

    return displayNames;
  }

  Widget _buildTimePickerButton(TimeOfDay time, Function(TimeOfDay) onChanged) {
    return GestureDetector(
      onTap: () async {
        final TimeOfDay? picked = await showTimePicker(
          context: context,
          initialTime: time,
          builder: (BuildContext context, Widget? child) {
            return Theme(
              data: ThemeData.light().copyWith(
                colorScheme: ColorScheme.light(
                  primary: primaryColor,
                  onPrimary: AppTheme.darkTextColor,
                  onSurface: AppTheme.lightTextColor,
                ),
                buttonTheme: ButtonThemeData(colorScheme: ColorScheme.light(primary: primaryColor)),
              ),
              child: child!,
            );
          },
        );
        if (picked != null) {
          onChanged(picked);
        }
      },
      child: Container(
        width: 140.w,
        padding: EdgeInsets.symmetric(vertical: 12.h),

        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(8.r),
          boxShadow: [BoxShadow(color: lightColor, blurRadius: 4.r, offset: Offset(0, 2.h))],
        ),
        child: Center(
          child: Text(_formatTime(time), style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 16.sp)),
        ),
      ),
    );
  }

  Widget _buildWeekdaySelector() {
    return Wrap(
      spacing: 8.w,
      runSpacing: 10.h,
      alignment: WrapAlignment.center,
      children: [..._daysOfWeek.map(_buildDayChip), _buildDayChip(_everyDay, isSpecial: true)],
    );
  }

  Widget _buildDayChip(String day, {bool isSpecial = false}) {
    final bool isSelected = _selectedDays.contains(day);

    return FilterChip(
      label: Text(
        day,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 12.sp,
        ),
      ),
      selected: isSelected,
      selectedColor: primaryColor,
      backgroundColor: Colors.grey[200],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      onSelected: (bool selected) {
        setState(() {
          if (day == _everyDay) {
            if (selected) {
              _selectedDays.clear();
              _selectedDays.add(_everyDay);
            } else {
              _selectedDays.remove(_everyDay);
            }
          } else {
            // If selecting a specific day, remove "Every day" option
            _selectedDays.remove(_everyDay);

            if (selected) {
              _selectedDays.add(day);
            } else {
              _selectedDays.remove(day);
            }

            // If all days are selected, use "Every day" instead
            if (_selectedDays.length == _daysOfWeek.length) {
              _selectedDays.clear();
              _selectedDays.add(_everyDay);
            }
          }
        });
      },
    );
  }

  String _formatTime(TimeOfDay time) {
    String hour = time.hour.toString().padLeft(2, '0');
    String minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
