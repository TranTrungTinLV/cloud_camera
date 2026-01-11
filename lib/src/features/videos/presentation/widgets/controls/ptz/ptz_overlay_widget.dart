import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/ptz_preset/ptz_preset_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/controls/favorite_site/collection_point_manager_widget.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/controls/ptz/ptz_joystick_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PTZOverlay extends StatefulWidget {
  // Animation controller for the overlay
  final Animation _overlayAnimation;
  // Function to hide the PTZ overlay
  final VoidCallback _hidePTZOverlay;
  final VoidCallback showdialog;
  final String devId;
  final double topHeight;
  final bool isSplit;
  final PTZPresetBloc? ptzPresetBloc;
  // Constructor to initialize the overlay with animation controller and hide function
  const PTZOverlay(
    this._overlayAnimation, {
    super.key,
    required VoidCallback hidePTZOverlay,
    required this.showdialog,
    required this.isSplit,
    required this.devId,
    required this.topHeight,
    this.ptzPresetBloc,
  }) : _hidePTZOverlay = hidePTZOverlay;

  @override
  State<PTZOverlay> createState() => _PTZOverlayState();
}

class _PTZOverlayState extends State<PTZOverlay> {
  bool _showRememberLocation = false;
  bool _showCollectionManager = false;
  bool _isSupported = false;

  @override
  void initState() {
    super.initState();
    // Check support on init
    if (widget.ptzPresetBloc != null) {
      widget.ptzPresetBloc!.add(CheckSupportEvent());
    }
  }

  void _toggleCollectionManager() {
    setState(() {
      _showCollectionManager = !_showCollectionManager;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        fit: StackFit.expand,
        alignment: Alignment.center,
        children: [
          // PTZ Controls (ẩn khi đang show collection manager)
          if (!_showCollectionManager) ...[
            Positioned(
              top: 10.h,
              right: 20.w,
              child: GestureDetector(
                child: Container(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Close icon
                      GestureDetector(
                        onTap: widget._hidePTZOverlay,
                        child: Container(
                          width: 32.w,
                          height: 32.h,
                          decoration: BoxDecoration(color: Colors.grey[100], shape: BoxShape.circle),
                          child: Icon(Icons.close, size: 30.sp, color: Colors.grey[600]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Align(
              child:
                  !widget.isSplit
                      ? _buildPTZControlCircle()
                      : Container(
                        alignment: Alignment.center,
                        width: double.infinity,
                        height: double.infinity,
                        child: _buildPTZControlCircle(),
                      ),
            ),
            // Bottom-right Favorite button (only if supported)
            if (widget.ptzPresetBloc != null)
              BlocBuilder<PTZPresetBloc, PTZPresetState>(
                bloc: widget.ptzPresetBloc,
                buildWhen: (previous, current) => current is PTZSupportLoaded,
                builder: (context, state  ) {
                  debugPrint('🔍 [PTZOverlay] BlocBuilder rebuild - state: ${state.runtimeType}');
      
                  // Default to showing button, hide only if explicitly not supported
                  bool shouldShow = true;
      
                  if (state is PTZSupportLoaded) {
                    debugPrint('✅ [PTZOverlay] PTZSupportLoaded - isSupported: ${state.isSupported}');
                    shouldShow = state.isSupported;
                  }
      
                  if (!shouldShow) {
                    debugPrint('❌ [PTZOverlay] Button hidden - not supported');
                    return SizedBox.shrink();
                  }
      
                  debugPrint('✅ [PTZOverlay] Showing Favorite button');
                  return Positioned(
                    bottom: 20.h,
                    right: 20.w,
                    child: GestureDetector(
                      onTap: _toggleCollectionManager,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 50.w,
                            height: 50.h,
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              border: Border.all(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(15.r),
                            ),
                            child: Icon(Icons.star, color: AppTheme.getPrimaryColor(context), size: 24.sp),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            S.of(context)!.favorite,
                            style: TextStyle(
                              color: AppTheme.getTextColor(context),
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
      
          // Collection Point Manager Overlay
          if (_showCollectionManager && widget.ptzPresetBloc != null)
            CollectionPointManagerWidget(
              ptzPresetBloc: widget.ptzPresetBloc!,
              onClose: () {
                setState(() {
                  _showCollectionManager = false;
                });
              },
            ),
        ],
      ),
    );
  }

  Widget _buildPTZControlCircle() {
    return PtzJoystickWidget(
      size: 200.w,
      knobRadius: 25.r,
      showZoomControls: false,
      backgroundColor: Colors.grey[100],
      backgroundOpacity: 1.0,
      borderRadius: 100.r,
      isFullScreen: false,
      onUserInteraction: () {
        // Handle user interaction if needed
      },
    );
  }

  Widget _buildBottomControlButtons(BuildContext context) {
    return Row(
      spacing: 50.w,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildControlCircleButton(Icons.star_border, S.of(context)!.collect, onTap: widget.showdialog),
        _buildControlCircleButton(
          Icons.favorite_border,
          S.of(context)!.favorite,
          onTap: () {
            setState(() {
              _showRememberLocation = true;
            });
          },
        ),
      ],
    );
  }

  Widget _buildControlCircleButton(IconData icon, String titleIcon, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        spacing: 11.h,
        children: [
          Container(
            width: 50.w,
            height: 50.h,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(15.r),
            ),
            child: Icon(icon, color: AppTheme.lightTextColor, size: 24.sp, fontWeight: FontWeight.w500),
          ),
          Text(titleIcon, style: Theme.of(context).textTheme.labelSmall!.copyWith()),
        ],
      ),
    );
  }
}
