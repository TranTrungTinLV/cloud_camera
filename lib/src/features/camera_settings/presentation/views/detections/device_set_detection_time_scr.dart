import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/detection_time/detection_time_bloc.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/detection_time/detection_time_event.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/detection_time/detection_time_state.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/common/time_setting_card.dart';
import 'package:camera_app/src/features/camera_settings/presentation/widgets/custom_time_ranger.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Màn hình cấu hình thời gian phát hiện
class SettingDetectionTimeScreen extends StatefulWidget {
  const SettingDetectionTimeScreen({super.key});

  @override
  State<SettingDetectionTimeScreen> createState() => _SettingDetectionTimeScreenState();
}

class _SettingDetectionTimeScreenState extends State<SettingDetectionTimeScreen> {
  String? title;
  String? deviceId;

  // Tracking active selection mode
  String selectedMode = "none";

  // Custom settings tracker - luôn luôn sử dụng dữ liệu này để hiển thị
  Map<String, dynamic> _lastCustomSettings = {
    'startTime': '20:00',
    'endTime': '08:00',
    'days': ['everyday'],
    'enabled': true,
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    title = args?['title'];
    deviceId = args?['deviceId'];

    // Tải cài đặt từ thiết bị khi màn hình được khởi tạo
    if (deviceId != null) {
      context.read<DetectionTimeBloc>().add(DetectionTimeLoaded(deviceId!));
    }
  }

  // Tạo mô tả cho cài đặt thời gian tùy chỉnh
  String _getCustomTimeDescription(Map<String, dynamic> customSettings) {
    final localizations = S.of(context);

    // Lấy danh sách ngày
    final days = customSettings['days'];
    if (days == null) {
      return localizations?.every_day_00_24 ?? "Every day 00:00-24:00";
    }

    // Đảm bảo days được xử lý đúng dưới dạng List
    List<dynamic> daysList = [];
    if (days is List) {
      daysList = days;
    } else {
      return localizations?.every_day_00_24 ?? "Every day 00:00-24:00";
    }

    String daysText = "";

    if (daysList.contains('everyday')) {
      daysText = localizations?.every_day ?? "Every day";
    } else {
      final Map<String, String> dayMapping = {
        'monday': localizations?.monday ?? "Monday",
        'tuesday': localizations?.tuesday ?? "Tuesday",
        'wednesday': localizations?.wednesday ?? "Wednesday",
        'thursday': localizations?.thursday ?? "Thursday",
        'friday': localizations?.friday ?? "Friday",
        'saturday': localizations?.saturday ?? "Saturday",
        'sunday': localizations?.sunday ?? "Sunday",
      };

      List<String> translatedDays = [];
      for (var day in daysList) {
        final String dayStr = day.toString();
        if (dayMapping.containsKey(dayStr)) {
          translatedDays.add(dayMapping[dayStr]!);
        }
      }

      daysText = translatedDays.isEmpty ? localizations?.every_day ?? "Every day" : translatedDays.join(', ');
    }

    // Lấy thời gian bắt đầu và kết thúc
    String startTime = customSettings['startTime'] ?? '00:00';
    String endTime = customSettings['endTime'] ?? '00:00';

    return '$daysText từ $startTime đến $endTime';
  }

  // Xử lý khi người dùng chọn chế độ
  void _selectMode(String mode) {
    setState(() {
      selectedMode = mode;
    });

    if (mode == 'custom') {
      // Chỉ hiển thị bottom sheet mà không cập nhật trạng thái
      _showCustomTimeBottomSheet(context);
    } else {
      // Tắt tất cả các chế độ trước khi bật chế độ mới
      context.read<DetectionTimeBloc>().add(EveningModeToggled(false));
      context.read<DetectionTimeBloc>().add(DayTimeModeToggled(false));

      // Xóa custom settings
      final emptyTimeOfDay = TimeOfDay(hour: 0, minute: 0);
      context.read<DetectionTimeBloc>().add(
        CustomTimeUpdated(startTime: emptyTimeOfDay, endTime: emptyTimeOfDay, selectedDays: []),
      );

      // Bật chế độ được chọn
      switch (mode) {
        case 'evening':
          context.read<DetectionTimeBloc>().add(EveningModeToggled(true));
          break;
        case 'daytime':
          context.read<DetectionTimeBloc>().add(DayTimeModeToggled(true));
          break;
      }

      // Tự động lưu thay đổi
      if (deviceId != null) {
        context.read<DetectionTimeBloc>().add(DetectionTimeSettingsSaved(deviceId!));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(title ?? "", style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp)),
        iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
        centerTitle: true,
      ),
      body: BlocConsumer<DetectionTimeBloc, DetectionTimeState>(
        listener: (context, state) {
          // Xử lý thông báo lỗi
          if (state.status == DetectionTimeStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage ?? S.of(context)!.error_occurred), backgroundColor: Colors.red),
            );
          }

