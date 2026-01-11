import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

Future<void> showFamilySelectionDialog({
  required BuildContext context,
  required List<String> families,
  required String selectedFamily,
  required ValueChanged<String> onSelected,
}) {
  final localizations = S.of(context);

  return showDialog(
    context: context,
    builder:
        (context) => AlertDialog(
          title: Text(localizations?.select_room ?? "Chọn phòng"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children:
                families.map((family) {
                  return ListTile(
                    title: Text(family),
                    trailing:
                        family == selectedFamily ? Icon(Icons.check, color: AppTheme.lightSecondButtonColor) : null,
                    onTap: () {
                      onSelected(family);
                      Navigator.pop(context);
                    },
                  );
                }).toList(),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(localizations?.cancel ?? "Hủy"))],
        ),
  );
}
