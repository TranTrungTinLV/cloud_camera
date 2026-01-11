/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/videos/presentation/widgets/live_view/status_cards_section_widget.dart
///
/// ✅ Mục đích:
/// Widget hiển thị phần status cards trong Live View
///
/// ✅ Chức năng chính:
/// - Hiển thị 4 status cards: Sự kiện, Phát lại, Dịch Vụ, Đã hết hạn
/// - Xử lý tương tác người dùng
/// - Hiển thị badges và subtitles
///
/// ✅ Sử dụng:
/// StatusCardsSectionWidget(
///   onEventTap: () => {},
///   onPlaybackTap: () => {},
///   onServiceTap: () => {},
///   onExpiredTap: () => {},
/// )
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class StatusCardsSectionWidget extends StatelessWidget {
  final VoidCallback? onEventTap;
  final VoidCallback? onPlaybackTap;
  final VoidCallback? onServiceTap;
  final VoidCallback? onServiceCloudTap;
  final VoidCallback? onExpiredTap;
  final TuyaCameraEntity? device;
  final bool isActive;
  const StatusCardsSectionWidget({
    super.key,
    this.onEventTap,
    required this.isActive,
    this.onPlaybackTap,
    this.onServiceTap,
    this.onServiceCloudTap,
    this.onExpiredTap,
    this.device,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context)!;
    return Column(
      children: [
        _buildStatusCardRow([
          _buildStatusCard(
            img: 'assets/images/icons/message.svg',
            isActive: isActive,
            icon: Icons.event,
            title: localizations.events,
            subtitle: "",
            color: Colors.orange,
            context: context,
            onTap: onEventTap ?? () {},
          ),
          // if (device?.isSdCard == true)
          _buildStatusCard(
            img: 'assets/images/icons/playback.svg',
            isActive: isActive,
            icon: Icons.play_arrow,
            title: localizations.playback_view ?? "Phát lại",
            context: context,
            subtitle: "",
            color: AppTheme.getPrimaryColor(context),
            onTap: onPlaybackTap ?? () {},
          ),
        ]),
        SizedBox(height: 12.h),
        _buildStatusCardRow([
          _buildStatusCard(
            icon: Icons.design_services,
            img: 'assets/images/icons/protect.svg',
            isActive: isActive,
            context: context,
            title: "4SG Protect",
            subtitle: "",
            color: AppTheme.getPrimaryColor(context),
            onTap: onServiceTap ?? () {},
          ),
          _buildStatusCard(
            icon: Icons.storage,
            isActive: isActive,
            title: "4SG Cloud",
            img: 'assets/images/icons/cloud.svg',
            context: context,
            subtitle: "4SG Cloud",
            color: Colors.grey,
            badge: "12:54:34",
            badgeSubtitle: "Chuyển động Video",
            onTap: onServiceCloudTap ?? () {},
          ),
        ]),
      ],
    );
  }

  Widget _buildStatusCardRow(List<Widget> cards) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children:
            cards.map((card) {
              final index = cards.indexOf(card);
              return Expanded(
                child: Container(margin: EdgeInsets.only(right: index < cards.length - 1 ? 12.w : 0), child: card),
              );
            }).toList(),
      ),
    );
  }

  Widget _buildStatusCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
    required BuildContext context,
    String? img,
    required bool isActive,
    String? badge,
    String? badgeSubtitle,
  }) {
    return GestureDetector(
      onTap: !isActive ? null : onTap,
      child: Container(
        padding: EdgeInsets.all(12.sp),
        decoration: BoxDecoration(
          color: AppTheme.getSecondaryBackgroundColor(context),
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.max,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 5.w),
                  child: Container(
                    width: 40.w,
                    height: 40.h,
                    padding: EdgeInsets.all(6.w),
                    decoration: BoxDecoration(
                      borderRadius: Theme.of(context).brightness == Brightness.dark ? BorderRadius.circular(8.r) : null,
                      color: Theme.of(context).brightness == Brightness.dark ? Colors.black12 : null,
                    ),
                    child:
                        img != null
                            ? (img.endsWith('.svg')
                                ? SvgPicture.asset(img, width: 13.5.w, height: 13.5.h)
                                : Image.asset(img, width: 13.5.w, height: 13.5.h))
                            : Container(
                              alignment: Alignment.center,
                              child: ShaderMask(
                                blendMode: BlendMode.srcIn,
                                shaderCallback:
                                    (Rect bounds) => LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        const Color(0xff4ECDC4), // teal sáng
                                        const Color(0xff44A08D), // xanh lá nhạt
                                      ],
                                    ).createShader(bounds),

                                child: Expanded(child: Icon(icon, color: Colors.white, size: 26.sp)),
                              ),
                            ),
                  ),
                ),
                SizedBox(width: 11.w),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w500,
                      color: !isActive ? Colors.grey.shade500 : AppTheme.getTextColor(context),
                    ),
                  ),
                ),
                Icon(Icons.arrow_forward_ios, size: 12.sp, color: Colors.grey[400]),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class GradientIcon extends StatelessWidget {
  final IconData icon;
  final List<Color>? gradientColors;
  final double size;

  const GradientIcon({super.key, required this.icon, required this.gradientColors, this.size = 26});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback:
          (Rect bounds) => LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors:
                gradientColors ??
                [
                  const Color(0xff4ECDC4), // teal sáng
                  const Color(0xff44A08D), // xanh lá nhạt
                ],
          ).createShader(bounds),
      child: Expanded(child: Icon(icon, color: Colors.white, size: size.sp)),
    );
  }
}
