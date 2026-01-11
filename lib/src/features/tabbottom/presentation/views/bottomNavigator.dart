import 'package:camera_app/src/features/tabbottom/presentation/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// -------------------------------------------------------------------------
/// 📱 BottomTabNavigationScreen
///
/// ✅ Mục đích:
/// Màn hình chính quản lý navigation với 5 tab: Home, Playback, Warning, Mall, Account.
///
/// ✅ Architecture:
/// - CustomAppBarWidget: AppBar đơn giản với nút + thêm thiết bị
/// - CustomBottomNavBarWidget: Quản lý bottom navigation
/// - TabContentWidget: Quản lý nội dung các tab
///
/// ✅ Responsibilities:
/// - Quản lý state navigation (currentIndex)
/// - Điều phối giữa các components
/// -------------------------------------------------------------------------
class BottomTabNavigationScreen extends StatefulWidget {
  final int initialIndex;

  const BottomTabNavigationScreen({super.key, this.initialIndex = 0});

  @override
  State<BottomTabNavigationScreen> createState() => _BottomTabNavigationScreenState();
}

class _BottomTabNavigationScreenState extends State<BottomTabNavigationScreen> {
  // Navigation state
  late int _currentIndex;

  // Layout state cho Home tab
  final bool _isGridLayout = true;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  // /// Handle tab navigation
  void _onTabChanged(int index) {
    setState(() => _currentIndex = index);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: CustomBottomNavBarWidget(currentIndex: _currentIndex, onTap: _onTabChanged),
      body: SafeArea(child: TabContentWidget(currentIndex: _currentIndex, isGrid: _isGridLayout)),
    );
  }
}
