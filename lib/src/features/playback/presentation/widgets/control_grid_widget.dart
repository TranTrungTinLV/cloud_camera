import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/playback/data/mocks/playback_mock_data.dart';
import 'package:camera_app/src/features/playback/presentation/widgets/control_playback_widget.dart';
import 'package:camera_app/src/features/videos/presentation/control_videos_routers/control_widget_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ControlGridWidget extends StatelessWidget {
  const ControlGridWidget({
    super.key,
    required this.selectedFeature,
    required this.currentSpeedText,
    required this.onToggleFeature,
    required this.childDate,
    this.onCloudStorageTap,
    this.deviceId,
    this.onAdvancedControlsTap,
  });

  final FeatureType? selectedFeature;
  final String currentSpeedText;
  final Function(FeatureType feature) onToggleFeature;
  final Widget childDate;
  final VoidCallback? onCloudStorageTap;
  final String? deviceId;
  final VoidCallback? onAdvancedControlsTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        childDate,
        Row(
          spacing: 10.sp,
          children: [
            ..._buildGridItems(),
            // Advanced controls button
          ],
        ),
      ],
    );
  }

  List<Widget> _buildGridItems() {
    return List.generate(featurePlayBack.sublist(1, 3).length, (index) {
      final feature = featurePlayBack[index].toFeatureType()!;
      final isActive = _isFeatureActive(feature);
      final item = featurePlayBack[index];

      // Use custom callback for cloud storage if provided
      final onTapCallback =
          (item.labelPlayBack == 'cloud' && onCloudStorageTap != null)
              ? onCloudStorageTap
              : () => onToggleFeature(feature);

      return GestureDetector(
        onTap: onTapCallback,
        child: ControlPlaybackWidget(
          icons: item.iconPlayBack,
          colorIcon: isActive ? AppTheme.lightSecondaryColor : AppTheme.lightTextSecondaryColor,
          speed: currentSpeedText,
          colorSpeed: isActive ? AppTheme.lightSecondaryColor : AppTheme.lightTextSecondaryColor,
        ),
      );
    });
  }

  bool _isFeatureActive(FeatureType feature) {
    return (feature == FeatureType.speed) ? (feature == selectedFeature) : (feature == selectedFeature);
  }
}
