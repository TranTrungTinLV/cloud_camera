import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../domain/entities/home_entity.dart';
import '../../domain/entities/room_entity.dart';

class RoomInfoSection extends StatelessWidget {
  final RoomEntity room;
  final HomeEntity? home;
  final S localizations;
  final Function(String)? onRoomNameUpdated;

  const RoomInfoSection({
    super.key,
    required this.room,
    required this.localizations,
    this.home,
    this.onRoomNameUpdated,
  });

  void _showEditRoomNameDialog(BuildContext context) {
    final TextEditingController controller = TextEditingController(text: room.name);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: AppTheme.getSurfaceColor(context),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            width: 340,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title
                Text(
                  localizations.room_name,
                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: AppTheme.getTextColor(context)),
                ),
                SizedBox(height: 24.h),

                // Text Field
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.getTextColor(context),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      filled: true,
                      border: InputBorder.none,
                      fillColor: AppTheme.getBackgroundColor(context),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      suffixIcon: IconButton(
                        icon: Icon(Icons.clear, color: AppTheme.getTextColor(context), size: 20),
                        onPressed: () => controller.clear(),
                      ),
                    ),
                    style: TextStyle(fontSize: 16, color: AppTheme.getTextColor(context)),
                    autofocus: true,
                  ),
                ),
                const SizedBox(height: 24),

                // Buttons
                Row(
                  children: [
                    // Confirm Button
                    Expanded(
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: Color(0xFFE57534), // Orange color
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: TextButton(
                          onPressed: () {
                            onRoomNameUpdated?.call(controller.text.trim());
                            Navigator.of(context).pop();
                          },
                          child: Text(
                            localizations.confirm,
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Cancel Button
                    Expanded(
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          border: Border.all(color: Color(0xFFE57534), width: 1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          child: Text(
                            localizations.cancel,
                            style: TextStyle(color: Color(0xFFE57534), fontSize: 16, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppTheme.getTopBarBackgroundColor(context),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            localizations.room_name,
            style: TextStyle(color: AppTheme.getTextColor(context), fontSize: 16, fontWeight: FontWeight.w500),
          ),
          Row(
            children: [
              Text(room.name, style: TextStyle(color: AppTheme.getSecondaryTextColor(context), fontSize: 16)),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _showEditRoomNameDialog(context),
                child: Icon(Icons.edit, color: AppTheme.getIconColor(context), size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
