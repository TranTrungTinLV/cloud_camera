import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/enums/customButtonType.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/widgets/add_device_list/device_name_section.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/widgets/add_device_list/edit_device_name_dialog.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/widgets/add_device_list/family_selection_card.dart';
import 'package:camera_app/src/features/add_device_camera/presentation/widgets/add_device_list/family_selection_dialog.dart';
import 'package:camera_app/src/widgets/appBar/custom_appbar_widget.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AddDeviceTolistScreen extends StatefulWidget {
  const AddDeviceTolistScreen({super.key});

  @override
  State<AddDeviceTolistScreen> createState() => _AddDeviceTolistScreenState();
}

class _AddDeviceTolistScreenState extends State<AddDeviceTolistScreen> {
  String selectedFamily = "";
  final TextEditingController deviceIdController = TextEditingController();
  List<String> families = [];

  // // ✅ Device info từ pairing
  // String? _deviceId;
  // String? _deviceName;
  // String? _ssid;
  // bool _pairingSuccess = false;

  @override
  void initState() {
    super.initState();
    deviceIdController.text = "118961402";
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final localizations = S.of(context);
    families = [
      localizations?.room_garden ?? "Garden",
      localizations?.room_garage ?? "Garage",
      localizations?.room_living ?? "Living room",
      localizations?.room_bedroom ?? "Bedroom",
      localizations?.room_kitchen ?? "Kitchen",
      localizations?.camera_house_default ?? "Camera's house",
    ];
    if (selectedFamily.isEmpty) {
      selectedFamily = localizations?.camera_house_default ?? "Camera's house";
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);

    return Scaffold(
      appBar: CustomAppBar(title: localizations?.add_device_title ?? "", onBackPressed: () => Navigator.pop(context)),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20.h),

            DeviceIdSection(deviceId: deviceIdController.text, onEditPressed: () => _handleEditDeviceId(context)),

            SizedBox(height: 60.h),

            // Family Selection
            Text(
              localizations?.select_group ?? "",
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 16.sp, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 16.h),
            FamilySelectionCard(selectedFamily: selectedFamily, onTap: () => _handleSelectFamily(context)),

            const Spacer(),

            CustomBottom(
              title: localizations?.complete_title ?? "",
              onPressed: _handleComplete,
              type: CustomButtonType.gradient,
            ),
          ],
        ),
      ),
    );
  }

  void _handleEditDeviceId(BuildContext context) {
    showEditDeviceIdDialog(
      context: context,
      initialValue: deviceIdController.text,
      onSaved: (newValue) => setState(() => deviceIdController.text = newValue),
    );
  }

  void _handleSelectFamily(BuildContext context) {
    showFamilySelectionDialog(
      context: context,
      families: families,
      selectedFamily: selectedFamily,
      onSelected: (family) => setState(() => selectedFamily = family),
    );
  }

  void _handleComplete() {
    Navigator.pushNamedAndRemoveUntil(context, '/bottomNavigation', (route) => false);
  }

  @override
  void dispose() {
    deviceIdController.dispose();
    super.dispose();
  }
}
