import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ControlIconWidget extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback startHideControlsTimer;

  const ControlIconWidget({
    super.key,
    required this.icon,
    required this.isActive,
    required this.onTap,
    required this.startHideControlsTimer,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onTap();
        startHideControlsTimer();
      },
      child: Container(
        padding: EdgeInsets.all(8.r),
        decoration: BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
        child: Icon(icon, color: isActive ? Colors.red : Colors.white, size: 18.sp),
      ),
    );
  }
}
