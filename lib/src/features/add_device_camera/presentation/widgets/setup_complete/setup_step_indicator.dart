import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SetupStep {
  final IconData icon;
  final String label;
  final int duration;

  SetupStep({required this.icon, required this.label, required this.duration});
}

class SetupStepIndicator extends StatelessWidget {
  final List<SetupStep> steps;
  final int currentStep;
  final bool hasError;

  const SetupStepIndicator({super.key, required this.steps, required this.currentStep, required this.hasError});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,

          children:
              steps.asMap().entries.map((entry) {
                final index = entry.key;
                final step = entry.value;
                return SizedBox(
                  width: 80.w,
                  child: StepCircle(
                    icon: step.icon,
                    isActive: index <= currentStep,
                    isCompleted: index < currentStep,
                    hasError: hasError && index == currentStep,
                  ),
                );
              }).toList(),
        ),
        SizedBox(height: 12.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children:
              steps.asMap().entries.map((entry) {
                final index = entry.key;
                final step = entry.value;
                return SizedBox(
                  width: 80.w,
                  child: StepLabel(
                    label: step.label,
                    isActive: index <= currentStep,
                    isCompleted: index < currentStep,
                    hasError: hasError && index == currentStep,
                  ),
                );
              }).toList(),
        ),
      ],
    );
  }
}

class StepCircle extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final bool isCompleted;
  final bool hasError;

  const StepCircle({
    super.key,
    required this.icon,
    required this.isActive,
    this.isCompleted = false,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      width: 40.w,
      height: 40.h,
      decoration: BoxDecoration(color: _getBackgroundColor(), shape: BoxShape.circle),
      child: Icon(_getIcon(), size: 20.sp, color: _getIconColor()),
    );
  }

  Color _getBackgroundColor() {
    if (hasError) return AppTheme.lightErrorColor;
    if (isCompleted) return AppTheme.lightSecondButtonColor;
    if (isActive) return AppTheme.lightSecondButtonColor;
    return Colors.grey[300]!;
  }

  IconData _getIcon() {
    if (hasError) return Icons.error;
    if (isCompleted) return Icons.check;
    return icon;
  }

  Color _getIconColor() {
    return (isActive || isCompleted || hasError) ? Colors.white : Colors.grey[600]!;
  }
}

class StepLabel extends StatelessWidget {
  final String label;
  final bool isActive;
  final bool isCompleted;
  final bool hasError;

  const StepLabel({
    super.key,
    required this.label,
    required this.isActive,
    this.isCompleted = false,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80.w,
      child: Text(
        label,
        style: TextStyle(fontSize: 12.sp, fontWeight: _getFontWeight(), color: _getTextColor()),
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  FontWeight _getFontWeight() {
    return (isActive || isCompleted || hasError) ? FontWeight.w500 : FontWeight.normal;
  }

  Color _getTextColor() {
    if (hasError) return AppTheme.lightErrorColor;
    if (isActive || isCompleted) return AppTheme.lightPrimaryColor;
    return Colors.grey;
  }
}
