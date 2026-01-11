import 'package:camera_app/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Widget hiển thị thanh trượt để điều chỉnh độ nhạy cho tính năng phát hiện hình người
class HumanDetectionSensitivitySlider extends StatefulWidget {
  // Độ nhạy ban đầu (low, middle, high)
  final String initialSensitivity;
  final S localization;
  // Callback khi người dùng thay đổi độ nhạy
  final Function(String) onSensitivityChanged;

  // Điều khiển trạng thái hiển thị của slider
  final bool enabled;

  const HumanDetectionSensitivitySlider({
    super.key,
    required this.initialSensitivity,
    required this.onSensitivityChanged,
    required this.enabled,
    required this.localization,
  });

  @override
  State<HumanDetectionSensitivitySlider> createState() => _HumanDetectionSensitivitySliderState();
}

class _HumanDetectionSensitivitySliderState extends State<HumanDetectionSensitivitySlider> {
  // Giá trị slider (0.0 đến 2.0)
  late double _sliderValue;
  late S _localization;
  // Độ nhạy hiện tại (low, middle, high)
  late String _currentSensitivity;

  // Ánh xạ từ độ nhạy kiểu chuỗi sang giá trị slider
  final Map<String, double> _sensitivityValues = {'low': 0.0, 'middle': 1.0, 'high': 2.0};

  // Ánh xạ từ giá trị slider sang độ nhạy kiểu chuỗi
  String _getSensitivityFromValue(double value) {
    if (value <= 0.5) return 'low';
    if (value <= 1.5) return 'middle';
    return 'high';
  }

  @override
  void initState() {
    super.initState();
    // Khởi tạo giá trị ban đầu
    _currentSensitivity = widget.initialSensitivity;
    _sliderValue = _sensitivityValues[widget.initialSensitivity] ?? 1.0; // mặc định là middle
    _localization = widget.localization;
  }

  @override
  void didUpdateWidget(HumanDetectionSensitivitySlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Cập nhật nếu độ nhạy từ bên ngoài thay đổi
    if (oldWidget.initialSensitivity != widget.initialSensitivity) {
      _currentSensitivity = widget.initialSensitivity;
      _sliderValue = _sensitivityValues[widget.initialSensitivity] ?? 1.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Chỉ hiển thị slider khi tính năng được bật
    return widget.enabled
        ? Container(
          // color: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hiển thị tiêu đề và giá trị hiện tại
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_localization.sensitivity, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500)),
                  // Text(
                  //   _getSensitivityLabel(_currentSensitivity),
                  //   style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
                  // ),
                ],
              ),
              SizedBox(height: 8.h),

              // Hiển thị nhãn cho các mức độ nhạy
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_localization.low, style: TextStyle(fontSize: 12.sp)),
                  Text(_localization.medium, style: TextStyle(fontSize: 12.sp)),
                  Text(_localization.high, style: TextStyle(fontSize: 12.sp)),
                ],
              ),

              // Thanh trượt điều chỉnh độ nhạy
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4.h,
                  thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8.r),
                  overlayShape: RoundSliderOverlayShape(overlayRadius: 16.r),
                  activeTrackColor: Colors.blue,
                  inactiveTrackColor: Colors.grey[300],
                  thumbColor: Colors.blue,
                  overlayColor: Colors.blue.withOpacity(0.3),
                ),
                child: Slider(
                  value: _sliderValue,
                  min: 0,
                  max: 2,
                  divisions: 2,
                  onChanged: (value) {
                    setState(() {
                      _sliderValue = value;
                      _currentSensitivity = _getSensitivityFromValue(value);
                    });
                    widget.onSensitivityChanged(_currentSensitivity);
                  },
                ),
              ),
            ],
          ),
        )
        : SizedBox.shrink(); // Ẩn widget khi tính năng bị tắt
  }
}
