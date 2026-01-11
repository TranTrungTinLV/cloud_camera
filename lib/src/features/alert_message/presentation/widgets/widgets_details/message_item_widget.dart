import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/alert_message/domain/entities/message_entity.dart';
import 'package:camera_app/src/features/alert_message/presentation/bloc/alert_bloc.dart';
import 'package:camera_app/src/features/alert_message/presentation/views/warning_scr.dart';
import 'package:camera_app/src/features/alert_message/presentation/widgets/encrypted_image.dart';
import 'package:camera_app/src/features/alert_message/presentation/widgets/original_image_viewer.dart';
import 'package:camera_app/src/features/alert_message/utils/message_code_utils.dart';
import 'package:camera_app/src/widgets/card/customCard.dart';
import 'package:camera_app/src/widgets/toast/toast_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Widget hiển thị một message item trong danh sách
/// Hỗ trợ chế độ xem bình thường và chế độ chọn (long press)
class MessageItemWidget extends StatelessWidget {
  final TuyaMessage message;
  final DateTime selectedDay;
  final bool isLongMode;
  final Set<String> selectedIds;
  final Map<String, ImageProvider> imageCache;
  final List<TuyaMessage> allMessages;
  final bool embedded;
  final VoidCallback onLongPress;
  final ValueChanged<bool> onSelectedChanged;
  final VoidCallback? onDelete;

  const MessageItemWidget({
    super.key,
    required this.message,
    required this.selectedDay,
    required this.isLongMode,
    required this.selectedIds,
    required this.imageCache,
    required this.allMessages,
    this.embedded = false,
    required this.onLongPress,
    required this.onSelectedChanged,
    this.onDelete,
  });

  static const MethodChannel _channel = MethodChannel("tuya_alert_message");

  String? _firstPic(dynamic value) {
    if (value is List && value.isNotEmpty) {
      final first = value.first;
      if (first is String) return first.replaceAll('[', '').replaceAll(']', '');
    } else if (value is String) {
      return value.replaceAll('[', '').replaceAll(']', '');
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final labelVi = MessageCodeUtils.viLabelFromMsgCode(message.msgCode, message.msgTypeContent, context);
    final imgUrl = _firstPic(message.attachPics);
    final today = DateTime.now();
    final isToday = selectedDay.year == today.year && selectedDay.month == today.month && selectedDay.day == today.day;
    debugPrint(
      "🟢 MessageItemWidget build for msgSrcId=${message.msgSrcId}, isToday=$isToday, title=${message.deviceName}",
    );
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.r), color: Theme.of(context).cardColor),
      child: Stack(
        children: [
          Row(
            spacing: 10.w,
            children: [
              Expanded(
                child: GestureDetector(
                  onLongPress: onLongPress,
                  onTap: () => _handleTap(context, imgUrl, isToday),
                  child: CardCustom(
                    description: formatWhen(message),
                    description2: labelVi,
                    title: message.msgContent,
                    embedded: embedded,
                    iconCamera: _firstPic(message.icon),
                    img: imageCache[imgUrl] ?? (imgUrl ?? 'assets/images/camera.png'),
                    customImage:
                        (imgUrl != null && (message.isEncryption == true))
                            ? EncryptedImage(attachPicOrUrl: imgUrl, isEncryption: true, width: 110.w, height: 60.h)
                            : null,
                    labelRight: MessageCodeUtils.getIcon(message.msgCode),
                  ),
                ),
              ),

              if (isLongMode)
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  spacing: 16.h,
                  children: [
                    // Delete button
                    GestureDetector(
                      onTap: () => _handleDelete(context),
                      child: Container(
                        padding: EdgeInsets.all(10.sp),
                        color: Colors.transparent,
                        child: Container(
                          padding: EdgeInsets.all(10.sp),
                          decoration: BoxDecoration(
                            color: AppTheme.lightPrimaryColor,
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Icon(Icons.delete, color: AppTheme.lightBackgroundColor, size: 24.sp),
                        ),
                      ),
                    ),
                    // Checkbox
                    Container(
                      width: 46.w,
                      height: 46.h,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10.r)),
                      child: Checkbox(
                        value: selectedIds.contains(message.id),
                        side: MaterialStateBorderSide.resolveWith(
                          (states) => BorderSide(width: 1.0, color: AppTheme.getTextColor(context)),
                        ),
                        onChanged: (value) {
                          onSelectedChanged(value ?? false);
                          debugPrint("🟩 Selected IDs: $selectedIds");
                        },
                        checkColor: AppTheme.lightPrimaryColor,
                        activeColor: AppTheme.lightBackgroundColor,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _handleDelete(BuildContext context) {
    // Notify parent to handle deletion
    onDelete?.call();
  }

  Future<void> _handleTap(BuildContext context, String? imgUrl, bool isToday) async {
    if (imgUrl == null) return;

    String? extractEncryptKey(String raw) {
      final at = raw.lastIndexOf('@');
      if (at == -1) return null;
      return raw.substring(at + 1).trim();
    }

    String stripKeyFromUrl(String raw) {
      final at = raw.lastIndexOf('@');
      return at == -1 ? raw : raw.substring(0, at);
    }

    final key = extractEncryptKey(imgUrl);
    final pathOnly = stripKeyFromUrl(imgUrl);

    try {
      context.read<AlertBloc>().add(MarkMessageAsReadEvent(msgType: message.msgType, msgSrcId: message.id));

      if (isToday && pathOnly.isNotEmpty) {
        // Image for today: open by URL
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) => OriginalImageViewer(
                  imageUrl: pathOnly,
                  tuyaMessage: message,
                  isToDay: isToday,
                  allMessages: allMessages,
                  id: message.msgSrcId,
                  imageProvider: imageCache[imgUrl],
                ),
          ),
        );
      } else {
        // Historical image: call native decrypt
        final result = await _channel.invokeMethod("downloadAndDecryptToBytes", {"url": pathOnly, "key": key});

        if (result is Uint8List) {
          debugPrint("🧩 decrypt bytes length = ${result.length}");
        }

        if (result is Uint8List && pathOnly.isNotEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (_) => OriginalImageViewer(
                    imageBytes: result,
                    tuyaMessage: message,
                    isToDay: !isToday,
                    id: message.id,
                    allMessages: allMessages,
                    imageProvider: imageCache[imgUrl],
                  ),
            ),
          );
        } else {
          ToastMessage.showErrorToast(S.of(context)!.decryption_failed);
        }
      }
    } catch (e) {}
  }
}
