/// -------------------------------------------------------------------------
/// 📁 wifi_dropdown_widget.dart
///
/// ✅ Mục đích:
/// Widget dropdown để chọn WiFi với tính năng quét và refresh
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/widgets/wifi_setup/wifi_network_item_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wifi_iot/wifi_iot.dart';

class WiFiDropdownWidget extends StatelessWidget {
  final List<WifiNetwork> wifiList;
  final bool isScanning;
  final String? selectedSSID;
  final ValueChanged<String?> onChanged;
  final VoidCallback onRefresh;
  final Color? colourText;
  const WiFiDropdownWidget({
    super.key,
    required this.wifiList,
    required this.isScanning,
    required this.selectedSSID,
    required this.onChanged,
    required this.onRefresh,
    this.colourText,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    final existsExactlyOnce =
        !isScanning && wifiList.where((e) => (e.ssid ?? '').trim() == (selectedSSID ?? '').trim()).length == 1;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final safeValue = existsExactlyOnce ? selectedSSID : null;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(border: Border.all(color: Colors.grey[300]!), borderRadius: BorderRadius.circular(8.r)),
      child: Row(
        children: [
          Expanded(
            child: DropdownButton<String>(
              isExpanded: true,
              underline: const SizedBox(),
              icon: const SizedBox(), // Ẩn icon mặc định
              hint: _buildDropdownHint(localizations, isDarkMode),
              value: safeValue,
              items: _buildDropdownItems(colourText),
              onChanged: isScanning ? null : onChanged,
            ),
          ),
          _buildRefreshButton(localizations),
        ],
      ),
    );
  }

  Widget _buildDropdownHint(S? localizations, bool isDarkMode) {
    if (isScanning) {
      return Row(
        children: [
          SizedBox(
            width: 16.w,
            height: 16.h,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.grey[600]),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text('${localizations?.finding_wifi ?? ""}...', style: GoogleFonts.inter(color: Colors.white)),
          ),
        ],
      );
    }

    return Row(
      spacing: 8.w,
      children: [
        Icon(Icons.wifi_outlined, size: 16.r, color: Colors.grey[600]),
        Expanded(
          child: Text(
            wifiList.isEmpty
                ? localizations?.wifi_not_found ?? 'Không tìm thấy WiFi'
                : '${localizations?.wifi_selection} (${wifiList.length} ${localizations?.network})',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ),
      ],
    );
  }

  List<DropdownMenuItem<String>> _buildDropdownItems(Color? colourText) {
    return wifiList.map((WifiNetwork network) {
      return DropdownMenuItem<String>(
        value: network.ssid,
        child: WiFiNetworkItemWidget(network: network, colourText: colourText, selectedSSID: selectedSSID),
      );
    }).toList();
  }

  Widget _buildRefreshButton(S? localizations) {
    return Tooltip(
      message: isScanning ? localizations?.wifi_scanning ?? "" : localizations?.wifi_rescan ?? "",
      child: GestureDetector(
        onTap: isScanning ? null : onRefresh,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isScanning ? Colors.grey[100] : Colors.blue[50],
            borderRadius: BorderRadius.circular(6.r),
          ),
          child: AnimatedRotation(
            turns: isScanning ? 1 : 0,
            duration: const Duration(seconds: 1),
            child: Icon(Icons.refresh, size: 18.sp, color: isScanning ? Colors.grey[400] : Colors.blue[600]),
          ),
        ),
      ),
    );
  }
}
