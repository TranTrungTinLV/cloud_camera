/// -------------------------------------------------------------------------
/// 📁 wifi_network_item_widget.dart
///
/// ✅ Mục đích:
/// Widget hiển thị thông tin một mạng WiFi trong dropdown list
/// -------------------------------------------------------------------------
library;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wifi_iot/wifi_iot.dart';

class WiFiNetworkItemWidget extends StatelessWidget {
  final WifiNetwork network;
  final String? selectedSSID;
  Color? colourText;
  WiFiNetworkItemWidget({super.key, required this.network, this.colourText, this.selectedSSID});

  @override
  Widget build(BuildContext context) {
    final isSelected = network.ssid == selectedSSID;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      child: Row(
        children: [
          // Icon WiFi với màu theo cường độ tín hiệu
          Icon(_getWifiIcon(network.level ?? -70), size: 16.sp, color: _getSignalColor(network.level ?? -70)),
          SizedBox(width: 8.w),
          // Tên mạng
          Expanded(
            child: Text(
              network.ssid ?? 'Unknown',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color:
                    isSelected
                        ? (isDarkMode ? Colors.white : colourText ?? Colors.white)
                        : isDarkMode
                        ? Colors.white
                        : Colors.black54,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Chỉ hiển thị cường độ tín hiệu
          // Text(
          //   '${network.level ?? -70}dBm',
          //   style: TextStyle(
          //     fontSize: 11.sp,
          //     color: _getSignalColor(network.level ?? -70),
          //     fontWeight: FontWeight.w600,
          //   ),
          // ),
        ],
      ),
    );
  }

  /// Trả về màu signal dựa trên cường độ sóng
  Color _getSignalColor(int signalLevel) {
    if (signalLevel >= -50) return Colors.green; // Tín hiệu rất mạnh
    if (signalLevel >= -60) return Colors.lightGreen; // Tín hiệu tốt
    if (signalLevel >= -70) return Colors.orange; // Tín hiệu trung bình
    return Colors.red; // Tín hiệu yếu
  }

  /// Trả về icon WiFi phù hợp dựa trên cường độ tín hiệu
  IconData _getWifiIcon(int signalLevel) {
    if (signalLevel >= -50) return Icons.wifi; // Tín hiệu rất mạnh
    if (signalLevel >= -60) return Icons.wifi; // Tín hiệu tốt
    if (signalLevel >= -70) return Icons.wifi_2_bar; // Tín hiệu trung bình
    return Icons.wifi_1_bar; // Tín hiệu yếu
  }
}
