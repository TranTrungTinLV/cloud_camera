/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/videos/presentation/widgets/live_view/video_section_widget.dart
///
/// ✅ Mục đích:
/// Widget hiển thị phần video stream trong Live View với recording overlay
///
/// ✅ Chức năng chính:
/// - Hiển thị video stream hoặc private mode notification
/// - Xử lý loading states với overlay
/// - Tích hợp fullscreen navigation
/// - Hiển thị recording overlay như overlay lên trên video stream
/// - Tích hợp controls mới với loading và fullscreen button
///
/// ✅ Sử dụng:
/// VideoSectionWidget(
///   device: deviceEntity,
///   videoControlsState: state,
/// )
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/error_handler.dart';
import 'package:camera_app/src/features/camera_settings/domain/entities/wifi_signal_result.dart';
import 'package:camera_app/src/features/multi_tracking/domain/entities/video_split_info.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_event.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_state.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/live_view/live_video_controls_widget.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/live_view/multi_lens_video_widget.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/live_view/reconnecting_overlay_widget.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/live_view/recording_bottom_overlay_widget.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/live_view/video_fullscreen_widget.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/live_view/video_stream_widget.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/private_mode_notification_widget.dart';
import 'package:camera_app/src/features/videos/utils/camera_network_detector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class VideoSectionWidget extends StatefulWidget {
  final TuyaCameraEntity device;
  final VideoControlsState videoControlsState;
  final VoidCallback? onFullScreenPressed;
  final bool isPrivateModeEnabled;
  final S localizations;
  final bool isFullScreen;
  final VoidCallback? onPipStarted;
  final VoidCallback? onClose;
  final VoidCallback? pipFullScreen;
  final bool? isReturningFromPlayback;
  final WifiSignalResult? wifiSignalResult;

  /// Multi-lens video segmentation model (null for single lens cameras)
  final VideoSegmentationModel? segmentationModel;

  /// 🔥 FIX: Flag to indicate segmentation model is still loading
  /// When true, we defer creating native view to avoid dispose when switching to multi-lens
  final bool isSegmentationModelLoading;

  /// Callback when a lens is selected in multi-lens mode
  final ValueChanged<int>? onLensSelected;

  /// Multi-lens layout mode (controlled from parent)
  final MultiLensLayoutMode? multiLensLayoutMode;

  /// Whether to show overlay controls (voice, fullscreen buttons)
  final bool showOverlayControls;

  /// Callback when user taps on video area
  final VoidCallback? onVideoTap;

  const VideoSectionWidget({
    super.key,
    required this.isFullScreen,
    required this.device,
    required this.videoControlsState,
    this.onFullScreenPressed,
    required this.localizations,
    required this.isPrivateModeEnabled,

    this.onPipStarted,
    this.onClose,
    this.pipFullScreen,

    this.wifiSignalResult,
    this.isReturningFromPlayback,
    this.segmentationModel,
    this.isSegmentationModelLoading = false, // 🔥 Default to false
    this.onLensSelected,
    this.multiLensLayoutMode,
    this.showOverlayControls = true,
    this.onVideoTap,
  });

  @override
  State<VideoSectionWidget> createState() => _VideoSectionWidgetState();
}

class _VideoSectionWidgetState extends State<VideoSectionWidget> with AutomaticKeepAliveClientMixin, RouteAware {
  // 🔥 FIX: Changed to nullable - defer building until we know camera type
  Widget? _pipContent;
  int _platformViewKey = 0;
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // 🔥 FIX: Don't build native view here - defer until we know segmentationModel
    // This prevents creating single-lens view for multi-lens cameras
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Register route observer to detect when returning from another screen
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      // Will be notified when returning from fullscreen
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  /// 🔥 FIX: Lazy build single-lens pip content
  /// Only builds native view when we're sure this is NOT a multi-lens camera
  Widget _getOrBuildPipContent() {
    _pipContent ??= buildVideoStream(context);
    return _pipContent!;
  }

