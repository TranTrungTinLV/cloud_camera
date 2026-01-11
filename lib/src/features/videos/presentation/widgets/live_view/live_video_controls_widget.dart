/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/videos/presentation/widgets/live_view/live_video_controls_widget.dart
///
/// ✅ Mục đích:
/// Widget hiển thị controls cho live video, chỉ bao gồm loading và icon fullscreen
///
/// ✅ Chức năng chính:
/// - Hiển thị loading indicator khi đang tải video
/// - Hiển thị icon fullscreen để mở chế độ toàn màn hình (bottom-right)
/// - Hiển thị icon voice ở bottom-left
/// - Tương tự như playback view nhưng đơn giản hơn
///
/// ✅ Sử dụng:
/// LiveVideoControlsWidget(
///   isStreamLoading: state.isStreamLoading,
///   hasActiveStream: state.hasActiveStream,
///   onFullScreenPressed: () => _navigateToFullscreen(context),
///   onVoicePressed: () => _handleVoiceAction(context),
/// )
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/videos/presentation/services/live_pip_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_in_app_pip/flutter_in_app_pip.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/mdi.dart';

class LiveVideoControlsWidget extends StatefulWidget {
  /// Trạng thái đang tải stream
  final bool isStreamLoading;

  /// Có stream đang hoạt động không
  final bool hasActiveStream;

  /// Video đã render frame đầu tiên chưa
  final bool isFirstFrameRendered;

  /// Trạng thái voice (loa) đang bật hay tắt
  final bool isVoiceEnabled;

  /// Callback khi nhấn nút fullscreen
  final VoidCallback? onFullScreenPressed;

  /// Callback khi nhấn nút voice (loa)
  final VoidCallback? onVoicePressed;

  /// Có hiển thị nút fullscreen không
  final bool showFullscreenButton;

  /// Có hiển thị nút voice không
  final bool showVoiceButton;

  // streamError
  final bool streamError;
  // 🔽🔽🔽 THÊM 2 DÒNG NÀY
  /// Có hiển thị nút PiP không
  final bool showPipButton;
  final VoidCallback? onPipStarted;
  final VoidCallback? onPipClosed;
  final VoidCallback? pipFullScreen;
  final Widget? pipContent;
  final bool? isReturningFromPlayback;

  /// Callback khi nhấn nút PiP

  const LiveVideoControlsWidget({
    super.key,
    required this.isStreamLoading,
    required this.hasActiveStream,
    required this.isFirstFrameRendered,
    required this.isVoiceEnabled,
    required this.streamError,
    this.onFullScreenPressed,
    this.onVoicePressed,
    this.showFullscreenButton = true,
    this.showVoiceButton = true,
    this.showPipButton = true,
    this.onPipStarted,
    this.onPipClosed,
    this.pipContent,
    this.pipFullScreen,
    this.isReturningFromPlayback,
  });

  @override
  State<LiveVideoControlsWidget> createState() => _LiveVideoControlsWidgetState();
}

class _LiveVideoControlsWidgetState extends State<LiveVideoControlsWidget> {
  bool _pipEnabled = false;
  final PictureInPicture _pip = PictureInPicture();

  @override
  void initState() {
    super.initState();
    if (widget.hasActiveStream) {
      _initPip();
    }
  }

  @override
  void didUpdateWidget(LiveVideoControlsWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // if (!oldWidget.hasActiveStream && widget.hasActiveStream) {
    //   debugPrint('🎬 Stream active → initializing PiP');
    //   _initPip();
    // }
  }

  @override
  void dispose() {
    super.dispose();
  }

  /// 🔹 Hàm này bật PiP ngay lập tức bằng flutter_in_app_pip
  void _enterPip() async {
    try {
      await LivePipManager.instance.startPiP(
        onFullscreenTap: widget.pipFullScreen,
        widget.pipContent ??
            Container(
              color: Colors.black,
              child: const Center(child: Icon(Icons.videocam, color: Colors.white, size: 48)),
            ),
        onClosed: () {
          debugPrint('📴 PiP closed');
          setState(() => _pipEnabled = false);

          widget.onPipClosed?.call();
        },
      );

      setState(() => _pipEnabled = true);
      widget.onPipStarted?.call();
    } catch (e) {
      debugPrint('❌ Failed to start PiP: $e');
    }
  }

  void _initPip() async {
    setState(() => _pipEnabled = true);
  }

  bool _shouldShowLoading() {
    if (widget.streamError) return false;

    // Chỉ show loading khi đang loading HOẶC không có stream
    // Khi có stream rồi thì tắt loading, bất kể đang quay từ playback hay không
    return widget.isStreamLoading || !widget.hasActiveStream;
  }

  @override
  Widget build(BuildContext context) {
    // Only show loading overlay or buttons, don't block taps on empty areas
    return Stack(
      children: [
        // Loading overlay - chỉ hiển thị khi đang tải hoặc không có stream hoặc chưa có first frame
        if (_shouldShowLoading()) Positioned.fill(child: _buildLoadingOverlay()),

        // Fullscreen button - bottom-right (chỉ hiển thị khi có stream và không đang tải và có first frame)
        if (widget.showFullscreenButton &&
            widget.hasActiveStream &&
            !widget.isStreamLoading &&
            widget.isFirstFrameRendered)
          _buildFullscreenButton(),

        // Voice button - bottom-left (chỉ hiển thị khi có stream và không đang tải và có first frame)
        if (widget.showVoiceButton && widget.hasActiveStream && !widget.isStreamLoading && widget.isFirstFrameRendered)
          _buildVoiceButton(),
        // if (widget.showPipButton && widget.hasActiveStream && !widget.isStreamLoading) _buildPipButton(),
      ],
    );
  }

  Widget _buildPipButton() {
    return Positioned(
      child: GestureDetector(
        // !
        onTap: _enterPip,
        child: Container(
          padding: EdgeInsets.all(12.sp),
          child: const Icon(Icons.picture_in_picture_alt_rounded, color: Colors.white, size: 24),
        ),
      ),
    );
  }

  /// Widget hiển thị loading overlay
  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.lightSurfaceColor),
            ),
          ],
        ),
      ),
    );
  }

  /// Widget hiển thị nút fullscreen (bottom-right)
  Widget _buildFullscreenButton() {
    return Positioned(
      bottom: 4.h,
      right: 4.w,
      child: GestureDetector(
        onTap: widget.onFullScreenPressed,
        child: Container(
          padding: EdgeInsets.all(12.sp),
          child: Iconify(Mdi.phone_rotate_landscape, color: AppTheme.lightSurfaceColor, size: 24.sp),
        ),
      ),
    );
  }

  /// Widget hiển thị nút voice (bottom-left)
  Widget _buildVoiceButton() {
    return Positioned(
      bottom: 0.h,
      left: 0.w,
      child: GestureDetector(
        onTap: widget.onVoicePressed,
        child: Container(
          decoration: BoxDecoration(shape: BoxShape.circle),
          padding: EdgeInsets.all(12.sp),
          child: Icon(
            widget.isVoiceEnabled ? Icons.volume_up : Icons.volume_off,
            color: AppTheme.lightSurfaceColor,
            size: 32.sp,
          ),
        ),
      ),
    );
  }
}
