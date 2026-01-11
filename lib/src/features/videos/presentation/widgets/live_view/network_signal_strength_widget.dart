import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NetworkSignal extends StatefulWidget {
  final String? wifiSignalStrength;
  final String category;

  const NetworkSignal({super.key, this.wifiSignalStrength, required this.category});

  @override
  State<NetworkSignal> createState() => _NetworkSignalState();
}

class _NetworkSignalState extends State<NetworkSignal> {
  @override
  Widget build(BuildContext context) {
    // Hide if no signal data
    if (widget.wifiSignalStrength == null) {
      return SizedBox.shrink();
    }

    // ✅ FIX: 'sp' is a 4G camera category (Smart Phone/SIM)
    final bool is4G = widget.category.toLowerCase() == 'sp' ||
                      widget.category.toLowerCase().contains('4g');
    // Parse signal strength to int
    int signalValue = int.tryParse(widget.wifiSignalStrength!) ?? 0;

    // Determine signal quality and color
    Color signalColor;
    IconData signalIcon;

    if (is4G) {
      // 4G/Cellular icons
      if (signalValue >= 80) {
        signalColor = Colors.green;
        signalIcon = Icons.signal_cellular_4_bar;
      } else if (signalValue >= 60) {
        signalColor = Colors.lightGreen;
        signalIcon = Icons.signal_cellular_4_bar;
      } else if (signalValue >= 40) {
        signalColor = Colors.orange;
        signalIcon = Icons.signal_cellular_alt_2_bar;
      } else if (signalValue >= 20) {
        signalColor = Colors.deepOrange;
        signalIcon = Icons.signal_cellular_alt_1_bar;
      } else {
        signalColor = Colors.red;
        signalIcon = Icons.signal_cellular_0_bar;
      }
    } else {
      // WiFi icons
      if (signalValue >= 80) {
        signalColor = Colors.green;
        signalIcon = Icons.signal_wifi_4_bar_outlined;
      } else if (signalValue >= 60) {
        signalColor = Colors.lightGreen;
        signalIcon = Icons.signal_wifi_4_bar_outlined;
      } else if (signalValue >= 40) {
        signalColor = Colors.orange;
        signalIcon = Icons.network_wifi_3_bar_outlined;
      } else if (signalValue >= 20) {
        signalColor = Colors.deepOrange;
        signalIcon = Icons.network_wifi_2_bar_outlined;
      } else {
        signalColor = Colors.red;
        signalIcon = Icons.network_wifi_1_bar_outlined;
      }
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
      // decoration: BoxDecoration(
      //   color: Colors.white,
      //   borderRadius: BorderRadius.circular(8.r),
      //   border: Border.all(color: signalColor.withOpacity(0.5), width: 1),
      // ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(signalIcon, color: signalColor, size: 18.sp),
          Text(
            is4G ? '4G' : '',
            style: TextStyle(color: AppTheme.lightCard2, fontSize: 12.sp, fontWeight: FontWeight.w500),
          ),
          SizedBox(width: 4.w),
          Text(
            is4G ? '' : '$signalValue%',
            style: TextStyle(color: AppTheme.lightCard2, fontSize: 12.sp, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
