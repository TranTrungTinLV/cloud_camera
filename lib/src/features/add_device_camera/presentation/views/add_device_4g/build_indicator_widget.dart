import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BuildPageIndicatorWidget extends StatelessWidget {
  final int currentIndex; // index hiện tại
  final int itemCount; // tổng số dot

  const BuildPageIndicatorWidget({
    super.key,
    required this.currentIndex,
    this.itemCount = 3, // mặc định có 3 dot
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(itemCount, (index) {
        final isActive = index == currentIndex;
        return Padding(padding: EdgeInsets.symmetric(horizontal: 4.w), child: _buildPaginationDot(context, isActive));
      }),
    );
  }

  Widget _buildPaginationDot(BuildContext context, bool isActive) {
    return Container(
      width: 8.w,
      height: 8.w,
      decoration: BoxDecoration(
        color: isActive ? AppTheme.getPrimaryColor(context) : Colors.black.withOpacity(0.3),
        shape: BoxShape.circle,
      ),
    );
  }
}
