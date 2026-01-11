/// -------------------------------------------------------------------------
/// 📁 File: multi_camera_item.dart
///
/// ✅ Mục đích: Widget camera theo spec Imou Life
/// - Sub-stream (SD) cho multi-view, Main-stream (HD) cho fullscreen
/// - Loading progress với phần trăm
/// - Thumbnail layer luôn hiển thị
/// - Smooth fade transition
/// -------------------------------------------------------------------------
library;

import 'dart:async';
import 'dart:io';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/features/videos/domain/entities/camera_stream_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:visibility_detector/visibility_detector.dart';

class MultiCameraItem extends StatefulWidget {
  final TuyaCameraModel device;
  final int index;
  final bool isSelected;
  final bool isPortrait;
  final bool isFullscreen;
  final CameraStreamState streamState;
  final int? loadingProgress;
  final Uint8List? cachedSnapshot; // 🆕 Cached thumbnail snapshot
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;
  final VoidCallback? onRetry; // 🆕 Retry callback - reconnects P2P + starts preview
  final int lensIndex; // 🆕 Support multi-lens
  final int? lensType; // 🆕 Lens type from split_info (1=PTZ, 2=Bullet, etc.)
  final int totalLens; // 🆕 Total number of lenses for this camera
  final String? displayName; // 🆕 Custom display name (e.g. Camera Name (Lens 1))
  final Function(String deviceId, bool isVisible)? onVisibilityChanged;
  final Function(String deviceId, Uint8List snapshot)? onSnapshotCaptured; // 🆕 Snapshot callback

  final bool showBorder; // 🆕 Control border visibility

  const MultiCameraItem({
    super.key,
    required this.device,
    required this.index,
    this.isSelected = false,
    this.isPortrait = true,
    this.isFullscreen = false,
    this.streamState = CameraStreamState.idle,
    this.loadingProgress,
    this.cachedSnapshot,
    this.onTap,
    this.onDoubleTap,
    this.onRetry,
    this.onVisibilityChanged,
    this.onSnapshotCaptured,
    this.lensIndex = 0,
    this.lensType,
    this.totalLens = 1,
    this.displayName,
    this.showBorder = true, // 🆕 Default true
  });

  @override
  State<MultiCameraItem> createState() => _MultiCameraItemState();
}

class _MultiCameraItemState extends State<MultiCameraItem> with AutomaticKeepAliveClientMixin {
  Timer? _shimmerTimer;
  Timer? _visibilityDebounceTimer;

  // Shimmer animation
  double _shimmerPosition = -1.0;

  // Visibility tracking
  bool _isVisible = false;

  // Video view tracking
  bool _videoViewCreated = false;

  // 🆕 Keep alive khi đã streaming để tránh recreate
  @override
  bool get wantKeepAlive => widget.streamState == CameraStreamState.streaming || widget.isSelected;

  @override
  void initState() {
    super.initState();
    // Shimmer animation
    _startShimmerAnimation();

    // 🔧 FIX: Don't auto-start preview - wait for VisibilityDetector callback
  }

  @override
  void didUpdateWidget(MultiCameraItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    // No auto-start logic here - let VisibilityDetector handle it
  }

  @override
  void dispose() {
    _shimmerTimer?.cancel();
    _visibilityDebounceTimer?.cancel();
    super.dispose();
  }

