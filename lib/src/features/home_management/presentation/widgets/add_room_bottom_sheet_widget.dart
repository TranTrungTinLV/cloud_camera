import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class AddRoomBottomSheet extends StatefulWidget {
  final Function(String) onRoomAdded;
  final S localizations;
  const AddRoomBottomSheet({super.key, required this.onRoomAdded, required this.localizations});

  @override
  _AddRoomBottomSheetState createState() => _AddRoomBottomSheetState();
}

class _AddRoomBottomSheetState extends State<AddRoomBottomSheet> {
  final TextEditingController _roomNameController = TextEditingController();
  String? selectedRoomType;

  final List<String> roomTypes = [
    'Phòng khách',
    'Phòng ngủ chính',
    'Phòng ngủ phụ',
    'Phòng ăn',
    'Phòng bếp',
    'Phòng học',
    'Lối vào',
    'Ban công',
    'Phòng trẻ em',
    'Phòng để đồ mũ',
  ];

  void _addRoom() {
    if (selectedRoomType != null) {
      String roomName = _roomNameController.text.trim().isEmpty ? selectedRoomType! : _roomNameController.text.trim();

      widget.onRoomAdded(roomName);
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _roomNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: AppTheme.getSurfaceColor(context),
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                SizedBox(height: 20),
                Text(widget.localizations.room_name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 16),
                TextField(
                  controller: _roomNameController,
                  decoration: InputDecoration(
                    hintText: widget.localizations.please_fill_in_room_name,
                    hintStyle: TextStyle(color: AppTheme.getTextColor(context)),
                    filled: true,
                    fillColor: AppTheme.getSecondaryBackgroundColor(context),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
              ],
            ),
          ),

          // Room types grid
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 3.2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: roomTypes.length,
                itemBuilder: (context, index) {
                  final roomType = roomTypes[index];
                  final isSelected = selectedRoomType == roomType;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedRoomType = roomType;
                        _roomNameController.text = roomType;
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected ? Color(0xFFE57C5A).withOpacity(0.1) : Colors.transparent,
                        border: Border.all(
                          color: isSelected ? Color(0xFFE57C5A) : Colors.grey[300]!,
                          width: isSelected ? 2 : 1,
                          style: BorderStyle.solid,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          roomType,
                          style: TextStyle(
                            color: isSelected ? Color(0xFFE57C5A) : AppTheme.getTextColor(context),
                            fontSize: 14,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Add button
          Container(
            padding: EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: selectedRoomType != null ? _addRoom : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.lightPrimaryColor,
                  disabledBackgroundColor: AppTheme.getPrimaryColor(context),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                ),
                child: Text(
                  widget.localizations.add_room,
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
