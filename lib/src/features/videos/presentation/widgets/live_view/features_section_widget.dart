/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/videos/presentation/widgets/live_view/features_section_widget.dart
///
/// ✅ Mục đích:
/// Widget hiển thị section tính năng trong Live View với layout grid liền mạch
///
/// ✅ Chức năng chính:
/// - Hiển thị header với nút "Thu gọn/Thêm"
/// - Hiển thị 3 tính năng chính: Báo động, Riêng tư, Độ phân giải
/// - Mở rộng hiển thị thêm tính năng khi nhấn "Thêm" trong layout grid
/// - Xử lý sự kiện tap cho từng tính năng
/// - Tích hợp với bloc để cập nhật trạng thái
/// - Loading overlay ở giữa widget khi xử lý
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/app_localization_ext.dart';
import 'package:camera_app/src/features/tuya_camera/domain/entities/tuya_camera_entity.dart';
import 'package:camera_app/src/features/videos/domain/entities/video_entities.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/video_controls/video_controls_state.dart';
import 'package:camera_app/src/features/videos/presentation/control_videos_routers/control_widget_routes.dart';
import 'package:camera_app/src/widgets/loaddings/loading_overlay_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:iconify_flutter/iconify_flutter.dart';

class FeaturesSectionWidget extends StatefulWidget {
  final S? localization;
  final VoidCallback? onAddTap;
  final void Function(String dpCode, FeatureType type)? onFeatureTap;
  final TuyaCameraEntity? device;
  final VideoControlsState? videoControlsState;
  final TuyaCameraEntity? tuyaDeviceDetail;
  final bool? isHumanTrackingLoading;
  final bool isActiveColor;
  final bool? isAlarmActive;
  final bool? isAlarmLoading;
  final bool? isHeadLightLoading;
  final bool? isHumanoidFilterLoading;

  final VoidCallback? onPrivacyTap;
  final VoidCallback? onAlarmTap;
  final VoidCallback? onResolutionTap;
  final VoidCallback? onHumanTrackingTap;
  final VoidCallback? onLightTap;
  final VoidCallback? onCustomizeTap;
  final Map<String, dynamic> dps;
  final List<VideoEntity> features;

  const FeaturesSectionWidget({
    super.key,

    this.localization,
    this.onAddTap,
    this.onFeatureTap,
    this.device,
    this.videoControlsState,
    this.tuyaDeviceDetail,
    this.isHumanTrackingLoading,

    this.isHeadLightLoading,
    this.isAlarmActive,
    this.isAlarmLoading,
    this.isHumanoidFilterLoading,
    this.onPrivacyTap,
    this.onAlarmTap,
    this.onResolutionTap,
    this.onHumanTrackingTap,
    this.onLightTap,
    this.onCustomizeTap,
    required this.dps,
    required this.isActiveColor,
    required this.features,
  });

  @override
  State<FeaturesSectionWidget> createState() => _FeaturesSectionWidgetState();
}

class _FeaturesSectionWidgetState extends State<FeaturesSectionWidget> with TickerProviderStateMixin {
  bool _isExpanded = false;
  bool _isProcessing = false;

  // Animation controllers cho smooth transitions
  late AnimationController _expandController;

  @override
  void initState() {
    super.initState();
    _expandController = AnimationController(duration: const Duration(milliseconds: 300), vsync: this);
  }

  @override
  void dispose() {
    _expandController.dispose();
    super.dispose();
  }

