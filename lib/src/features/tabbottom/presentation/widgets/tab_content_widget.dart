import 'package:camera_app/src/core/enums/warningScreenMode.dart';
import 'package:camera_app/src/features/alert_message/presentation/views/warning_scr.dart';
import 'package:camera_app/src/features/home/presentation/views/home_screen.dart';
import 'package:camera_app/src/features/user_profile/user_profile.dart';
import 'package:flutter/material.dart';

/// -------------------------------------------------------------------------
/// 📱 TabContentWidget (FIXED)
///
/// ✅ Thay đổi:
/// - Sử dụng IndexedStack thay vì conditional rendering
/// - Giữ state của tất cả tabs đã visited
/// - Tránh dispose/rebuild không cần thiết
/// -------------------------------------------------------------------------
class TabContentWidget extends StatefulWidget {
  final int currentIndex;
  final bool isGrid;

  const TabContentWidget({super.key, required this.currentIndex, required this.isGrid});

  @override
  State<TabContentWidget> createState() => TabContentWidgetState();
}

class TabContentWidgetState extends State<TabContentWidget> with AutomaticKeepAliveClientMixin {
  // ✅ Giữ state của widget khi parent rebuild
  @override
  bool get wantKeepAlive => true;

  final GlobalKey<WarningScreenState> _warningKey = GlobalKey();

  // Track visited tabs để trigger load data lần đầu
  final Set<int> _visitedTabs = {0};

  // ✅ Lazy initialization cho các tab
  late final List<Widget> _pages = [
    // Tab 0: Home
    HomeScreen(),
    // Tab 1: Scene Setup
    // const SceneSetupScreen(),
    // Tab 2: Warning
    WarningScreen(key: _warningKey, deviceId: null, mode: WarningScreenMode.tabMain),
    // Tab 3: Mall

    // BlocProvider(
    //   // Tab 3: Mall
    //   create: (context) => sl<MallBloc>()..add(const OpenMall()),
    //   child: const MallScreen(),
    // ),
    // Tab 4: User Profile
    InfoUserScreen(), // Tab 4: User Profile
    //test will delete
    // BlocProvider(create: (context) => sl<MallBloc>()..add(const OpenMall()), child: const MallScreen()),
  ];

  @override
  void didUpdateWidget(covariant TabContentWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Trigger refresh cho Warning tab MỖI KHI switch vào tab này
    if (widget.currentIndex == 1 && oldWidget.currentIndex != 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Force reload để đảm bảo data luôn fresh (bypass skip check)
        _warningKey.currentState?.forceRefresh();
      });
    }
    _visitedTabs.add(widget.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    // ✅ CRITICAL: Gọi super.build khi dùng AutomaticKeepAliveClientMixin
    super.build(context);

    // ✅ IndexedStack giữ state của TẤT CẢ tabs
    // Chỉ hiển thị tab hiện tại, nhưng không dispose các tab khác
    return IndexedStack(index: widget.currentIndex, children: _pages);
  }
}
