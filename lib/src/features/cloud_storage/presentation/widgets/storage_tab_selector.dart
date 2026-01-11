import 'package:camera_app/generated/l10n.dart';
import 'package:flutter/material.dart';

/// Widget để chọn tab giữa Cloud Storage và Local Storage
class StorageTabSelector extends StatelessWidget {
  const StorageTabSelector({super.key, required this.selectedTab, required this.onTabSelected});

  final int selectedTab;
  final ValueChanged<int> onTabSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(25)),
      child: Row(
        children: [
          _buildTabButton(l10n?.cloud_storage_tab ?? "Cloud Storage", 0),
          _buildTabButton(l10n?.local_storage_tab ?? "Local Storage", 1),
        ],
      ),
    );
  }

  Widget _buildTabButton(String text, int index) {
    bool isSelected = selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTabSelected(index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            boxShadow:
                isSelected ? [const BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))] : null,
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }
}
