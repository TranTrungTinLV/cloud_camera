import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/alert_message/domain/entities/message_entity.dart';
import 'package:camera_app/src/features/alert_message/presentation/widgets/encrypted_image.dart';
import 'package:camera_app/src/features/alert_message/utils/message_code_utils.dart';
import 'package:camera_app/src/widgets/card/customCard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A widget that displays a single message item in the alert list
/// with optional delete action button when in selection mode
class MessageListItem extends StatelessWidget {
  final TuyaMessage message;
  final bool isLongPressMode;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onDeleteTap;
  final ValueChanged<bool?> onCheckboxChanged;
  final Map<String, dynamic> imageCache;
  final bool embedded;

  const MessageListItem({
    super.key,
    required this.message,
    required this.isLongPressMode,
    required this.isSelected,
    required this.onTap,
    required this.onDeleteTap,
    required this.onCheckboxChanged,
    required this.imageCache,
    this.embedded = false,
  });

  String? _firstPic(dynamic value) {
    if (value is List && value.isNotEmpty) {
      final first = value.first;
      if (first is String) return first.replaceAll('[', '').replaceAll(']', '');
    } else if (value is String) {
      return value.replaceAll('[', '').replaceAll(']', '');
    }
    return null;
  }

  String _formatWhen(TuyaMessage m) {
    DateTime? dt;
    if (m.time != 0) {
      final millis = (m.time < 1000000000000) ? m.time * 1000 : m.time;
      dt = DateTime.fromMillisecondsSinceEpoch(millis);
    }
    if (dt == null || dt.millisecondsSinceEpoch == 0) {
      return m.dateTime.isNotEmpty ? m.dateTime : '';
    }
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final imgUrl = message.attachPics;
    final labelVi = MessageCodeUtils.viLabelFromMsgCode(message.msgCode, message.msgTypeContent, context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      child: Row(
        children: [
          // Card with message details
          Expanded(
            child: GestureDetector(
              onTap: onTap,
              child: CardCustom(
                description: _formatWhen(message),
                description2: labelVi,
                title: message.title,
                embedded: embedded,
                iconCamera: _firstPic(message.icon),
                img: imageCache[imgUrl] ?? imgUrl,
                customImage: (message.isEncryption == true)
                    ? EncryptedImage(
                  attachPicOrUrl: imgUrl,
                  isEncryption: true,
                  width: 110.w,
                  height: 60.h,
                )
                    : null,
                labelRight: MessageCodeUtils.getIcon(message.msgCode),
              ),
            ),
          ),

          // Action column when in long press mode
          if (isLongPressMode)
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 16.h,
              children: [
                // Delete button
                GestureDetector(
                  onTap: onDeleteTap,
                  child: Container(
                    padding: EdgeInsets.all(10.sp),
                    decoration: BoxDecoration(
                      color: AppTheme.lightPrimaryColor,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(
                      Icons.delete,
                      color: AppTheme.lightBackgroundColor,
                      size: 24.sp,
                    ),
                  ),
                ),
                // Checkbox
                Container(
                  width: 46.w,
                  height: 46.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Checkbox(
                    value: isSelected,
                    side: MaterialStateBorderSide.resolveWith(
                          (states) => BorderSide(
                        width: 1.0,
                        color: AppTheme.getTextColor(context),
                      ),
                    ),
                    onChanged: onCheckboxChanged,
                    checkColor: AppTheme.lightPrimaryColor,
                    activeColor: AppTheme.lightBackgroundColor,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
