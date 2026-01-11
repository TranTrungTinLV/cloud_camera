/// -------------------------------------------------------------------------
/// Widget hiển thị nhiều luồng video từ camera multi-lens
/// Hỗ trợ dual-lens (2 camera) và triple-lens (3 camera)
/// Hỗ trợ chế độ PiP (Picture-in-Picture) với sub-view có thể tùy chỉnh vị trí
/// -------------------------------------------------------------------------
library;

import 'dart:io';

import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/multi_tracking/domain/entities/video_split_info.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_state.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/live_view/reconnecting_overlay_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Vị trí của sub-view trong chế độ PiP (4 góc)
enum SubViewPosition { topLeft, topRight, bottomLeft, bottomRight }

/// Chế độ hiển thị multi-lens
enum MultiLensLayoutMode {
  split, // Chia đôi màn hình (mặc định theo alignType)
  pip, // Picture-in-Picture (1 full + 1 sub-view nhỏ, kéo thả tự do)
}

/// Widget điều khiển layout cho multi-lens camera
/// Chỉ còn button toggle giữa Split/PiP mode
/// Sub-view trong PiP mode snap vào 4 góc khi kéo thả
class MultiLensLayoutControls extends StatelessWidget {
  const MultiLensLayoutControls({super.key, required this.layoutMode, required this.onToggleLayoutMode});

  final MultiLensLayoutMode layoutMode;
  final VoidCallback onToggleLayoutMode;

  @override
  Widget build(BuildContext context) {
    return _buildControlButton(
      icon: layoutMode == MultiLensLayoutMode.pip ? Icons.view_agenda : Icons.picture_in_picture,
      tooltip: layoutMode == MultiLensLayoutMode.pip ? 'Split View' : 'PiP Mode',
      onTap: onToggleLayoutMode,
    );
  }

  Widget _buildControlButton({required IconData icon, required String tooltip, required VoidCallback onTap}) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(8.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8.r),
          child: Padding(padding: EdgeInsets.all(8.w), child: Icon(icon, color: Colors.white, size: 20.sp)),
        ),
      ),
    );
  }
}

class MultiLensVideoWidget extends StatefulWidget {
  const MultiLensVideoWidget({
    super.key,
    required this.deviceId,
    required this.segmentationModel,
    this.height,
    this.onLensSelected,
    required this.isFullScreen,
    this.selectedLensIndex,
    this.initialLayoutMode = MultiLensLayoutMode.split,
    this.initialSubViewPosition = SubViewPosition.bottomRight,
    this.onLayoutModeChanged,
    this.onSubViewPositionChanged,
    this.showInternalControls = false, // Mặc định ẩn controls nội bộ
    this.layoutMode,
    this.subViewPosition,
    this.subViewWidth,
    this.subViewHeight,
    this.onVideoTap,
  });

  final String deviceId;
  final VideoSegmentationModel segmentationModel;
  final double? height;
  final ValueChanged<int>? onLensSelected;
  final int? selectedLensIndex;

  /// Chế độ layout ban đầu
  final MultiLensLayoutMode initialLayoutMode;

  final bool isFullScreen;

  /// Vị trí sub-view ban đầu (cho chế độ PiP)
  final SubViewPosition initialSubViewPosition;

  /// Callback khi thay đổi layout mode
  final ValueChanged<MultiLensLayoutMode>? onLayoutModeChanged;

  /// Callback khi thay đổi vị trí sub-view
  final ValueChanged<SubViewPosition>? onSubViewPositionChanged;

  /// Hiển thị controls nội bộ (mặc định false - sử dụng external controls)
  final bool showInternalControls;

  /// Layout mode được điều khiển từ bên ngoài (nếu null sẽ dùng internal state)
  final MultiLensLayoutMode? layoutMode;

  /// Sub-view position được điều khiển từ bên ngoài (nếu null sẽ dùng internal state)
  final SubViewPosition? subViewPosition;

  /// Kích thước sub-view (PiP mode) - mặc định 140x90
  final double? subViewWidth;
  final double? subViewHeight;

  /// Callback khi tap vào vùng video (để toggle controls)
  final VoidCallback? onVideoTap;

