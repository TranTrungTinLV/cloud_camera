import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class statusDevice extends StatelessWidget {
  const statusDevice({super.key, required this.colour, required this.titleStatus});
  final Color colour;
  final String titleStatus;
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: 8.w,
      children: [
        Container(decoration: BoxDecoration(shape: BoxShape.circle, color: colour), width: 12.w, height: 12.h),
        Text(titleStatus, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 15.sp)),
      ],
    );
  }
}
