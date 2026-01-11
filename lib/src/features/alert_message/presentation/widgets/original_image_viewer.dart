import 'dart:io';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/alert_message/domain/entities/message_entity.dart';
import 'package:camera_app/src/features/alert_message/presentation/views/detail_warning_scr.dart';
import 'package:camera_app/src/features/alert_message/presentation/views/warning_scr.dart' as MessageCodeUtils;
import 'package:camera_app/src/features/alert_message/presentation/widgets/encrypted_image.dart';
import 'package:camera_app/src/widgets/appBar/custom_appbar_widget.dart';
import 'package:camera_app/src/widgets/toast/toast_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gallery_saver_plus/gallery_saver.dart';
import 'package:path_provider/path_provider.dart';

class OriginalImageViewer extends StatefulWidget {
  final Uint8List? imageBytes;
  final String? imageUrl;
  final TuyaMessage tuyaMessage;
  final List<TuyaMessage>? allMessages;
  final bool? isToDay;
  final String id;
  final ImageProvider? imageProvider;

  const OriginalImageViewer({
    super.key,
    this.imageBytes,
    this.imageUrl,
    required this.tuyaMessage,
    this.allMessages,
    this.isToDay = false,
    this.imageProvider,
    required this.id,
  });

  @override
  State<OriginalImageViewer> createState() => _OriginalImageViewerState();
}

class _OriginalImageViewerState extends State<OriginalImageViewer> {
  /// ValueNotifier để tránh rebuild toàn màn hình
  final ValueNotifier<Uint8List?> currentBytes = ValueNotifier(null);
  final ValueNotifier<String?> currentUrl = ValueNotifier(null);
  final ValueNotifier<String?> selectedMsgId = ValueNotifier(null);
  final ValueNotifier<bool> isLoading = ValueNotifier(false);
  final ValueNotifier<bool> isDownloading = ValueNotifier(false);

  /// Controller để giữ zoom/pan state khi đổi ảnh
  late final TransformationController _transformationController;

  @override
  void initState() {
    super.initState();
    _transformationController = TransformationController();
    currentBytes.value = widget.imageBytes;
    currentUrl.value = widget.imageUrl;
    selectedMsgId.value = widget.tuyaMessage.id;
  }

  String stripKeyFromUrl(String raw) {
    final at = raw.lastIndexOf('@');
    return at == -1 ? raw : raw.substring(0, at);
  }

  String? extractEncryptKey(String raw) {
    final at = raw.lastIndexOf('@');
    if (at == -1) return null;
    return raw.substring(at + 1);
  }

  @override
  void dispose() {
    _transformationController.dispose();
    currentBytes.dispose();
    currentUrl.dispose();
    selectedMsgId.dispose();
    isLoading.dispose();
    isDownloading.dispose();
    super.dispose();
  }

