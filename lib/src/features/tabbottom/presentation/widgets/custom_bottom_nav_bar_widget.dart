import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// -------------------------------------------------------------------------
/// 📱 CustomBottomNavBarWidget
///
/// ✅ Mục đích:
/// Widget BottomNavigationBar tùy chỉnh với 5 tab và custom styling:
/// - Home: 🏠 Icon home màu cam khi selected
/// - Playback: 📦 Icon khối 3D màu đen khi selected
/// - Warning: 💬 Icon chat bubble màu đen khi selected
/// - Mall: 🛍️ Icon shopping bag màu đen khi selected
/// - Account: 🛡️ Icon security màu đen khi selected
///
/// ✅ Features:
/// - Custom container background cho selected state
/// - Rounded corners (8px)
/// - Custom colors: cam cho home, đen cho others
/// -------------------------------------------------------------------------
class CustomBottomNavBarWidget extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNavBarWidget({super.key, required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(splashFactory: NoSplash.splashFactory),
      child: BottomNavigationBar(
        onTap: onTap,
        currentIndex: currentIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Theme.of(context).cardColor,
        selectedLabelStyle: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w500),
        unselectedLabelStyle: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.w400),
        selectedItemColor: Colors.grey[800],
        unselectedItemColor: Colors.grey[600],
        showSelectedLabels: true,
        showUnselectedLabels: true,
        elevation: 8,
        items: [
          BottomNavigationBarItem(
            icon: Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: currentIndex == 0 ? Color(0xFFFF9800) : Colors.transparent,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(Icons.home_rounded, color: currentIndex == 0 ? Colors.white : Colors.grey[600], size: 24.sp),
            ),
            label: "",
          ),
          // BottomNavigationBarItem(
          //   icon: Container(
          //     padding: EdgeInsets.all(8.w),
          //     decoration: BoxDecoration(
          //       color: currentIndex == 1 ? Color(0xFFFF9800) : Colors.transparent,
          //       borderRadius: BorderRadius.circular(8.r),
          //     ),
          //     child: Icon(
          //       Icons.view_in_ar_rounded,
          //       color: currentIndex == 1 ? Colors.white : Colors.grey[600],
          //       size: 24.sp,
          //     ),
          //   ),
          //   label: "",
          // ),
          BottomNavigationBarItem(
            icon: Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: currentIndex == 1 ? Color(0xFFFF9800) : Colors.transparent,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(
                Icons.chat_bubble_rounded,
                color: currentIndex == 1 ? Colors.white : Colors.grey[600],
                size: 24.sp,
              ),
            ),
            label: "",
          ),
          // BottomNavigationBarItem(
          //   icon: Container(
          //     padding: EdgeInsets.all(8.w),
          //     decoration: BoxDecoration(
          //       color: currentIndex == 3 ? Color(0xFFFF9800) : Colors.transparent,
          //       borderRadius: BorderRadius.circular(8.r),
          //     ),
          //     child: Icon(
          //       Icons.shopping_bag_rounded,
          //       color: currentIndex == 3 ? Colors.white : Colors.grey[600],
          //       size: 24.sp,
          //     ),
          //   ),
          //   label: "",
          // ),
          BottomNavigationBarItem(
            icon: Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: currentIndex == 2 ? Color(0xFFFF9800) : Colors.transparent,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(
                Icons.security_rounded,
                color: currentIndex == 2 ? Colors.white : Colors.grey[600],
                size: 24.sp,
              ),
            ),
            label: "",
          ),
          // BottomNavigationBarItem(
          //   icon: Container(
          //     padding: EdgeInsets.all(8.w),
          //     decoration: BoxDecoration(
          //       color: currentIndex == 3 ? Color(0xFFFF9800) : Colors.transparent,
          //       borderRadius: BorderRadius.circular(8.r),
          //     ),
          //     child: Icon(
          //       Icons.shopping_bag_rounded,
          //       color: currentIndex == 3 ? Colors.white : Colors.grey[600],
          //       size: 24.sp,
          //     ),
          //   ),
          //   label: "",
          // ),
        ],
      ),
    );
  }
}
