import 'package:camera_app/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BuildStatsSectionWidget extends StatefulWidget {
  final int online;
  final int offline;
  const BuildStatsSectionWidget({super.key, required this.online, required this.offline});

  @override
  State<BuildStatsSectionWidget> createState() => _BuildStatsSectionWidgetState();
}

class _BuildStatsSectionWidgetState extends State<BuildStatsSectionWidget> {
  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      padding: EdgeInsets.symmetric(vertical: 2.h),
      decoration: BoxDecoration(
        color: isDarkMode ? Color(0xff4F4F4F) : Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 2))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatItem(widget.online.toString(), s?.online ?? "", !isDarkMode ? Colors.black : Colors.white, context),
          _buildStatItem(
            widget.offline.toString(),
            s?.offline ?? "",
            !isDarkMode ? Colors.grey : Colors.white70,
            context,
          ),
          _buildStatItem("0", s!.no_device_storage, !isDarkMode ? Colors.grey : Colors.white70, context),
        ],
      ),
    );
  }

  Widget _buildStatItem(String number, String label, Color color, context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Text(number, style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.bold, color: color)),
        SizedBox(height: 4.h),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12.sp, color: !isDarkMode ? Colors.grey[600] : Colors.white70),
        ),
      ],
    );
  }
}
