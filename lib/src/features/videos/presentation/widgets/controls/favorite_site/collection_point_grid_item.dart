import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/alert_message/presentation/widgets/encrypted_image.dart';
import 'package:camera_app/src/features/videos/domain/entities/preset_item.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/ptz_preset/ptz_preset_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Widget hiển thị một item trong grid collection point
class CollectionPointGridItem extends StatefulWidget {
  final PresetItem item;
  final PTZPresetBloc ptzPresetBloc;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback? onRename;
  final bool isEditMode;
  final bool isSelected;
  const CollectionPointGridItem({
    super.key,
    required this.item,
    required this.ptzPresetBloc,
    required this.onTap,
    required this.onDelete,
    this.onRename,
    this.isEditMode = false, required this.isSelected,
  });

  @override
  State<CollectionPointGridItem> createState() => _CollectionPointGridItemState();
}

class _CollectionPointGridItemState extends State<CollectionPointGridItem> {

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Content Layer (Bottom)
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              debugPrint("id::::${widget.item.id}");
              if (widget.isEditMode) return;
              widget.onTap();
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Ảnh
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: widget.isSelected ? Colors.orange : Colors.transparent,
                        width: 2.w,
                      ),
                    ),
                    child: IgnorePointer(
                      ignoring: true,
                      child:
                          widget.item.pic != null && widget.item.pic!.isNotEmpty
                              ? EncryptedImage(
                                attachPicOrUrl:
                                    widget.item.encryption != null && widget.item.encryption!.isNotEmpty
                                        ? '${widget.item.pic}@${widget.item.encryption}'
                                        : widget.item.pic!,
                                width: double.infinity,
                                height: double.infinity,
                                fit: BoxFit.cover,
                                borderRadius: BorderRadius.circular(12.r),
                                isEncryption: widget.item.encryption != null && widget.item.encryption!.isNotEmpty,
                                placeholder: Center(child: CircularProgressIndicator(strokeWidth: 2.w)),
                                errorWidget: Center(
                                  child: Icon(Icons.video_camera_back, size: 48.sp, color: Colors.grey[400]),
                                ),
                              )
                              : Center(child: Icon(Icons.video_camera_back, size: 48.sp, color: Colors.grey[400])),
                    ),
                  ),
                ),
                // Tên vị trí với icon edit bên cạnh
                SizedBox(height: 4.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        widget.item.name ?? 'Unnamed',
                        style: TextStyle(
                          color: AppTheme.getTextColor(context),
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    // Icon edit bên cạnh tên - chỉ hiện khi edit mode
                    if (widget.isEditMode && widget.onRename != null) ...[
                      SizedBox(width: 4.w),
                      GestureDetector(onTap: widget.onRename, child: Icon(Icons.edit, size: 14.sp, color: Colors.grey)),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),

        // Delete Button Layer (Top Right) - chỉ hiện khi edit mode
        if (widget.isEditMode)
          Positioned(
            top: 0,
            right: 0,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                customBorder: CircleBorder(),
                onTap: () {
                  showDialog(
                    context: context,
                    builder:
                        (ctx) => AlertDialog(
                          title: Text(S.of(context)!.confirm_delete),
                          content: Text(S.of(context)!.delete_favorite_location_confirm),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(S.of(context)!.cancel)),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(ctx);
                                widget.onDelete();
                              },
                              style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 242, 96, 86)),
                              child: Text(S.of(context)!.delete, style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                  );
                },
                child: Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.8), shape: BoxShape.circle),
                  child: Icon(Icons.close, size: 20.sp, color: Colors.red),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