  @override
  State<MultiLensVideoWidget> createState() => _MultiLensVideoWidgetState();
}

class _MultiLensVideoWidgetState extends State<MultiLensVideoWidget> {
  late int _selectedIndex;
  late int _primaryLensIndex; // Lens hiển thị full screen trong PiP mode
  // ✅ FIX: Removed _viewKeys - using _viewKeysByLensIndex instead
  late MultiLensLayoutMode _internalLayoutMode;
  late SubViewPosition _internalSubViewPosition;
  bool _isSecondaryOnTop = true;
  bool _splitSwapped = false; // ✅ NEW: Track swap state for Split mode
  // Draggable sub-view
  Offset? _subViewOffset;
  Offset? _dragOffset; // Track position during drag for smooth movement
  bool _isDragging = false;

  // Sub-view ratio relative to container (percentage)
  static const double _subViewWidthRatio = 0.3; // 25% of container width
  static const double _subViewAspectRatio = 16 / 9; // 16:9 aspect ratio
  static const double _marginRatio = 0.02; // 2% margin

  /// Get sub-view size based on container (scales with fullscreen)
  double _getSubViewWidth(double containerWidth) => widget.subViewWidth ?? (containerWidth * _subViewWidthRatio);
  double _getSubViewHeight(double containerWidth) =>
      widget.subViewHeight ?? (_getSubViewWidth(containerWidth) / _subViewAspectRatio);
  double _getMargin(double containerWidth) => containerWidth * _marginRatio;

  /// Lấy layout mode hiện tại (từ external hoặc internal)
  MultiLensLayoutMode get _layoutMode => widget.layoutMode ?? _internalLayoutMode;

  /// Lấy sub-view position hiện tại (từ external hoặc internal)
  SubViewPosition get _subViewPosition => widget.subViewPosition ?? _internalSubViewPosition;

  // ✅ FIX: Cache views by lensIndex (splitInfo.index) instead of viewIndex
  // This prevents view recreation when swapping primary/secondary
  final Map<int, GlobalKey> _viewKeysByLensIndex = {};

