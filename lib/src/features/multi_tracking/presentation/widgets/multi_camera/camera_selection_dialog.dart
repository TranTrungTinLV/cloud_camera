/// -------------------------------------------------------------------------
/// 📁 File: camera_selection_dialog.dart
///
/// ✅ Mục đích: Dialog chọn camera để xem đồng thời (giống Imou Life)
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CameraSelectionDialog extends StatefulWidget {
  final List<TuyaCameraModel> allDevices;
  final List<String> selectedDeviceIds;
  final int maxSelection;
  final ValueChanged<List<String>> onConfirm;

  const CameraSelectionDialog({
    super.key,
    required this.allDevices,
    required this.selectedDeviceIds,
    this.maxSelection = 9,
    required this.onConfirm,
  });

  static Future<void> show({
    required BuildContext context,
    required List<TuyaCameraModel> allDevices,
    required List<String> selectedDeviceIds,
    int maxSelection = 9,
    required ValueChanged<List<String>> onConfirm,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (ctx) => CameraSelectionDialog(
            allDevices: allDevices,
            selectedDeviceIds: selectedDeviceIds,
            maxSelection: maxSelection,
            onConfirm: onConfirm,
          ),
    );
  }

  @override
  State<CameraSelectionDialog> createState() => _CameraSelectionDialogState();
}

class _CameraSelectionDialogState extends State<CameraSelectionDialog> {
  late Set<String> _selectedIds;
  bool get _isAllSelected => _selectedIds.length == widget.allDevices.where((d) => d.isOnline).length;

  @override
  void initState() {
    super.initState();
    _selectedIds = Set.from(widget.selectedDeviceIds);
  }

  void _toggleSelection(String deviceId) {
    setState(() {
      if (_selectedIds.contains(deviceId)) {
        _selectedIds.remove(deviceId);
      } else if (_selectedIds.length < widget.maxSelection) {
        _selectedIds.add(deviceId);
      }
    });
  }

  void _toggleSelectAll() {
    setState(() {
      if (_isAllSelected) {
        _selectedIds.clear();
      } else {
        _selectedIds = widget.allDevices.where((d) => d.isOnline).take(widget.maxSelection).map((d) => d.devId).toSet();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final localization = S.of(context)!;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      height: screenHeight * 0.7,
      decoration: BoxDecoration(
        color: AppTheme.getSurfaceColor(context),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Column(
        children: [_buildHeader(localization), Expanded(child: _buildCameraList()), _buildFooter(localization)],
      ),
    );
  }

  Widget _buildHeader(S localization) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.shade300, width: 0.5))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            localization.select_channel ?? "Chọn kênh",
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: AppTheme.getTextColor(context)),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.close, size: 24.sp),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraList() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      itemCount: widget.allDevices.length,
      itemBuilder: (context, index) {
        final device = widget.allDevices[index];
        return _buildCameraItem(device);
      },
    );
  }

  Widget _buildCameraItem(TuyaCameraModel device) {
    final isSelected = _selectedIds.contains(device.devId);
    final isOnline = device.isOnline;
    final localization = S.of(context);
    return InkWell(
      onTap: () => _toggleSelection(device.devId),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        child: Row(
          children: [
            _buildCheckbox(isSelected, isOnline),
            SizedBox(width: 12.w),
            _buildThumbnail(device, isOnline, localization!),
            SizedBox(width: 12.w),
            Expanded(child: _buildDeviceInfo(device, isOnline, localization)),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckbox(bool isSelected, bool isOnline) {
    return Container(
      width: 24.w,
      height: 24.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected ? AppTheme.lightPrimaryColor : Colors.transparent,
        border: Border.all(
          color: isOnline ? (isSelected ? AppTheme.lightPrimaryColor : Colors.grey) : Colors.grey.shade400,
          width: 2,
        ),
      ),
      child: isSelected ? Icon(Icons.check, size: 16.sp, color: Colors.white) : null,
    );
  }

  Widget _buildThumbnail(TuyaCameraModel device, bool isOnline, S localization) {
    return Container(
      width: 100.w,
      height: 60.h,
      decoration: BoxDecoration(color: Colors.grey.shade800, borderRadius: BorderRadius.circular(8.r)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (device.thumbnailPath != null && device.thumbnailPath!.isNotEmpty)
              Image.network(
                device.thumbnailPath!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildPlaceholderIcon(),
              )
            else
              _buildPlaceholderIcon(),
            if (!isOnline)
              Container(
                color: Colors.black54,
                alignment: Alignment.center,
                child: Text(
                  localization.offline ?? 'Offline',
                  style: TextStyle(color: Colors.white, fontSize: 10.sp, fontWeight: FontWeight.w500),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderIcon() {
    return Container(
      color: Colors.grey.shade800,
      child: Icon(Icons.videocam, color: Colors.grey.shade600, size: 30.sp),
    );
  }

  Widget _buildDeviceInfo(TuyaCameraModel device, bool isOnline, S localization) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          device.name,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: isOnline ? AppTheme.getTextColor(context) : Colors.grey.shade500,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (!isOnline) ...[
          SizedBox(height: 4.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
            decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(4.r)),
            child: Text(
              localization.offline ?? 'Offline',
              style: TextStyle(fontSize: 10.sp, color: Colors.grey.shade600),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFooter(S localization) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: Colors.grey.shade300, width: 0.5))),
      child: SafeArea(
        child: Row(children: [_buildSelectAllButton(), SizedBox(width: 16.w), Expanded(child: _buildConfirmButton())]),
      ),
    );
  }

  Widget _buildSelectAllButton() {
    final localization = S.of(context);
    return InkWell(
      onTap: _toggleSelectAll,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 24.w,
            height: 24.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _isAllSelected ? AppTheme.lightPrimaryColor : Colors.transparent,
              border: Border.all(color: _isAllSelected ? AppTheme.lightPrimaryColor : Colors.grey, width: 2),
            ),
            child: _isAllSelected ? Icon(Icons.check, size: 16.sp, color: Colors.white) : null,
          ),
          SizedBox(width: 8.w),
          Text(
            localization?.select_all ?? 'Select All',
            style: TextStyle(fontSize: 14.sp, color: AppTheme.getTextColor(context)),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmButton() {
    final hasSelection = _selectedIds.isNotEmpty;
    final localization = S.of(context);
    return ElevatedButton(
      onPressed:
          hasSelection
              ? () {
                widget.onConfirm(_selectedIds.toList());
                Navigator.pop(context);
              }
              : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.lightPrimaryColor,
        disabledBackgroundColor: Colors.grey.shade300,
        padding: EdgeInsets.symmetric(vertical: 12.h),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25.r)),
      ),
      child: Text(
        localization?.live_view ?? 'View Live',
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.w600,
          color: hasSelection ? Colors.white : Colors.grey.shade500,
        ),
      ),
    );
  }
}