  // Called when popping back to this screen
  void _onReturnedFromFullscreen() {
    debugPrint('🔄 [VideoSection] Returned from fullscreen - refreshing video view');
    setState(() {
      _platformViewKey++; // Force recreate platform view
      _pipContent = null; // 🔥 FIX: Reset to null, will be rebuilt on next frame
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    // Nếu đang ở chế độ private, hiển thị widget thông báo thay vì video stream
    // ignore: unnecessary_null_comparison
    if (widget.isPrivateModeEnabled) {
      return buildPrivateVideoSection();
    }

    // Luôn hiển thị video section với overlay loading
    return buildVideoSectionWithOverlay(context);
  }

  Widget buildPrivateVideoSection() {
    return SizedBox(
      height: 282.h,
      child: PrivateModeNotificationWidget(device: widget.device, height: 282.h, localizations: widget.localizations),
    );
  }

  Widget buildVideoSectionWithOverlay(BuildContext context) {
    // Check if this is a multi-lens camera
    final isMultiLens = widget.segmentationModel?.supported == true && widget.segmentationModel!.totalSplitNum > 1;

    // 🔥 FIX: Check if we should wait for segmentation model before creating native view
    final shouldDeferNativeView = widget.isSegmentationModelLoading && widget.segmentationModel == null;

    final videoHeight = isMultiLens ? _getMultiLensHeight(widget.segmentationModel!) : 280.h;

    return SizedBox(
      height: videoHeight,
      width: double.infinity,
      child: Stack(
        children: [
          // Show error if streamError exists (same for both multi-lens and single-lens)
          if (widget.videoControlsState.streamError != null)
            Positioned.fill(child: _buildErrorWidget(context))
          else if (isMultiLens)
            Positioned.fill(
              child: MultiLensVideoWidget(
                isFullScreen: widget.isFullScreen,
                deviceId: widget.device.devId,
                segmentationModel: widget.segmentationModel!,
                height: videoHeight,
                onLensSelected: widget.onLensSelected,
                layoutMode: widget.multiLensLayoutMode,
                showInternalControls: false,
                onVideoTap: widget.onVideoTap,
              ),
            )
          // 🔥 FIX: Show placeholder while waiting for segmentation model
          else if (shouldDeferNativeView)
            Positioned.fill(
              child: Container(color: Colors.black),
            )
          else
            Positioned.fill(
              child: Stack(
                children: [
                  // 🔥 FIX: Build single-lens view lazily here
                  Positioned.fill(child: _getOrBuildPipContent()),
                  // Tap layer on top for toggle controls
                  Positioned.fill(
                    child: Listener(
                      behavior: HitTestBehavior.translucent,
                      onPointerDown: (_) {
                        widget.onVideoTap?.call();
                      },
                      child: const SizedBox.expand(),
                    ),
                  ),
                ],
              ),
            ),

          // Live Video Controls - Overlay layer với loading và fullscreen
          // Show when: controls visible OR stream is loading (loading always visible)
          if (widget.showOverlayControls || widget.videoControlsState.isStreamLoading)
            LiveVideoControlsWidget(
              isStreamLoading: widget.videoControlsState.isStreamLoading,
              hasActiveStream: widget.videoControlsState.hasActiveStream,
              isFirstFrameRendered: widget.videoControlsState.isFirstFrameRendered,
              isVoiceEnabled: widget.videoControlsState.isVoiceEnabled,
              // ✅ FIX: Use parent's callback for in-place fullscreen (no view recreation)
              // Falls back to navigation-based fullscreen if callback not provided
              onFullScreenPressed: widget.onFullScreenPressed ?? () => navigateToFullscreen(context),
              onVoicePressed: () => handleVoiceAction(context),
              showFullscreenButton: widget.showOverlayControls && !widget.videoControlsState.isStreamLoading,
              showVoiceButton: widget.showOverlayControls && !widget.videoControlsState.isStreamLoading,
              streamError: widget.videoControlsState.streamError != null,
              isReturningFromPlayback: widget.isReturningFromPlayback,
              showPipButton:
                  widget.showOverlayControls &&
                  !widget.videoControlsState.isStreamLoading &&
                  widget.videoControlsState.hasActiveStream,
              onPipStarted: widget.onPipStarted,
              pipContent: _pipContent,
              onPipClosed: widget.onClose,
              pipFullScreen: widget.pipFullScreen,
            ),

          // Recording Bottom Overlay - Overlay layer (chỉ hiển thị khi có stream và đang recording)
          if (!widget.videoControlsState.isStreamLoading &&
              widget.videoControlsState.hasActiveStream &&
              widget.videoControlsState.isRecording)
            Positioned(
              top: 10.h,
              left: 0,
              right: 0,
              child: Center(
                child: RecordingBottomOverlayWidget(
                  isRecording: widget.videoControlsState.isRecording,
                  recordingDuration: Duration.zero, // Sẽ được tính tự động trong widget
                  deviceId: widget.device.devId,
                ),
              ),
            ),

          // 🔥 AUTO-RECONNECT: Reconnecting Overlay
          Positioned.fill(
            child: ReconnectingOverlayWidget(
              isVisible: widget.videoControlsState.isReconnecting,
              message: widget.videoControlsState.reconnectMessage,
            ),
          ),
        ],
      ),
    );
  }

  /// Calculate height for multi-lens layout based on align type and layout mode
  double _getMultiLensHeight(VideoSegmentationModel model) {
    // PiP mode uses single full view height
    if (widget.multiLensLayoutMode == MultiLensLayoutMode.pip) {
      return 280.h;
    }

    final alignType = model.alignInfo?.alignType ?? 20;
    switch (alignType) {
      case 20: // Vertical stack (dual-lens)
        return 400.h;
      case 21: // Horizontal (dual-lens)
        return 200.h;
      case 31: // 1 top, 2 bottom (triple-lens)
      case 32: // 2 top, 1 bottom (triple-lens)
        return 450.h;
      default:
        return 320.h;
    }
  }

  Widget buildVideoStream(BuildContext context) {
    // 🚀 Detect loại camera (4G hoặc WiFi) để điều chỉnh timeout
    final is4G = CameraNetworkDetector.is4GCamera(device: widget.device, wifiSignalResult: widget.wifiSignalResult);
    // Log thông tin để debug
    if (is4G != null) {
      CameraNetworkDetector.logCameraNetworkInfo(device: widget.device, wifiSignalResult: widget.wifiSignalResult);
    }
    return VideoStreamWidget(
      key: ValueKey('${widget.device.devId}_$_platformViewKey'), // Include key counter to force recreate
      deviceId: widget.device.devId,
      mode: 'live',
      channel: 0,
      height: 280.h,
      autoStart: !widget.videoControlsState.hasActiveStream, // Chỉ auto start khi không loading
      cameraName: widget.device.name,
      isOnline: true,

      showControls: false, // Ẩn loading overlay cũ vì đã có trong controls mới
      bottomLabel: 'Live',
      creationParams: {'devId': widget.device.devId, 'mode': 'live'},
      is4GCamera: is4G, // 🚀 Truyền thông tin camera 4G để điều chỉnh timeout
    );
  }

  /// Xử lý sự kiện voice button (bật/tắt loa)
  void handleVoiceAction(BuildContext context) {
    final videoControlsBloc = context.read<VideoControlsBloc>();

    if (!videoControlsBloc.isClosed) {
      videoControlsBloc.add(ToggleVoiceEvent(widget.device.devId, !widget.videoControlsState.isVoiceEnabled));
    }
  }

  void navigateToFullscreen(BuildContext context) {
    // Chỉ cho phép fullscreen khi không đang loading
    if (widget.videoControlsState.isStreamLoading) return;

    if (widget.onFullScreenPressed != null) {
      widget.onFullScreenPressed!();
    } else {
      // Default fullscreen navigation - truyền VideoControlsBloc từ context
      final videoControlsBloc = context.read<VideoControlsBloc>();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (_) => BlocProvider<VideoControlsBloc>.value(
                value: videoControlsBloc,
                child: FullScreenVideoPage(
                  deviceId: widget.device.devId,
                  channel: 0,
                  cameraName: widget.device.name,
                  creationParams: {'devId': widget.device.devId, 'mode': 'live'},
                ),
              ),
        ),
      ).then((_) {
        // When returning from fullscreen, refresh the video view
        _onReturnedFromFullscreen();
      });
    }
  }

  /// Build error widget - same as video_stream_widget.dart
  Widget _buildErrorWidget(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, color: AppTheme.getTextError(context), size: 40.sp),
            SizedBox(height: 12.h),
            Text(
              mapErrorToDisplayMessage(context, widget.videoControlsState.streamError!) ?? 'Stream error',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.labelMedium!.copyWith(fontSize: 16.sp, color: AppTheme.getTextError(context)),
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: () {
                context.read<VideoControlsBloc>().add(OpenVideoStreamEvent(widget.device.devId));
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.getPrimaryColor(context)),
              child: Text(
                widget.localizations.try_again,
                style: Theme.of(
                  context,
                ).textTheme.displayMedium!.copyWith(fontSize: 16.sp, color: AppTheme.getTextColor(context)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