          // Chỉ cập nhật từ state khi không phải đang chọn custom mode
          if (selectedMode != "custom" && state.settings['customMode'] != null) {
            final customMode = state.settings['customMode'];
            if (customMode is Map) {
              // Chỉ cập nhật khi tải lần đầu, không ghi đè dữ liệu đã chọn
              _lastCustomSettings = Map<String, dynamic>.from(customMode);
            }
          }
        },
        builder: (context, state) {
          // Hiển thị tiến trình tải dữ liệu
          if (state.status == DetectionTimeStatus.loading) {
            return Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              SizedBox(height: 12.h),
              // Tùy chọn chế độ ban đêm
              TimeSettingCard(
                title: localizations?.evening_mode ?? "Evening mode",
                description: localizations?.evening_mode_description ?? "Night time detection",
                icon: Icons.nightlight_round,
                iconColor: Colors.purple,
                showCheckbox: true,
                initialChecked: selectedMode == "evening",
                onCheckedChanged: (value) {
                  if (value) {
                    _selectMode('evening');
                  }
                },
              ),
              // Tùy chọn chế độ ban ngày
              TimeSettingCard(
                title: localizations?.day_time_mode ?? "Daytime mode",
                description: localizations?.daily_from_8am_to_20pm ?? "Daytime detection (8:00-20:00)",
                icon: Icons.wb_sunny,
                iconColor: Colors.orange,
                showCheckbox: true,
                initialChecked: selectedMode == "daytime",
                onCheckedChanged: (value) {
                  if (value) {
                    _selectMode('daytime');
                  }
                },
              ),
              // Tùy chọn thời gian tùy chỉnh
              TimeSettingCard(
                title: localizations?.custom_sleep_time ?? "Custom time",
                description:
                    selectedMode == "custom"
                        ? _getCustomTimeDescription(_lastCustomSettings)
                        : (localizations?.every_day_00_24 ?? "Every day 00:00-24:00"),
                icon: Icons.tune,
                iconColor: Colors.blue,
                showCheckbox: true,
                isCustomTimeCard: true, // Đánh dấu đây là card custom time
                initialChecked: selectedMode == "custom",
                onCheckedChanged: (value) {
                  if (value) {
                    _selectMode('custom');
                  }
                },
                onTap: () {
                  _selectMode('custom');
                },
              ),
            ],
          );
        },
      ),
    );
  }

  // Hiển thị bảng chọn thời gian tùy chỉnh
  void _showCustomTimeBottomSheet(BuildContext context) {
    // Sử dụng giá trị từ _lastCustomSettings
    TimeOfDay initialStartTime;
    TimeOfDay initialEndTime;
    List<String> initialSelectedDays = [];

    // Chuyển đổi chuỗi thời gian sang TimeOfDay
    final String startTimeStr = _lastCustomSettings['startTime'] ?? '20:00';
    final String endTimeStr = _lastCustomSettings['endTime'] ?? '08:00';

    try {
      final startTimeParts = startTimeStr.split(':');
      final endTimeParts = endTimeStr.split(':');

      initialStartTime = TimeOfDay(hour: int.parse(startTimeParts[0]), minute: int.parse(startTimeParts[1]));
      initialEndTime = TimeOfDay(hour: int.parse(endTimeParts[0]), minute: int.parse(endTimeParts[1]));

      // Lấy danh sách ngày đã chọn
      final days = _lastCustomSettings['days'];
      if (days is List) {
        initialSelectedDays = days.map((day) => day.toString()).toList();
      }
    } catch (e) {
      // Dùng giá trị mặc định nếu có lỗi
      print('Error parsing time settings: $e');
      initialStartTime = TimeOfDay(hour: 20, minute: 0);
      initialEndTime = TimeOfDay(hour: 8, minute: 0);
      initialSelectedDays = ['everyday'];
    }

    // Hiển thị bảng chọn thời gian tùy chỉnh
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => SingleChildScrollView(
            child: Container(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: CustomSleepTimeWidget(
                initialStartTime: initialStartTime,
                initialEndTime: initialEndTime,
                initialSelectedDays: initialSelectedDays,
                onSave: (startTime, endTime, selectedDays) {
                  // Đầu tiên, cập nhật state local để đảm bảo UI hiển thị ngay
                  final startTimeStr =
                      '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';
                  final endTimeStr =
                      '${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}';

                  setState(() {
                    _lastCustomSettings = {
                      'startTime': startTimeStr,
                      'endTime': endTimeStr,
                      'days': selectedDays,
                      'enabled': true,
                    };
                    selectedMode = "custom";
                  });

                  // Sau đó mới cập nhật bloc state
                  context.read<DetectionTimeBloc>().add(EveningModeToggled(false));
                  context.read<DetectionTimeBloc>().add(DayTimeModeToggled(false));

                  context.read<DetectionTimeBloc>().add(
                    CustomTimeUpdated(startTime: startTime, endTime: endTime, selectedDays: selectedDays),
                  );

                  // Cuối cùng là lưu cài đặt
                  if (deviceId != null) {
                    context.read<DetectionTimeBloc>().add(DetectionTimeSettingsSaved(deviceId!));
                  }
                },
              ),
            ),
          ),
    );
  }
}
