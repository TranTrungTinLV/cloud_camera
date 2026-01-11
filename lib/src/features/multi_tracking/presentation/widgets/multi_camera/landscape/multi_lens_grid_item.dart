import 'package:camera_app/src/features/multi_tracking/presentation/widgets/multi_camera/multi_camera_item.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Widget container cho multi-lens camera trong grid
/// Gom nhóm các lens lại thành 1 cell và hiển thị border chung
class MultiLensGridItem extends StatelessWidget {
  final TuyaCameraModel device;
  final List<MultiCameraItem> lensItems;
  final bool isSelected;
  final VoidCallback? onTap;
  final bool isVertical; // 🆕 Control vertical stacking

  const MultiLensGridItem({
    super.key,
    required this.device,
    required this.lensItems,
    this.isSelected = false,
    this.onTap,
    this.isVertical = false, // Default horizontal
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: isSelected ? const Color(0xFFF1874C) : Colors.transparent, width: 3),
          color: Colors.black,
        ),
        // Clip nội dung để border bo tròn đẹp
        child: ClipRRect(
          borderRadius: BorderRadius.circular(5.r),
          child: lensItems.length == 2 ? _buildDualLensLayout() : _buildMultiLensLayout(),
        ),
      ),
    );
  }

  Widget _buildDualLensLayout() {
    if (isVertical) {
      // Stack vertically (Column)
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: lensItems[0]),
          const Divider(height: 2, color: Colors.black),
          Expanded(child: lensItems[1]),
        ],
      );
    }
    // Side-by-side (Row)
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: lensItems[0]),
        const VerticalDivider(width: 2, color: Colors.black),
        Expanded(child: lensItems[1]),
      ],
    );
  }

  Widget _buildMultiLensLayout() {
    // Layout cho 3+ lens (dạng lưới nhỏ hoặc stack)
    // Tạm thời support tối đa 4 lens dạng grid 2x2
    return Column(
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: lensItems[0]),
              const VerticalDivider(width: 2, color: Colors.black),
              Expanded(child: lensItems.length > 1 ? lensItems[1] : Container(color: Colors.black)),
            ],
          ),
        ),
        if (lensItems.length > 2) ...[
          const Divider(height: 2, color: Colors.black),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: lensItems[2]),
                const VerticalDivider(width: 2, color: Colors.black),
                Expanded(child: lensItems.length > 3 ? lensItems[3] : Container(color: Colors.black)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
