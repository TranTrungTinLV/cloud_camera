/// -------------------------------------------------------------------------
/// 📁 File: mutiple_tracking_camera_scr_v2.dart
///
/// ✅ OPTIMIZED Multi-Camera với Clean Architecture
///
/// Improvements:
/// - O(1) state updates với BLoC pattern (thay vì O(n) với setState)
/// - SOLID principles: Single Responsibility, tách UI components
/// - DRY: Không còn code trùng lặp portrait/landscape
/// - Testable: Business logic tách riêng trong BLoC
/// - Memory efficient: Chỉ rebuild widgets cần thiết
/// - Widget separation: Tách widgets thành files riêng trong multi_camera/
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/bloc/multi_camera/multi_camera_bloc.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/widgets/multi_camera/empty_state_widget.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/widgets/multi_camera/fullscreen/fullscreen_mode_widget.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/widgets/multi_camera/landscape/landscape_mode_widget.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/widgets/multi_camera/portrait/portrait_mode_widget.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/features/videos/di/video_di.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_event.dart';
import 'package:camera_app/src/features/videos/presentation/services/orientation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Main screen cho multi-camera tracking
class MultipleTrackingCameraScreen extends StatefulWidget {
  const MultipleTrackingCameraScreen({super.key});

  @override
  State<MultipleTrackingCameraScreen> createState() => _MultipleTrackingCameraScreenState();
}

class _MultipleTrackingCameraScreenState extends State<MultipleTrackingCameraScreen> {
  final _orientationService = OrientationService.instance;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _initializeFromArguments();
  }

  void _initializeFromArguments() {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final devices = args?['devices'] as List<TuyaCameraModel>? ?? [];

    if (devices.isNotEmpty) {
      context.read<MultiCameraBloc>().add(InitializeMultiCameraEvent(devices: devices));
    }
  }

  @override
  void dispose() {
    _orientationService.resetOrientation();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: VideoDI.videoControlsBloc,
      child: BlocListener<MultiCameraBloc, MultiCameraState>(
        listenWhen: (previous, current) => previous.selectedCamera != current.selectedCamera,
        listener: (context, state) {
          if (state.selectedCamera != null) {
            context.read<VideoControlsBloc>().add(InitializeUnifiedControlsEvent(state.selectedCamera!.devId));
          }
        },
        child: BlocBuilder<MultiCameraBloc, MultiCameraState>(
          buildWhen:
              (previous, current) =>
                  previous.isFullscreen != current.isFullscreen ||
                  previous.viewMode != current.viewMode ||
                  previous.hasDevices != current.hasDevices ||
                  previous.isInitializing != current.isInitializing,
          builder: (context, state) {
            if (!state.hasDevices) {
              return const EmptyStateWidget();
            }

            return Scaffold(
              backgroundColor: AppTheme.getBackgroundColor(context),
              body: SafeArea(
                child: Stack(
                  children: [
                    OrientationBuilder(
                      builder: (context, orientation) {
                        if (state.isFullscreen) {
                          return const FullscreenModeWidget();
                        }
                        return orientation == Orientation.portrait
                            ? const PortraitModeWidget()
                            : const LandscapeModeWidget();
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
