import 'package:camera_app/src/features/multi_tracking/presentation/bloc/multi_camera/multi_camera_bloc.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Header cho chế độ landscape
class LandscapeHeader extends StatelessWidget {
  const LandscapeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MultiCameraBloc, MultiCameraState, TuyaCameraModel?>(
      selector: (state) => state.selectedCamera,
      builder: (context, selectedCamera) {
        if (selectedCamera == null) return const SizedBox.shrink();

        return Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 8.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black.withOpacity(0.7), Colors.transparent],
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                Expanded(
                  child: Text(
                    selectedCamera.name,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.w600),
                  ),
                ),
                SizedBox(width: 48.w),
              ],
            ),
          ),
        );
      },
    );
  }
}