  void _startShimmerAnimation() {
    _shimmerTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _shimmerPosition += 0.05;
        if (_shimmerPosition > 2.0) {
          _shimmerPosition = -1.0;
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    final streamState = widget.streamState;
    final localization = S.of(context);
    return VisibilityDetector(
      key: Key('camera_${widget.device.devId}_${widget.lensIndex}'),
      onVisibilityChanged: (info) {
        // 30% threshold: Start/stop preview based on visibility
        // Strategy: Keep P2P connection, only toggle preview
        // - > 30%: Start preview (P2P already connected)
        // - < 30%: Stop preview (keep P2P for fast resume)
        final isNowVisible = info.visibleFraction > 0.35;

        // Cancel any pending timer
        _visibilityDebounceTimer?.cancel();

        if (isNowVisible) {
          // Camera is visible: Start preview after 300ms debounce
          _visibilityDebounceTimer = Timer(const Duration(milliseconds: 300), () {
            if (!mounted) return;

            // Only call if state actually changed
            if (!_isVisible) {
              setState(() => _isVisible = true);
              // Include lensIndex in key or event if needed,
              // but current system assumes deviceId uniqueness for visibility management in native
              widget.onVisibilityChanged?.call(widget.device.devId, true);
              debugPrint('👁️ [${widget.device.name}] Lens ${widget.lensIndex} Visible → Start preview');
            }
          });
        } else {
          // Camera is invisible: Stop preview after 2s delay
          // If camera becomes visible again within 2s, timer will be cancelled
          if (streamState == CameraStreamState.streaming) {
            _loadThumbnailAfterStop();
          }

          _visibilityDebounceTimer = Timer(const Duration(seconds: 2), () {
            if (!mounted) return;

            // Only call if state actually changed
            if (_isVisible) {
              setState(() => _isVisible = false);
              widget.onVisibilityChanged?.call(widget.device.devId, false);
              debugPrint('👁️ [${widget.device.name}] Invisible for 2s → Stop preview');
            }
          });
        }
      },
      child: RepaintBoundary(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque, //Changed from translucent to opaque
          // Use onTap instead of onTapUp for better compatibility
          onTap: () {
            widget.onTap?.call();
          },
          onDoubleTap: () {
            widget.onDoubleTap?.call();
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: (widget.isSelected && widget.showBorder) ? const Color(0xFFF1874C) : Colors.transparent,
                width: 3,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5.r),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Layer 0: Black background
                  Container(color: Colors.black),

                  // Layer 1: Video stream (ALWAYS rendered để native view không bị destroy)
                  _buildVideoLayer(),

                  // Layer 2: Thumbnail/snapshot overlay (hiển thị khi KHÔNG streaming)
                  // if (streamState != CameraStreamState.streaming) _buildThumbnailLayer(),

                  // Layer 3: Loading/Connecting overlay với progress
                  if (streamState == CameraStreamState.connecting || streamState == CameraStreamState.loading)
                    _buildLoadingOverlay(),

                  // Layer 4: Offline overlay
                  if (streamState == CameraStreamState.offline) _buildOfflineOverlay(localization),

                  // Layer 5: Error overlay
                  if (streamState == CameraStreamState.error) _buildErrorOverlay(localization),

                  // Layer 6: Camera info overlays
                  _buildCameraLabel(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnailLayer() {
    final snapshot = widget.cachedSnapshot;
    if (snapshot != null && snapshot.isNotEmpty) {
      return Image.memory(snapshot, fit: BoxFit.cover, gaplessPlayback: true);
    }

    return _buildPlaceholderThumbnail();
  }

  Widget _buildPlaceholderThumbnail() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.grey.shade900, Colors.black],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(Icons.videocam_outlined, color: Colors.white24, size: widget.isPortrait ? 32.sp : 24.sp),
    );
  }

  /// Layer 2: Loading overlay với progress percentage
  Widget _buildLoadingOverlay() {
    final progress = widget.loadingProgress ?? 0;
    return Container(
      color: Colors.black.withOpacity(0.5),
      child: Stack(
        children: [
          // Shimmer effect
          Positioned.fill(
            child: ShaderMask(
              shaderCallback: (bounds) {
                return LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Colors.transparent, Colors.white.withOpacity(0.3), Colors.transparent],
                  stops: [
                    (_shimmerPosition - 0.3).clamp(0.0, 1.0),
                    _shimmerPosition.clamp(0.0, 1.0),
                    (_shimmerPosition + 0.3).clamp(0.0, 1.0),
                  ],
                ).createShader(bounds);
              },
              blendMode: BlendMode.srcATop,
              child: Container(color: Colors.grey.shade800),
            ),
          ),
          // Loading indicator với progress
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 40.w,
                  height: 40.w,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: progress > 0 ? progress / 100 : null,
                        strokeWidth: 3,
                        backgroundColor: Colors.grey.shade600,
                        valueColor: AlwaysStoppedAnimation<Color>(AppTheme.lightPrimaryColor),
                      ),
                      if (progress > 0)
                        Text(
                          '$progress%',
                          style: TextStyle(color: Colors.white, fontSize: 10.sp, fontWeight: FontWeight.bold),
                        ),
                    ],
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  widget.streamState == CameraStreamState.connecting
                      ? S.of(context)!.connecting
                      : '${S.of(context)!.loading_stream}...',
                  style: TextStyle(color: Colors.white, fontSize: widget.isPortrait ? 12.sp : 10.sp),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Layer 2: Video stream (ALWAYS created, never recreated)
  Widget _buildVideoLayer() {
    // 🔧 Cache video view để tránh rebuild
    if (!_videoViewCreated) {
      _videoViewCreated = true;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final orientation = MediaQuery.of(context).orientation;
        final isLandscape = orientation == Orientation.landscape;

        // ✅ Create params with size and orientation
        // 🔧 Android-specific: Need channel, lensType, totalLens for proper multi-lens handling
        final isMultiLens = widget.totalLens > 1 || widget.lensType != null;
        final creationParams = {
          'deviceId': widget.device.devId,
          'devId': widget.device.devId, // 🔧 Android compatibility
          'width': constraints.maxWidth.toInt(),
          'height': constraints.maxHeight.toInt(),
          'isLandscape': isLandscape,
          'orientation': orientation.toString(),
          'lensIndex': widget.lensIndex,
          'isMultiLens': isMultiLens,
          // 🔧 Android-specific params for multi-lens
          if (Platform.isAndroid) ...{
            'channel': widget.lensIndex > 0 ? widget.lensIndex : 1, // Channel starts from 1
            'lensType': widget.lensType ?? 1, // Default type 1
            'totalLens': widget.totalLens,
            'viewIndex': widget.index, // UI order index
          },
        };

        // 🔧 CRITICAL: Wrap in IgnorePointer để touch events đi qua đến GestureDetector cha
        return IgnorePointer(
          child: RepaintBoundary(
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.black,
              child:
                  Platform.isAndroid
                      ? AndroidView(
                        viewType: 'tuya_multi_camera_view',
                        creationParams: creationParams,
                        creationParamsCodec: const StandardMessageCodec(),
                        onPlatformViewCreated: (int id) {
                          debugPrint('🎥 Android Multi-Camera view created for ${widget.device.devId}');
                        },
                      )
                      : UiKitView(
                        viewType: 'tuya_multi_camera_view',
                        creationParams: creationParams,
                        creationParamsCodec: const StandardMessageCodec(),
                        onPlatformViewCreated: (int id) {
                          debugPrint('🎥 iOS Multi-Camera view created for ${widget.device.devId}');
                        },
                      ),
            ),
          ),
        );
      },
    );
  }

