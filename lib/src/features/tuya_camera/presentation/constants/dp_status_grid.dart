import 'package:camera_app/src/features/tuya_camera/presentation/widgets/dp_code_icon_map.dart';
import 'package:flutter/material.dart';

class DpStatusGrid extends StatelessWidget {
  final Map<String, dynamic> dps;

  const DpStatusGrid({super.key, required this.dps});

  @override
  Widget build(BuildContext context) {
    final items = dps.entries.where((e) => dpCodeToIcon.containsKey(e.key)).toList();

    return GridView.builder(
      shrinkWrap: true,
      itemCount: items.length,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4),
      itemBuilder: (context, index) {
        final dpCode = items[index].key;
        final value = items[index].value;
        final icon = dpCodeToIcon[dpCode]!;

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: _getColor(value)),
            const SizedBox(height: 4),
            Text("DP $dpCode", style: const TextStyle(fontSize: 11)),
          ],
        );
      },
    );
  }

  Color _getColor(dynamic value) {
    if (value is bool) return value ? Colors.green : Colors.grey;
    if (value is num) return value > 0 ? Colors.orange : Colors.grey;
    if (value is String && value.isNotEmpty) return Colors.blue;
    return Colors.grey;
  }
}
