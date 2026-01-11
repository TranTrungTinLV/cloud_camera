import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PopUpMenuButton extends StatelessWidget {
  const PopUpMenuButton({super.key, required this.icon, required this.items, required this.onSelected});
  final IconData icon;
  final List<PopupMenuEntry<String>> items;
  final void Function(String) onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      position: PopupMenuPosition.under,
      icon: Icon(icon, size: 26.sp, color: AppTheme.lightTextSecondaryColor),
      itemBuilder: (BuildContext ctx) => items,
      onSelected: onSelected,
    );
  }
}
