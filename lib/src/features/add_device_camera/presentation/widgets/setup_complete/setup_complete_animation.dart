import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SetupCompleteAnimation extends StatelessWidget {
  final AnimationController progressController;
  final AnimationController rotationController;
  final bool isCompleted;
  final bool hasError;
  final double PI = 3.14159;
  const SetupCompleteAnimation({
    super.key,
    required this.progressController,
    required this.rotationController,
    required this.isCompleted,
    required this.hasError,
  });

  @override
  Widget build(BuildContext context) {
    Color progressColor;
    IconData icon;
    Color iconColor;

    if (hasError) {
      progressColor = Colors.red;
      icon = Icons.error;
      iconColor = Colors.red;
    } else if (isCompleted) {
      progressColor = Colors.green;
      icon = Icons.check_circle;
      iconColor = Colors.green;
    } else {
      progressColor = Colors.orange;
      icon = Icons.bluetooth_connected;
      iconColor = Colors.orange;
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 120.w,
          height: 120.h,
          child: AnimatedBuilder(
            animation: progressController,
            builder: (context, child) {
              return CircularProgressIndicator(
                value: progressController.value,
                strokeWidth: 8.w,
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                backgroundColor: Colors.grey[300],
              );
            },
          ),
        ),
        AnimatedBuilder(
          animation: rotationController,
          builder: (context, child) {
            return Transform.rotate(
              angle: isCompleted || hasError ? 0 : rotationController.value * 2 * PI,
              child: Container(
                width: 60.w,
                height: 60.h,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Icon(icon, size: 30.sp, color: iconColor),
              ),
            );
          },
        ),
      ],
    );
  }
}
