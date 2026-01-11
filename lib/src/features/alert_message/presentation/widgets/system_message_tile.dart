/// system_message_tile.dart
/// Widget hiển thị tin nhắn hệ thống
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

class SystemMessageTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String content;
  final String thumb;
  final VoidCallback? onTap;
  final S? localization;

  const SystemMessageTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.content,
    required this.thumb,
    required this.onTap,
    this.localization,
  });

  @override
  Widget build(BuildContext context) {
    final imgProvider =
        (thumb.startsWith('http'))
            ? NetworkImage(thumb)
            : thumb.endsWith('.svg')
            ? null // We'll use SvgPicture for SVG files
            : AssetImage(thumb) as ImageProvider?;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.sp),
      child: Stack(
        children: [
          // Shadow layer
          Container(
            margin: EdgeInsets.only(top: 55.h, right: 10.w, left: 10.w),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(14.sp),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10.sp, offset: Offset(0, 2.sp))],
            ),
            child: SizedBox(width: double.infinity, height: 50.h),
          ),
          // Main content
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14.sp),
              color: Theme.of(context).cardColor,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 7.sp, offset: Offset(0, 2.sp))],
            ),
            padding: EdgeInsets.all(10.sp),
            child: Row(
              spacing: 10.w,
              children: [
                // Icon container
                Container(
                  width: 60.w,
                  height: 60.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6.r),
                    color: Colors.orange.withOpacity(0.1),
                  ),
                  child: Center(
                    child:
                        thumb.endsWith('.svg')
                            ? SvgPicture.asset(thumb, width: 30.sp, height: 30.sp)
                            : imgProvider != null
                            ? Image(image: imgProvider, width: 30.sp, height: 30.sp, fit: BoxFit.cover)
                            : Icon(Icons.notifications, size: 30.sp, color: Colors.orange),
                  ),
                ),
                // Content
                SizedBox(
                  width: 300.w,
                  child: Column(
                    spacing: 3.h,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: GoogleFonts.inter(fontSize: 17.sp, fontWeight: FontWeight.w600)),
                      Text(subtitle, style: GoogleFonts.inter(fontSize: 16.sp)),
                      if (content.isNotEmpty)
                        Text(
                          content,
                          style: GoogleFonts.inter(fontSize: 14.sp, color: Colors.grey[600]),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      Row(
                        children: [
                          Icon(Icons.system_update, size: 14.sp, color: Colors.grey[600]),
                          SizedBox(width: 4.w),
                          Text(localization?.system_notification ?? "", style: GoogleFonts.inter(fontSize: 14.sp)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
