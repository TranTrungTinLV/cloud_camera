import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
/*
 * NotificationTimeBottomSheet - Widget Bottom Sheet hiển thị lựa chọn thời gian nhận tin báo động
 *
 * Cách hoạt động:
 * 1. Widget này tạo ra một bottom sheet cho phép người dùng chọn thời gian nhận thông báo
 * 2. Người dùng có thể chọn một trong các tùy chọn thời gian được cung cấp (2 phút, 4 phút, v.v.)
 * 3. Khi chọn một tùy chọn, nút radio tương ứng sẽ được đánh dấu và hiển thị dấu check
 * 4. Người dùng có thể xác nhận lựa chọn bằng nút "Lưu" hoặc hủy bỏ bằng nút "Trở lại"
 * 5. Khi người dùng nhấn "Lưu", hàm callback onSave sẽ được gọi với giá trị đã chọn
 *
 * Cách sử dụng:
 * - Tạo một hàm showNotificationTimeBottomSheet trong project
 * - Gọi showModalBottomSheet với NotificationTimeBottomSheet làm builder
 * - Truyền các tham số cần thiết: title, options, initialValue, onSave
 * - Xử lý giá trị được chọn trong hàm callback onSave
 *
 * Các tham số:
 * - title: Tiêu đề của bottom sheet
 * - cancelText: Nút hủy bỏ (mặc định là "Trở lại")
 * - saveText: Nút lưu (mặc định là "Lưu")
 * - initialValue: Giá trị được chọn mặc định
 * - options: Danh sách các tùy chọn thời gian
 * - onSave: Hàm callback khi người dùng nhấn nút Lưu
 */

class NotificationTimeBottomSheet extends StatefulWidget {
  final S localization;
  final String? initialValue;
  final List<String> options;
  final Function(String?) onSave;

  const NotificationTimeBottomSheet({
    super.key,
    required this.localization,
    this.initialValue,
    required this.options,
    required this.onSave,
  });

  @override
  State<NotificationTimeBottomSheet> createState() => _NotificationTimeBottomSheetState();
}

class _NotificationTimeBottomSheetState extends State<NotificationTimeBottomSheet> {
  String? _selectedValue;

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Title and close button
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 10, 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.localization.alarm_message_time,
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    widget.localization.exit,
                    style: TextStyle(fontSize: 16.sp, color: AppTheme.lightErrorColor),
                  ),
                ),
              ],
            ),
          ),

          // Divider
          const Divider(height: 1, thickness: 1, color: AppTheme.lightTextSecondaryColor),

          // Options list
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.options.length,
            separatorBuilder:
                (context, index) => const Divider(
                  height: 1,
                  thickness: 1,
                  indent: 20,
                  endIndent: 20,
                  color: AppTheme.lightTextSecondaryColor,
                ),
            itemBuilder: (context, index) {
              final option = widget.options[index];
              final isSelected = _selectedValue == option;

              return ListTile(
                contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 0),
                title: Text("$option ${widget.localization.minute}", style: TextStyle(fontSize: 14.sp)),
                trailing:
                    isSelected
                        ? Container(
                          width: 24.w,
                          height: 24.h,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.blue[500]),
                          child: const Icon(Icons.check, color: Colors.white, size: 18),
                        )
                        : Container(
                          width: 24.w,
                          height: 24.h,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.grey.shade300, width: 2),
                          ),
                        ),
                onTap: () {
                  setState(() {
                    _selectedValue = option;
                  });
                },
              );
            },
          ),
          CustomBottom(onPressed: () {}, title: widget.localization.save, vertical: 20.h),
        ],
      ),
    );
  }
}
