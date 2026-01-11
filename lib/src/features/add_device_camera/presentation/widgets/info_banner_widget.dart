/// -------------------------------------------------------------------------
/// 📁 info_banner_widget.dart
///
/// ✅ Mục đích:
/// Widget hiển thị banner thông tin về việc chỉ hỗ trợ mạng 2.4G
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class InfoBannerWidget extends StatelessWidget {
  const InfoBannerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);

    return Container(
      padding: EdgeInsets.all(16.sp),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.orange[600], size: 20.r),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              localizations?.just_24g_network ?? "",
              style: TextStyle(fontSize: 14.sp, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}
