/// 📁 File: lib/src/features/camera/presentation/views/common/call_adjust_scr.dart
///
/// ✅ Mục đích:
/// Màn hình điều chỉnh âm lượng cuộc gọi và chế độ liên lạc cho thiết bị.
///
/// ✅ Chức năng:
/// - Hiển thị 2 chế độ: Hoạt động và Liên lạc nội bộ.
/// - Mô tả từng chế độ bằng RichText.
/// - Cho phép người dùng chỉnh âm lượng loa và micro bằng slider.
/// - Nút khôi phục về mức âm lượng mặc định.
///
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:camera_app/src/widgets/customIcon/custom_icons_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 👉 Widget chính của màn hình điều chỉnh cuộc gọi.
/// Nhận dữ liệu `title` từ `ModalRoute.arguments`.
class SettingPhoneScreen extends StatefulWidget {
  const SettingPhoneScreen({super.key});

  @override
  State<SettingPhoneScreen> createState() => _SettingPhoneScreenState();
}

class _SettingPhoneScreenState extends State<SettingPhoneScreen> {
  /// 👉 Giá trị mặc định dùng để điều chỉnh âm lượng loa & mic (dùng chung biến).
  double batteryValue = 15;
  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    String? title = args?['title'];
    final localizations = S.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('$title', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp)),
        iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          spacing: 16.h,
          children: [
            SizedBox(height: 0.h),
            Container(
              color: Theme.of(context).cardColor,
              padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 20.sp),
              child: Column(
                spacing: 16.sp,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.of(context)!.camera_call_mode,
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 16.sp),
                  ),
                  Row(
                    spacing: 10.w,
                    children: [
                      Expanded(
                        child: Container(
                          padding: EdgeInsetsDirectional.all(20.sp),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12.r),

                            color: AppTheme.lightSecondaryColor.withOpacity(0.09),
                          ),
                          child: columnIcons(
                            title: S.of(context)!.operation_mode,
                            fontSize: 16.sp,
                            icon: Icons.phone_in_talk_outlined,
                            color: AppTheme.lightTextSecondaryColor,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          padding: EdgeInsetsDirectional.all(20.sp),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: AppTheme.lightSecondaryColor, width: 1.sp),
                            color: AppTheme.lightSecondaryColor.withOpacity(0.09),
                          ),
                          child: columnIcons(
                            title: S.of(context)!.intercom_mode,
                            fontSize: 15.sp,
                            icon: Icons.multitrack_audio_sharp,
                            color: AppTheme.lightSecondaryColor,
                            textColor: AppTheme.lightSecondaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: RichText(
                      textAlign: TextAlign.justify,
                      text: TextSpan(
                        children: [
                          TextSpan(text: "${localizations?.phone_mode_description}; \n"),
                          TextSpan(text: "${localizations?.intercom_mode_description}\n"),
                          TextSpan(text: "${localizations?.call_mode_tip}\n"),
                        ],
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 14.sp),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              color: Theme.of(context).cardColor,
              padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 20.sp),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.start,
                spacing: 16.sp,
                children: [
                  Text(
                    S.of(context)!.adjust_volume,
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 16.sp),
                  ),
                  Column(
                    spacing: 16.sp,
                    children: [
                      /// 👉 Widget tái sử dụng để hiển thị từng dòng điều chỉnh âm thanh, gồm icon + label + chỉ số bên phải.
                      option_call(icons: Icons.volume_up, titleIcon: S.of(context)!.volume_speaker),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: Colors.orange,
                          inactiveTrackColor: Colors.grey.shade300,
                          thumbColor: Colors.orange,
                          overlayColor: Colors.orange.withOpacity(0.2),
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10.0),
                          trackHeight: 8.0,
                          padding: EdgeInsets.only(bottom: 0.0),
                        ),
                        child: Slider(
                          min: 10,
                          max: 30,
                          value: batteryValue,
                          onChanged: (value) {
                            setState(() {
                              batteryValue = value;
                            });
                          },
                        ),
                      ),
                      option_call(icons: Icons.mic, titleIcon: "90"),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: Colors.orange,
                          inactiveTrackColor: Colors.grey.shade300,
                          thumbColor: Colors.orange,
                          overlayColor: Colors.orange.withOpacity(0.2),
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10.0),
                          trackHeight: 8.0,
                          padding: EdgeInsets.only(bottom: 0.0),
                        ),
                        child: Slider(
                          min: 10,
                          max: 30,
                          value: batteryValue,
                          onChanged: (value) {
                            setState(() {
                              batteryValue = value;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            CustomBottom(
              onPressed: () {},
              title: "${localizations?.restore_default_volume}",
              vertical: 30.0,
              horizontal: 33.33,
            ),
          ],
        ),
      ),
    );
  }
}

class option_call extends StatelessWidget {
  const option_call({super.key, required this.icons, required this.titleIcon});
  final IconData icons;
  final String titleIcon;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(spacing: 10.sp, children: [Icon(icons), Text(titleIcon)]),
        Text('95'),
      ],
    );
  }
}