  /// Method để xử lý tap feature với loading state
  Future<void> _handleFeatureTap(String dpCode, FeatureType featureType) async {
    // ❌ Nếu global disabled (do Private ON) thì thôi, không xử lý
    final feature = widget.features.firstWhere((f) => f.dpCode == dpCode, orElse: () => VideoEntity(dpCode: dpCode));
    if (!_isGloballyEnabledFor(feature)) {
      // Optional: show nhẹ toaster nếu muốn
      // ToastMessage.showDevToast(message: "Tính năng bị khóa khi đang ở chế độ riêng tư", context: context);
      return;
    }

    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      // Delay nhỏ để animation loading hiển thị
      await Future.delayed(const Duration(milliseconds: 100));

      // Gọi callback chính
      widget.onFeatureTap?.call(dpCode, featureType);

      // Simulate processing time (có thể remove khi tích hợp thực tế)
      await Future.delayed(const Duration(milliseconds: 1500));
    } catch (e) {
      debugPrint("❌ Error in feature tap: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  bool _isGloballyEnabledFor(VideoEntity feature) {
    final privateOn = widget.tuyaDeviceDetail?.isPrivateModeEnabled ?? false;
    if (!privateOn) return true;

    // Khi private ON: chỉ cho phép chạm vào chính nút Private
    return feature.dpCode == DpCodes.basicPrivate;
  }

  /// Method để toggle expand/collapse
  void _toggleExpanded() {
    if (_isProcessing) return;

    setState(() {
      _isExpanded = !_isExpanded;
    });

    if (_isExpanded) {
      _expandController.forward();
    } else {
      _expandController.reverse();
    }

    widget.onAddTap?.call();
  }

  /// Lấy trạng thái active của feature
  bool _getFeatureActiveState(VideoEntity feature) {
    final dpCode = feature.dpCode;
    final type = feature.toFeatureType();
    // debugPrint("🎯 isActive check: dpCode=$dpCode | type=$type");

    switch (dpCode) {
      case DpCodes.motionTracking:
        return widget.tuyaDeviceDetail?.isMotionTrackingEnabled ?? false;
      case DpCodes.basicPrivate:
        return widget.tuyaDeviceDetail?.isPrivateModeEnabled ?? false;
      case DpCodes.alarm:
        return widget.tuyaDeviceDetail?.isAlarmEnabled ?? false;
      case DpCodes.turnOnOffLight:
        return widget.tuyaDeviceDetail?.isFloodlightEnabled ?? false;
      case DpCodes.humanoidFilter:
        return widget.tuyaDeviceDetail?.isHumanoidFilterEnabled ?? false;

      case DpCodes.cruiseSwitch:
        return widget.tuyaDeviceDetail?.isCruiseSwitchEnabled ?? false;
      case DpCodes.basicWdr:
        return widget.tuyaDeviceDetail?.isWdrEnabled ?? false;
      case DpCodes.wirelessAwake:
        return widget.tuyaDeviceDetail?.isAwakeWireless ?? false;
      case DpCodes.basicFlip:
        return widget.tuyaDeviceDetail?.isFlipBasic ?? false;
    }

    // Fallback theo FeatureType
    if (type == FeatureType.HD) {
      final quality = widget.videoControlsState?.videoQuality ?? 2;
      return quality > 2;
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context)!;
    final allFeatures = widget.features;
    final displayFeatures = _isExpanded ? allFeatures : allFeatures.take(3).toList();


    return LoadingOverlayWidget(
      isLoading: _isProcessing,
      borderRadius: BorderRadius.circular(16.r),
      overlayColor: Colors.black.withOpacity(0.3),
      loadingBackgroundColor: Colors.white,
      loadingTextColor: AppTheme.lightPrimaryColor,
      loadingIconSize: 32.w,
      animationDuration: const Duration(milliseconds: 250),
      child: _buildMainContent(localizations, displayFeatures, context),
    );
  }

  Widget _buildMainContent(S localizations, List<VideoEntity> displayFeatures, BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppTheme.getSecondaryBackgroundColor(context),
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [_buildHeader(localizations), _buildFeaturesGrid(displayFeatures, context)],
      ),
    );
  }

  Widget _buildHeader(S localizations) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 10.h),
      child: Row(
        children: [
          Container(child: SvgPicture.asset('assets/images/icons/feature.svg')),
          SizedBox(width: 7.w),
          Text(
            widget.localization?.feature ?? "Tính năng",
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).textTheme.headlineSmall?.color,
            ),
          ),
          const Spacer(),
          _buildExpandButton(localizations),
        ],
      ),
    );
  }

  Widget _buildExpandButton(S localizations) {
    return GestureDetector(
      onTap: _toggleExpanded,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        child: Row(
          children: [
            Text(
              _isExpanded ? widget.localization?.compact ?? "Thu gọn" : widget.localization?.expand ?? "Thêm",
              style: TextStyle(
                fontSize: 12.sp,
                color: AppTheme.getThirdTextColor(context),
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(width: 4.w),
            Icon(
              _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              size: 20.sp,
              color: AppTheme.getThirdTextColor(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturesGrid(List<VideoEntity> displayFeatures, BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 16.w,
          mainAxisSpacing: 10.h,
          childAspectRatio: 1.15,
        ),
        itemCount: displayFeatures.length,
        itemBuilder: (context, index) {
          final feature = displayFeatures[index];
          final title = feature.labelTitleKey;
          final icon = feature.icons;
          final dpCode = feature.dpCode ?? '';
          final iconotify = feature.iconify;
          final img = feature.img;
          final isEnabled = _isGloballyEnabledFor(feature);

          return _buildFeatureCard(
            context: context,
            isActiveColor: widget.isActiveColor,
            icon: icon,
            iconify: iconotify,
            img: img,
            title: S.of(context)?.getTranslation(title ?? '') ?? title ?? '',
            isActive: _getFeatureActiveState(feature),
            onTap: () => _handleFeatureTap(dpCode, feature.toFeatureType() ?? FeatureType.unknown),
            isEnabled: isEnabled,
          );
        },
      ),
    );
  }

  Widget _buildFeatureCard({
    required BuildContext context,
    IconData? icon,
    String? iconify,
    String? img,
    required String title,
    required bool isActive,
    required bool isActiveColor,
    required VoidCallback onTap,
    bool isLoading = false,
    bool isEnabled = true,
  }) {
    final scale = MediaQuery.textScaleFactorOf(context).clamp(1.0, 1.25);
    return GestureDetector(
      onTap: (isLoading || !isEnabled || !isActiveColor) ? null : onTap, // ❌ block tap khi disable
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64.w,
            height: 64.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (!isLoading)
                  (() {
                    if (img != null) {
                      final resolvedImg =
                          isActive
                              ? ('${img}_active.svg')
                              : Theme.of(context).brightness == Brightness.dark
                              ? '${img}_dark.svg'
                              : '${img}_unactive.svg';

                      return SvgPicture.asset(resolvedImg);
                    } else if (iconify != null) {
                      return Iconify(
                        iconify,
                        color:
                            !isActiveColor
                                ? Colors.grey.shade400
                                : isActive
                                ? Colors.white
                                : AppTheme.lightTextColor,
                        size: 32.sp,
                      );
                    } else {
                      return Icon(
                        icon ?? Icons.help_outline,
                        color:
                            !isActiveColor
                                ? Colors.grey.shade400
                                : isActive
                                ? Colors.white
                                : AppTheme.lightTextColor,
                        size: 32.sp,
                      );
                    }
                  })(),
                if (isLoading)
                  SizedBox(
                    width: 32.sp,
                    height: 32.sp,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(const Color.fromARGB(255, 96, 95, 95)),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: 6.h),

      Expanded(

        child: Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textScaleFactor: scale,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: 11.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
      )
        ],
      ),
    );
  }
}

/// Helper class để quản lý feature items
class FeatureItem {
  final IconData icon;
  final String title;
  final bool isActive;
  final bool isLoading;
  final VoidCallback onTap;
  final bool isEnabled;
  FeatureItem({
    required this.icon,
    required this.title,
    required this.isActive,
    required this.onTap,
    this.isEnabled = false,
    this.isLoading = false,
  });
}