  /// Layer 4: Offline overlay
  Widget _buildOfflineOverlay(S? localization) {
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off, color: Colors.grey.shade400, size: widget.isPortrait ? 36.sp : 28.sp),
            SizedBox(height: 8.h),
            Text(
              localization?.offline ?? "",
              style: TextStyle(
                color: Colors.grey.shade400,
                fontSize: widget.isPortrait ? 14.sp : 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorOverlay(S? localization) {
    final title = localization?.err_connection_failed ?? "";
    final subtitle = localization?.pls_retry ?? "";
    final localizations = S.of(context);
    return Container(
      color: Colors.black.withOpacity(0.75),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: Colors.redAccent, size: widget.isPortrait ? 36.sp : 28.sp),
            SizedBox(height: 8.h),
            Text(
              title,
              style: TextStyle(
                color: Colors.white,
                fontSize: widget.isPortrait ? 14.sp : 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 4.h),
            Text(subtitle, style: TextStyle(color: Colors.white70, fontSize: widget.isPortrait ? 12.sp : 10.sp)),
            SizedBox(height: 12.h),
            ElevatedButton.icon(
              onPressed: () {
                // 🆕 Use dedicated retry callback that reconnects P2P + starts preview
                widget.onRetry?.call();
              },
              icon: Icon(Icons.refresh, size: widget.isPortrait ? 18.sp : 16.sp),
              label: Text(localizations?.retry ?? "", style: TextStyle(fontSize: widget.isPortrait ? 14.sp : 12.sp)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.lightPrimaryColor,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Camera name label
  Widget _buildCameraLabel() {
    return Positioned(
      left: 8.w,
      bottom: 8.h,
      right: 60.w,
      child: Text(
        widget.displayName ?? widget.device.name,
        style: TextStyle(
          color: Colors.white,
          fontSize: widget.isPortrait ? 14.sp : 11.sp,
          fontWeight: FontWeight.w500,
          shadows: [Shadow(offset: const Offset(1, 1), blurRadius: 3, color: Colors.black.withOpacity(0.8))],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  // ==========================================================================
  // 🆕 Thumbnail Loading Logic
  // ==========================================================================

  /// Load thumbnail từ file sau khi native capture
  Future<void> _loadThumbnailAfterStop() async {
    if (!mounted || widget.onSnapshotCaptured == null) return;

    try {
      // Gọi GetThumbnailUseCase để lấy đường dẫn thumbnail
      final thumbnailPath = await TuyaCameraDI.getThumbnailUseCase(widget.device.devId);

      if (thumbnailPath != null && thumbnailPath.isNotEmpty) {
        // Đọc file thumbnail thành Uint8List
        final file = File(thumbnailPath);
        if (await file.exists()) {
          final bytes = await file.readAsBytes();

          if (mounted) {
            widget.onSnapshotCaptured?.call(widget.device.devId, bytes);
            debugPrint('📸 [${widget.device.name}] Thumbnail loaded: ${bytes.length} bytes from $thumbnailPath');
          }
        } else {
          debugPrint('⚠️ [${widget.device.name}] Thumbnail file not found: $thumbnailPath');
        }
      } else {
        debugPrint('⚠️ [${widget.device.name}] No thumbnail path returned');
      }
    } catch (e) {
      debugPrint('⚠️ [${widget.device.name}] Load thumbnail failed: $e');
    }
  }
}
