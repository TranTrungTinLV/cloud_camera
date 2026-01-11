import 'package:camera_app/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SetupInstructions extends StatelessWidget {
  final S? localizations;

  const SetupInstructions({super.key, required this.localizations});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 20.h),
        // Title
        Text(
          localizations?.device_reset_pls ?? "Vui lòng đặt lại thiết bị của bạn",
          style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 18.sp),
        ),

        SizedBox(height: 20.h),

        // Indicator instruction
        Text(
          localizations?.ensure_red_blinking_indicator ?? '*Đảm bảo điện báo có màu đỏ nhấp nháy',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 14.sp, height: 1.5),
          textAlign: TextAlign.center,
        ),

        SizedBox(height: 15.h),

        // Step 1 instruction
        _buildInstructionText(localizations?.hold_reset_button_instruction ?? "", context),

        SizedBox(height: 15.h),

        // Step 2 instruction
        _buildInstructionText(
          '*${localizations?.wait_until_light_red_blinking ?? "Nhấn và giữ nút Reset trong 5 giây"}',
          context,
        ),

        SizedBox(height: 15.h),

        // Final note
        _buildInstructionText(localizations?.continue_affter ?? "", context),
      ],
    );
  }

  Widget _buildInstructionText(String text, BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 14.sp, height: 1.5),
      textAlign: TextAlign.center,
    );
  }
}
