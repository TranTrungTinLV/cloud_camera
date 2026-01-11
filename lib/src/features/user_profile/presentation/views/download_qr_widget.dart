/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/auth/presentation/views/download_qr_widget.dart
///
/// ✅ Mục đích:
/// Widget tạo ảnh QR người dùng để lưu/thao tác chia sẻ.
///
/// ✅ Flow:
/// 1. Nhận key RepaintBoundary.
/// 2. Render thẻ thông tin + QR.
/// 3. Dùng để export thành ảnh.
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/auth/domain/entities/user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:qr_flutter/qr_flutter.dart';

class DowloadCardProfile extends StatelessWidget {
  const DowloadCardProfile({super.key, required this.repaintKey, required this.user1});
  final User user1;
  // final user1 = listUser[0];
  final Key repaintKey;
  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: repaintKey,
      child: Stack(
        children: [
          Container(decoration: BoxDecoration()),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: RepaintBoundary(
                    key: key,
                    child: Center(
                      child: Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          Container(
                            margin: EdgeInsets.only(top: 60.h),
                            padding: EdgeInsets.all(20.sp),
                            width: 320.w,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(28.r),
                              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(height: 60.h),
                                QrImageView(
                                  data: 'https://your-app.com/share?user=${user1.id}',
                                  version: QrVersions.auto,
                                  size: 200.w,
                                ),
                                SizedBox(height: 12.h),
                                Text(
                                  user1.name ?? 'Unknown',
                                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                                ),
                                Text('@${user1.name}', style: TextStyle(fontSize: 14.sp, color: Colors.grey)),
                                SizedBox(height: 20.h),
                              ],
                            ),
                          ),
                          Positioned(
                            top: 0,
                            child: CircleAvatar(backgroundImage: AssetImage('assets/images/levi.png'), radius: 50.r),
                          ),
                        ],
                      ),
                    ),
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