  /// Download image to gallery
  Future<void> _downloadImage() async {
    try {
      isDownloading.value = true;

      if (currentBytes.value != null) {
        // Save from memory bytes
        final tempDir = await getTemporaryDirectory();
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final file = File('${tempDir.path}/alert_image_$timestamp.jpg');
        await file.writeAsBytes(currentBytes.value!);

        final result = await GallerySaver.saveImage(file.path, albumName: 'Camera App');

        if (result == true && mounted) {
          ToastMessage.showSuccessToast(S.of(context)!.saved_photo_to_gallery);
        } else if (mounted) {
          ToastMessage.showErrorToast(S.of(context)!.save_img_failed);
        }

        // Clean up temp file
        await file.delete();
      } else if (currentUrl.value != null) {
        // Save from URL
        final result = await GallerySaver.saveImage(currentUrl.value!, albumName: 'Camera App');

        if (result == true && mounted) {
          ToastMessage.showSuccessToast(S.of(context)!.saved_photo_to_gallery);
        } else if (mounted) {
          ToastMessage.showErrorToast(S.of(context)!.save_img_failed);
        }
      } else if (mounted) {
        ToastMessage.showErrorToast(S.of(context)!.no_img_to_load);
      }
    } catch (e) {
      debugPrint('Error downloading image: $e');
      if (mounted) {
        ToastMessage.showErrorToast('${S.of(context)!.error_when_save_img} ${e.toString()}');
      }
    } finally {
      if (mounted) {
        isDownloading.value = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: widget.tuyaMessage.devName),
      body: Column(
        children: [
          /// 🔹 Chỉ rebuild phần ảnh khi thay đổi
          ValueListenableBuilder<Uint8List?>(
            valueListenable: currentBytes,
            builder: (_, bytes, __) {
              return ValueListenableBuilder<String?>(
                valueListenable: currentUrl,
                builder: (_, url, __) {
                  return ValueListenableBuilder<bool>(
                    valueListenable: isLoading,
                    builder: (_, loading, __) {
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            color: Colors.black,
                            height: 250.h,
                            width: double.infinity,
                            child: InteractiveViewer(
                              transformationController: _transformationController,
                              panEnabled: true,
                              minScale: 1.0,
                              maxScale: 4.0,
                              child:
                                  bytes != null
                                      ? Image.memory(bytes, fit: BoxFit.contain)
                                      : (url != null
                                          ? Image.network(url, fit: BoxFit.contain)
                                          : widget.imageProvider != null
                                          ? Image(image: widget.imageProvider!, fit: BoxFit.contain)
                                          : const SizedBox()),
                            ),
                          ),

                          // 🌀 Overlay loading khi đang decrypt / tải ảnh
                          if (loading)
                            Container(
                              color: Colors.black.withOpacity(0.3),
                              child: const Center(
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                              ),
                            ),
                        ],
                      );
                    },
                  );
                },
              );
            },
          ),

          /// Thanh action nhỏ
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.filter_list_alt, size: 28.sp, color: Colors.grey),
                SizedBox(width: 12.w),
                ValueListenableBuilder<bool>(
                  valueListenable: isDownloading,
                  builder: (_, downloading, __) {
                    return GestureDetector(
                      onTap: downloading ? null : _downloadImage,
                      child:
                          downloading
                              ? SizedBox(
                                width: 28.sp,
                                height: 28.sp,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.grey),
                                ),
                              )
                              : Icon(Icons.download, size: 28.sp, color: Colors.grey),
                    );
                  },
                ),
              ],
            ),
          ),

          /// Danh sách ảnh
          Expanded(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(11.0),
                child: ValueListenableBuilder<String?>(
                  valueListenable: selectedMsgId,
                  builder: (_, selectedId, __) {
                    final all = widget.allMessages ?? [];
                    return ListView.builder(
                      itemCount: all.length,
                      itemBuilder: (context, index) {
                        final msg = all[index];
                        final imgUrl = firstPic(msg.attachPics);
                        if (imgUrl == null) return const SizedBox();

                        final key = extractEncryptKey(imgUrl);
                        final pathOnly = stripKeyFromUrl(imgUrl);
                        final isSelected = selectedId == msg.id;

                        return GestureDetector(
                          onTap: () async {
                            if (pathOnly.isEmpty) return;

                            isLoading.value = true;
                            selectedMsgId.value = msg.id;

                            if (key != null) {
                              final result = await const MethodChannel(
                                "tuya_alert_message",
                              ).invokeMethod("downloadAndDecryptToBytes", {"url": pathOnly, "key": key});
                              if (result is Uint8List) {
                                currentBytes.value = result;
                                currentUrl.value = null;
                              }
                            } else {
                              currentBytes.value = null;
                              currentUrl.value = pathOnly;
                            }

                            isLoading.value = false;
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            curve: Curves.easeInOut,
                            decoration: BoxDecoration(
                              color:
                                  isSelected ? AppTheme.lightPrimaryColor.withOpacity(0.08) : Theme.of(context).cardColor,
                              border: Border.all(
                                color: isSelected ? AppTheme.lightPrimaryColor : Colors.transparent,
                                width: isSelected ? 2 : 0,
                              ),
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            padding: EdgeInsets.all(10.sp),
                            margin: EdgeInsets.only(bottom: 7.h),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Stack(
                                    children: [
                                      Positioned(

                                        child: SizedBox(width: 30.w, child: MessageCodeUtils.getIcon(msg.msgCode)),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.only(left: 40.w),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          spacing: 6.h,
                                          children: [
                                            Text(
                                              msg.msgContent,
                                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                fontSize: 14.sp,
                                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                                color:
                                                    isSelected
                                                        ? AppTheme.lightPrimaryColor
                                                        : AppTheme.getTextColor(context),
                                              ),
                                            ),
                                            Text(
                                              MessageCodeUtils.formatWhen(msg),
                                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                fontSize: 12.sp,
                                                color: AppTheme.getSecondaryTextColor(context),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                EncryptedImage(attachPicOrUrl: imgUrl, isEncryption: true, width: 110.w, height: 60.h),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