  /// Get or create a GlobalKey for a specific lens index
  GlobalKey _getKeyForLens(int lensIndex) {
    return _viewKeysByLensIndex.putIfAbsent(lensIndex, () => GlobalKey(debugLabel: 'lens_$lensIndex'));
  }

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.selectedLensIndex ?? 0;
    _primaryLensIndex = 0; // Mặc định lens 0 là primary
    _internalLayoutMode = widget.initialLayoutMode;
    _internalSubViewPosition = widget.initialSubViewPosition;
    // ✅ FIX: Removed _viewKeys - now using _viewKeysByLensIndex map
    // _subViewOffset will be initialized in build when we know the container size
  }

  @override
  void didUpdateWidget(covariant MultiLensVideoWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedLensIndex != null && widget.selectedLensIndex != _selectedIndex) {
      setState(() {
        _selectedIndex = widget.selectedLensIndex!;
      });
    }
    // Update internal state if external props changed
    if (widget.layoutMode != oldWidget.layoutMode && widget.layoutMode != null) {
      _internalLayoutMode = widget.layoutMode!;
    }
    if (widget.subViewPosition != oldWidget.subViewPosition && widget.subViewPosition != null) {
      _internalSubViewPosition = widget.subViewPosition!;
    }
  }

  /// Chuyển đổi giữa split và PiP mode
  void _toggleLayoutMode() {
    final newMode = _layoutMode == MultiLensLayoutMode.split ? MultiLensLayoutMode.pip : MultiLensLayoutMode.split;
    setState(() {
      _internalLayoutMode = newMode;
    });
    widget.onLayoutModeChanged?.call(newMode);
  }

  /// Đổi lens primary/secondary trong PiP mode
  void _swapLenses() {
    if (widget.segmentationModel.totalSplitNum < 2) return;
    setState(() {
      _isSecondaryOnTop = !_isSecondaryOnTop;
    });
  }

  /// ✅ NEW: Đổi vị trí trên/dưới của 2 lens trong Split mode
  void _swapSplitLenses() {
    if (widget.segmentationModel.totalSplitNum < 2) return;
    setState(() {
      _splitSwapped = !_splitSwapped;
    });
    debugPrint('🔄 [MultiLens] Split swap: $_splitSwapped');
  }

  @override
  Widget build(BuildContext context) {
    final model = widget.segmentationModel;

    if (!model.supported || model.splitInfo.isEmpty) {
      return _buildSingleCameraFallback();
    }

    final alignInfo = model.alignInfo;
    final alignType = alignInfo?.alignType ?? 20; // Default: vertical stack

    return BlocBuilder<VideoControlsBloc, VideoControlsState>(
      builder: (context, state) {
        return Container(
          height: widget.height ?? _calculateHeight(alignType),
          color: Colors.black,
          child: Stack(
            children: [
              // Main content based on layout mode
              if (_layoutMode == MultiLensLayoutMode.pip)
                _buildPipLayout(state)
              else
                _buildSplitLayout(alignType, state),
              // Layout controls overlay (only for dual-lens, and only if showInternalControls is true)
              if (widget.showInternalControls && model.totalSplitNum == 2 && state.hasActiveStream)
                _buildLayoutControls(),

              // 🔥 AUTO-RECONNECT: Reconnecting Overlay
              Positioned.fill(
                child: ReconnectingOverlayWidget(
                  isVisible: state.isReconnecting,
                  message: state.reconnectMessage,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  double _calculateHeight(int alignType) {
    // PiP mode uses less height since it's a single full view
    if (_layoutMode == MultiLensLayoutMode.pip) {
      return 280.h;
    }
    switch (alignType) {
      case 20: // Vertical stack (dual-lens)
        return 800.h;
      case 21: // Horizontal (dual-lens)
        return 200.h;
      case 31: // 1 top, 2 bottom (triple-lens)
      case 32: // 2 top, 1 bottom (triple-lens)
        return 450.h;
      default:
        return 320.h;
    }
  }

  /// Build PiP layout với 1 full + 1 sub-view
  Widget _buildPipLayout(VideoControlsState state) {
    final splitInfo = widget.segmentationModel.splitInfo;
    if (splitInfo.length < 2) {
      return _buildCameraView(0, splitInfo[0], state);
    }

    final primaryIndex = _isSecondaryOnTop ? 1 : 0;
    final secondaryIndex = _isSecondaryOnTop ? 0 : 1;

    final primaryInfo = splitInfo[primaryIndex];
    final secondaryInfo = splitInfo[secondaryIndex];

    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            // Primary (full screen) view at bottom
            Positioned.fill(
              child: AnimatedOpacity(
                opacity: 1.0,
                duration: const Duration(milliseconds: 60),
                curve: Curves.easeOut,
                child: _buildNativeCameraView(primaryIndex, primaryInfo),
              ),
            ),

            // Tap layer ON TOP of native view - for toggle controls
            Positioned.fill(
              child: Listener(
                behavior: HitTestBehavior.translucent,
                onPointerDown: (_) {
                  widget.onVideoTap?.call();
                },
                child: const SizedBox.expand(),
              ),
            ),

            // Secondary (sub-view) - draggable, ON TOP so it receives gestures
            _buildDraggableSubView(secondaryIndex, secondaryInfo, state, constraints.maxWidth, constraints.maxHeight),

            // Primary lens indicator
            if (state.hasActiveStream && state.isFirstFrameRendered)
              Positioned(top: 45.h, left: 20.w, child: _buildLensIndicator(primaryInfo, isPrimary: true)),
          ],
        );
      },
    );
  }

  /// Calculate position offset for a corner
  Offset _getCornerOffset(SubViewPosition position, double containerWidth, double containerHeight) {
    final w = _getSubViewWidth(containerWidth);
    final h = _getSubViewHeight(containerWidth);
    final margin = _getMargin(containerWidth);

    switch (position) {
      case SubViewPosition.topLeft:
        return Offset(margin, margin);
      case SubViewPosition.topRight:
        return Offset(containerWidth - w - margin, margin);
      case SubViewPosition.bottomLeft:
        return Offset(margin, containerHeight - h - margin);
      case SubViewPosition.bottomRight:
        return Offset(containerWidth - w - margin, containerHeight - h - margin);
    }
  }

  /// Determine nearest corner from current drag position
  SubViewPosition _getNearestCorner(Offset currentOffset, double containerWidth, double containerHeight) {
    final centerX = containerWidth / 2;
    final centerY = containerHeight / 2;

    final isLeft = currentOffset.dx < centerX;
    final isTop = currentOffset.dy < centerY;

    if (isTop && isLeft) return SubViewPosition.topLeft;
    if (isTop && !isLeft) return SubViewPosition.topRight;
    if (!isTop && isLeft) return SubViewPosition.bottomLeft;
    return SubViewPosition.bottomRight;
  }

  /// Build draggable sub-view - tap to swap, drag to move
  Widget _buildDraggableSubView(
    int viewIndex,
    CameraSplitInfo splitInfo,
    VideoControlsState state,
    double containerWidth,
    double containerHeight,
  ) {
    final w = _getSubViewWidth(containerWidth);
    final h = _getSubViewHeight(containerWidth);

    // Get target corner position
    final targetOffset = _getCornerOffset(_subViewPosition, containerWidth, containerHeight);

    // Initialize drag offset if needed
    _subViewOffset ??= targetOffset;
    _dragOffset ??= targetOffset;

    // Use dragOffset during drag, targetOffset when not dragging
    final currentOffset = _isDragging ? _dragOffset! : targetOffset;

    return Positioned(
      left: currentOffset.dx,
      top: currentOffset.dy,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _swapLenses,
        onPanStart: (details) {
          setState(() {
            _isDragging = true;
            _dragOffset = currentOffset;
          });
        },
        onPanUpdate: (details) {
          if (!_isDragging) return;
          setState(() {
            _dragOffset = Offset(
              (_dragOffset!.dx + details.delta.dx).clamp(0, containerWidth - w),
              (_dragOffset!.dy + details.delta.dy).clamp(0, containerHeight - h),
            );
          });
        },
        onPanEnd: (details) {
          if (!_isDragging) return;
          final nearestCorner = _getNearestCorner(_dragOffset!, containerWidth, containerHeight);
          setState(() {
            _isDragging = false;
            _internalSubViewPosition = nearestCorner;
            _subViewOffset = _getCornerOffset(nearestCorner, containerWidth, containerHeight);
            _dragOffset = _subViewOffset;
          });
          widget.onSubViewPositionChanged?.call(nearestCorner);
        },
        child: Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white, width: 2),
            borderRadius: BorderRadius.circular(8.r),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 10, spreadRadius: 2)],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6.r),
            child: Stack(
              children: [
                // Native camera view - IgnorePointer to allow gestures on parent
                Positioned.fill(child: IgnorePointer(child: _buildNativeCameraView(viewIndex, splitInfo))),
                // Lens badge (top left)
                Positioned(
                  top: 4,
                  left: 4,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(4.r)),
                    child: Text(
                      splitInfo.isPTZ ? 'PTZ' : 'Lens ${splitInfo.index}',
                      style: TextStyle(color: Colors.white, fontSize: 9.sp, fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Build layout controls (toggle PiP, position selector)
  Widget _buildLayoutControls() {
    return Positioned(
      top: 8,
      right: 8,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Toggle layout mode button
          _buildControlButton(
            icon: _layoutMode == MultiLensLayoutMode.pip ? Icons.view_agenda : Icons.picture_in_picture,
            tooltip: _layoutMode == MultiLensLayoutMode.pip ? 'Split View' : 'PiP Mode',
            onTap: _toggleLayoutMode,
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({required IconData icon, required String tooltip, required VoidCallback onTap}) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(8.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8.r),
          child: Padding(padding: EdgeInsets.all(8.w), child: Icon(icon, color: Colors.white, size: 20.sp)),
        ),
      ),
    );
  }

  Widget _buildLensIndicator(CameraSplitInfo splitInfo, {bool isPrimary = false}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: isPrimary ? AppTheme.getPrimaryColor(context).withOpacity(0.8) : Colors.black54,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(splitInfo.isPTZ ? Icons.videocam : Icons.camera_alt, color: Colors.white, size: 14.sp),
          SizedBox(width: 4.w),
          Text(
            splitInfo.isPTZ ? 'PTZ' : 'Lens ${splitInfo.index}',
            style: TextStyle(color: Colors.white, fontSize: 12.sp, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildSplitLayout(int alignType, VideoControlsState state) {
    final splitInfo = widget.segmentationModel.splitInfo;
    Widget buildLayout() {
      debugPrint("alignType:::$alignType");
      switch (alignType) {
        case 20: // Vertical stack (dual-lens)
          // ✅ Get lens order based on swap state
          final firstInfo = _splitSwapped ? splitInfo[1] : splitInfo[0];
          final secondInfo = _splitSwapped ? splitInfo[0] : (splitInfo.length > 1 ? splitInfo[1] : splitInfo[0]);

          return widget.isFullScreen
              ? Row(
                children: [
                  Expanded(child: _buildCameraView(0, firstInfo, state)),
                  Container(height: 2, color: Colors.grey[800]),
                  Expanded(child: _buildCameraView(1, secondInfo, state)),
                ],
              )
              : Stack(
            fit: StackFit.expand,
                children: [
                  Column(
                    children: [
                      Expanded(child: _buildCameraView(0, firstInfo, state)),
                      Container(height: 2, color: Colors.grey[800]),
                      Expanded(child: _buildCameraView(1, secondInfo, state)),
                    ],
                  ),
                  Positioned(
                      right: 5.w,
                      bottom: 0,
                      top: 0,
                      child: Align(
                          child: GestureDetector(
                            onTap: _swapSplitLenses, // ✅ FIX: Call swap method
                            child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.45),
                                  shape: BoxShape.circle
                                ),
                                padding: EdgeInsetsDirectional.all(5.sp),
                                child: Icon(Icons.swap_vert, color: Colors.white, size: 20.sp)), // ✅ Changed to swap_vert
                          ))),
                ],
              );

        case 21: // Horizontal (dual-lens)
          return Row(
            children: [
              Expanded(child: _buildCameraView(0, splitInfo[0], state)),
              Container(width: 2, color: Colors.grey[800]),
              Expanded(child: _buildCameraView(1, splitInfo.length > 1 ? splitInfo[1] : splitInfo[0], state)),
            ],
          );

        case 31: // 1 top, 2 bottom (triple-lens)
          return Column(
            children: [
              Expanded(flex: 2, child: _buildCameraView(0, splitInfo[0], state)),
              Container(height: 2, color: Colors.grey[800]),
              Expanded(
                flex: 1,
                child: Row(
                  children: [
                    Expanded(child: _buildCameraView(1, splitInfo.length > 1 ? splitInfo[1] : splitInfo[0], state)),
                    Container(width: 2, color: Colors.grey[800]),
                    Expanded(child: _buildCameraView(2, splitInfo.length > 2 ? splitInfo[2] : splitInfo[0], state)),
                  ],
                ),
              ),
            ],
          );

        case 32: // 2 top, 1 bottom (triple-lens)
          return Column(
            children: [
              Expanded(
                flex: 1,
                child: Row(
                  children: [
                    Expanded(child: _buildCameraView(0, splitInfo[0], state)),
                    Container(width: 2, color: Colors.grey[800]),
                    Expanded(child: _buildCameraView(1, splitInfo.length > 1 ? splitInfo[1] : splitInfo[0], state)),
                  ],
                ),
              ),
              Container(height: 2, color: Colors.grey[800]),
              Expanded(flex: 2, child: _buildCameraView(2, splitInfo.length > 2 ? splitInfo[2] : splitInfo[0], state)),
            ],
          );

        default:
          // Default: vertical stack
          return Column(
            children:
                splitInfo.asMap().entries.map((entry) {
                  return Expanded(
                    child: Column(
                      children: [
                        if (entry.key > 0) Container(height: 2, color: Colors.grey[800]),
                        Expanded(child: _buildCameraView(entry.key, entry.value, state)),
                      ],
                    ),
                  );
                }).toList(),
          );
      }
    }

    // Wrap layout with tap layer
    return GestureDetector(
      onTap: () {
        debugPrint('🎬 [MultiLens] Split tap - toggle controls');
        widget.onVideoTap?.call();
      },
      behavior: HitTestBehavior.opaque,
      child: buildLayout(),
    );
  }

  Widget _buildCameraView(
    int viewIndex,
    CameraSplitInfo splitInfo,
    VideoControlsState state, {
    bool showIndicator = true,
  }) {
    final isSelected = viewIndex == _selectedIndex;

    return Stack(
      children: [
        // Native camera view - IgnorePointer to let taps pass through
        IgnorePointer(child: _buildNativeCameraView(viewIndex, splitInfo)),

        // Selection border (only in split mode)
        if (isSelected && _layoutMode == MultiLensLayoutMode.split)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(border: Border.all(color: AppTheme.getPrimaryColor(context), width: 2)),
            ),
          ),

        // Lens type indicator (only show when stream is active and showIndicator is true)
        if (showIndicator && state.hasActiveStream && state.isFirstFrameRendered)
          Positioned(
            top: 30,
            left: 8,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(4.r)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    splitInfo.isPTZ ? Icons.videocam : Icons.camera_alt,
                    color: Colors.white,
                    size: MediaQuery.of(context).orientation == Orientation.landscape ? 8.sp : 12.sp,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    splitInfo.isPTZ ? 'PTZ' : 'Lens ${splitInfo.index}',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: MediaQuery.of(context).orientation == Orientation.landscape ? 5.sp : 12.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        // Note: Loading overlay is handled by parent VideoSectionWidget/LiveVideoControlsWidget
      ],
    );
  }

  Widget _buildNativeCameraView(int viewIndex, CameraSplitInfo splitInfo) {
    // Use same viewType as single-lens (tuya_camera_view -> LiveCameraPlatformView)
    // with additional multi-lens params for shared P2P handling
    final creationParams = {
      'devId': widget.deviceId,
      'mode': 'live',
      'channel': splitInfo.index,
      'showLogo': "true",
      'lensIndex': splitInfo.index,
      'lensType': splitInfo.type,
      'isMultiLens': true,
      'totalLens': widget.segmentationModel.totalSplitNum,
    };

    debugPrint(
      '🎥 [MULTI-LENS] Building Native View: index=$viewIndex, lens=${splitInfo.index}, params=$creationParams, ',
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          key: _getKeyForLens(splitInfo.index), // ✅ FIX: Use lens-based key instead of viewIndex
          color: Colors.black,
          child:
              Platform.isAndroid
                  // ✅ FIX: Wrap in RepaintBoundary + clipBehavior for smoother layout transitions
                  ? RepaintBoundary(
                    child: AndroidView(
                      viewType: 'tuya_camera_view',
                      creationParams: creationParams,
                      creationParamsCodec: const StandardMessageCodec(),
                      clipBehavior: Clip.hardEdge,
                      onPlatformViewCreated: (int id) {
                        debugPrint(
                          '🎥 [MULTI-LENS] View $viewIndex created for ${widget.deviceId} (lens=${splitInfo.index}, type=${splitInfo.type})',
                        );
                      },
                    ),
                  )
                  : UiKitView(
                    // 🔥 KEY FIX: Use multi-camera viewType for multi-lens cameras
                    viewType: 'tuya_multi_camera_view',
                    creationParams: creationParams,
                    creationParamsCodec: const StandardMessageCodec(),
                    onPlatformViewCreated: (int id) {
                      debugPrint(
                        '🎥 [MULTI-LENS] View $viewIndex created for ${widget.deviceId} (lens=${splitInfo.index}, type=${splitInfo.type})',
                      );
                    },
                  ),
        );
      },
    );
  }

  Widget _buildSingleCameraFallback() {
    return Container(
      height: widget.height ?? 320.h,
      color: Colors.black,
      child: Center(child: Text('Single camera mode', style: TextStyle(color: Colors.white54, fontSize: 14.sp))),
    );
  }
}
