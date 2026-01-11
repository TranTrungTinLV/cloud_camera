import 'package:camera_app/generated/l10n.dart';
import 'package:flutter/material.dart';

Future<void> showEditDeviceIdDialog({
  required BuildContext context,
  required String initialValue,
  required ValueChanged<String> onSaved,
}) {
  final TextEditingController controller = TextEditingController(text: initialValue);
  final localizations = S.of(context);

  return showDialog(
    context: context,
    builder:
        (context) => AlertDialog(
          title: Text(localizations?.update_device_name ?? "Chỉnh sửa tên thiết bị"),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: localizations?.input_device_name ?? 'Nhập tên thiết bị',
              border: const OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(localizations?.cancel ?? "Hủy")),
            TextButton(
              onPressed: () {
                onSaved(controller.text);
                Navigator.pop(context);
              },
              child: Text(localizations?.save ?? 'Lưu'),
            ),
          ],
        ),
  );
}
