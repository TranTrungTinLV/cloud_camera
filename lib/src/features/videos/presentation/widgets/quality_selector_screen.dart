import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

/// ResolutionSelectorOverlayWidget - Overlay tương tự PTZ overlay
/// Hiển thị với background đen mờ và animation slide up
class ResolutionSelectorOverlayWidget extends StatefulWidget {
  // Animation controller for the overlay
  final Animation overlayAnimation;
  // Function to hide the resolution selector overlay
  final VoidCallback hideOverlay;
  // Initial HD state
  final bool initialIsHD;
  // Callback when resolution changed - now accepts int quality value
  final Function(int) onQualityChanged;
  final int videoQuality;
  // List of supported quality values from API (2=SD, 4=HD, 8=UHD)
  final List<int> supportedQualities;
  const ResolutionSelectorOverlayWidget({
    super.key,
    required this.overlayAnimation,
    required this.hideOverlay,
    required this.initialIsHD,
    required this.onQualityChanged,
    required this.videoQuality,
    this.supportedQualities = const [2, 4], // Default SD + HD
  });

  @override
  State<ResolutionSelectorOverlayWidget> createState() => _ResolutionSelectorOverlayWidgetState();
}

class _ResolutionSelectorOverlayWidgetState extends State<ResolutionSelectorOverlayWidget> {
  late int selectedQuality;

  @override
  void didUpdateWidget(covariant ResolutionSelectorOverlayWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoQuality != widget.videoQuality) {
      setState(() {
        selectedQuality = widget.videoQuality;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    debugPrint("Initial video quality in overlay: ${widget.videoQuality}");
    debugPrint("Supported qualities: ${widget.supportedQualities}");
    selectedQuality = widget.videoQuality;
  }

  void _handleQualityChange(int quality) {
    setState(() {
      selectedQuality = quality;
    });

    widget.onQualityChanged(quality);

    // Đợi một chút rồi đóng overlay
    Future.delayed(const Duration(milliseconds: 300), () {
      widget.hideOverlay();
    });
  }

  /// Convert quality int to display name
  String _getQualityName(int quality) {
    switch (quality) {
      case 2:
        return 'SD';
      case 4:
        return 'HD';
      case 8:
        return 'Ultra HD';
      case 0xFFFF:
        return 'Audio Only';
      default:
        return 'Unknown';
    }
  }

  /// Convert quality int to resolution description
  String _getQualityDescription(int quality) {
    switch (quality) {
      case 2:
        return '480p';
      case 4:
        return '720p';
      case 8:
        return '1080p';
      case 0xFFFF:
        return 'Audio';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final Orientation orientation = MediaQuery.of(context).orientation;
    final bool isLandscape = orientation == Orientation.landscape;
    return AnimatedBuilder(
      animation: widget.overlayAnimation,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Background overlay - toàn màn hình
            Positioned.fill(
              child: GestureDetector(
                onTap: widget.hideOverlay,
                child: Container(color: Colors.black.withOpacity(0.5 * widget.overlayAnimation.value)),
              ),
            ),

            // Resolution Selector popup - chiều ngang toàn màn hình
            Positioned(
              bottom: isLandscape ? 20.h : 120.h + (100.h * (1 - widget.overlayAnimation.value)),
              width: isLandscape ? 200.w : null,
              left: !isLandscape ? 20.w : null,
              right: !isLandscape ? 20.w : null,
              child: Opacity(
                opacity: widget.overlayAnimation.value,
                child: GestureDetector(
                  onTap: () {
                    // Prevent tap propagation to background
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    margin: EdgeInsets.only(bottom: 10.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                      // boxShadow: [
                      //   BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, -5)),
                      // ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header with close button
                        _buildHeader(),
                        // Title
                        Padding(
                          padding: EdgeInsetsGeometry.symmetric(horizontal: 20.w),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            spacing: 15.w,
                            children: [
                              Expanded(
                                flex: 2,
                                child: Text(
                                  S.of(context)!.video_resolution,
                                  style: GoogleFonts.inter(
                                    fontSize: isLandscape ? 6.sp : 14.sp,
                                    color: AppTheme.lightTextColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  _getQualityDescription(widget.videoQuality),
                                  style: GoogleFonts.inter(
                                    fontSize: isLandscape ? 6.sp : 12.sp,
                                    color: AppTheme.darkErrorColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 10.h),
                        // Resolution options - hiển thị theo chiều ngang
                        _buildResolutionOptions(isLandscape),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Handle bar
          Expanded(child: SizedBox()),
          Container(
            alignment: Alignment.center,
            width: 20.w,
            child: Divider(height: 5, thickness: 2, indent: 3, endIndent: 0, color: Colors.grey.withOpacity(0.3)),
          ),
          // Close icon
          Expanded(child: SizedBox()),
        ],
      ),
    );
  }

  Widget _buildResolutionOptions(bool isLanspace) {
    // Sort qualities: 2 (SD) -> 4 (HD) -> 8 (UHD)
    final sortedQualities = List<int>.from(widget.supportedQualities)..sort();

    return Column(
      spacing: 20.h,
      children: [
        ...sortedQualities.map((quality) => _buildQualityButton(quality, isLanspace)),
        SizedBox.shrink(),
      ],
    );
  }

  Widget _buildQualityButton(int quality, bool isLanspce) {
    final bool isSelected = selectedQuality == quality;
    final qualityName = _getQualityName(quality);
    final qualityDesc = _getQualityDescription(quality);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _handleQualityChange(quality),
        borderRadius: BorderRadius.circular(8),
        splashColor: Colors.grey.withOpacity(0.2),
        highlightColor: Colors.grey.withOpacity(0.1),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 8.h),
          child: Row(
            children: [
              Expanded(
                flex: 1,
                child: isSelected ? Icon(Icons.check, color: AppTheme.getPrimaryColor(context)) : SizedBox.shrink(),
              ),
              Expanded(
                flex: 6,
                child: Text(
                  '$qualityName ($qualityDesc)',
                  style: TextStyle(fontSize: isLanspce ? 6.sp : 14.sp, color: AppTheme.lightTextColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
