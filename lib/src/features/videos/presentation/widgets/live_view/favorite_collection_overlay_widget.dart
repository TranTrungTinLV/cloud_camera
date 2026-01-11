import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/ptz_preset/ptz_preset_bloc.dart';
import 'package:camera_app/src/widgets/textFeild/textFormFeild.dart';
import 'package:camera_app/src/widgets/toast/toast_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Widget overlay để thu thập điểm yêu thích (PTZ preset)
class FavoriteCollectionOverlayWidget extends StatelessWidget {
  final TextEditingController favoriteNameController;
  final PTZPresetBloc? ptzPresetBloc;
  final String deviceId;
  final TuyaCameraBloc tuyaCameraBloc;
  final VoidCallback onClose;

  const FavoriteCollectionOverlayWidget({
    super.key,
    required this.favoriteNameController,
    required this.ptzPresetBloc,
    required this.deviceId,
    required this.tuyaCameraBloc,
    required this.onClose,
  });

  void _handleSave(BuildContext context) {
    final name = favoriteNameController.text.trim();
    if (name.isEmpty || ptzPresetBloc == null) {
      ToastMessage.showErrorToast(S.of(context)!.please_enter_location_name);
      return;
    }

    ptzPresetBloc!.add(SetPresetEvent(name));
    onClose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Material(
      color: AppTheme.lightTextColor.withOpacity(0.5), // nền tối mờ như dialog
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 300),
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Center(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 20.w),
            color: Theme.of(context).cardColor, // nền trắng toàn màn
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: 340.w,
                      child: Text(
                        S.of(context)!.collect_favorite_point,
                        style: TextStyle(fontSize: 26.sp, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24.h),

                // Input
                CustomTextFormField(label: S.of(context)!.enter_name, controller: favoriteNameController),

                // Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(onPressed: onClose, child: Text(S.of(context)!.cancel)),
                    SizedBox(width: 12.w),
                    ElevatedButton(onPressed: (){_handleSave(context);}, child: Text(S.of(context)!.save_location)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
