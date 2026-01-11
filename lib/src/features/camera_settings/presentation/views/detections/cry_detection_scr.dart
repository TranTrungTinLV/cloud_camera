import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/camera_settings/presentation/widgets/human_detection_sensitivity_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CryDetectionScreen extends StatefulWidget {
  const CryDetectionScreen({super.key});

  @override
  _CryDetectionScreenState createState() => _CryDetectionScreenState();
}

class _CryDetectionScreenState extends State<CryDetectionScreen> with SingleTickerProviderStateMixin {
  bool isCryDetectionEnabled = false;
  double sensitivityValue = 0.5;
  late AnimationController _animationController;
  late Animation<double> _animation;
  String _sensitivity = 'middle';
  String? title;
  String? deviceId;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(duration: const Duration(milliseconds: 300), vsync: this);
    _animation = CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    title = args?['title'];
    deviceId = args?['deviceId'];
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleCryDetection(bool value) {
    setState(() {
      isCryDetectionEnabled = value;
      if (value) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  void _updateSettings() {
    debugPrint("Không có mã thiết bị");
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('$title', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp)),
        iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Centered Switch Section
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    localizations?.crying_detect_title ?? "",
                    style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w500),
                  ),
                  Switch(value: isCryDetectionEnabled, onChanged: _toggleCryDetection),
                ],
              ),
            ),
            SizedBox(height: 24.h),

            // Sensitivity slider
            HumanDetectionSensitivitySlider(
              initialSensitivity: _sensitivity,
              enabled: isCryDetectionEnabled,
              localization: localizations!,
              onSensitivityChanged: (sensitivity) {
                setState(() {
                  _sensitivity = sensitivity;
                });
                _updateSettings();
              },
            ),
          ],
        ),
      ),
    );
  }
}
