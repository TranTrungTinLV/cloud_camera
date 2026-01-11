import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/features/alert_message/domain/entities/alert_types_entity.dart';
import 'package:flutter/material.dart';

class AlertListWidget extends StatelessWidget {
  final List<AlertTypeEntity> alerts;

  const AlertListWidget({super.key, required this.alerts});

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) {
      return Center(child: Text(S.of(context)!.no_alerts_today));
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: alerts.length,
      itemBuilder: (context, index) {
        final alert = alerts[index];
        return _buildAlertTile(alert, context);
      },
    );
  }

  Widget _buildAlertTile(AlertTypeEntity alert, BuildContext context) {
    return ListTile(
      title: Text(alert.describe),
      subtitle: Text("${S.of(context)!.type}: ${_getDescription(alert.msgCodes.join(", "), context)}"),
    );
  }

  String _getDescription(String code, BuildContext context) {
    final map = {
      "ipc_motion": S.of(context)!.motion_detection,
      "ipc_human": S.of(context)!.person_detection,
      "ipc_cat": S.of(context)!.ipc_cat,
      "ipc_car": S.of(context)!.ipc_car,
      "ipc_linger": S.of(context)!.person_lingered_too_long,
      "ipc_passby": S.of(context)!.person_passed_by,
    };
    return map[code] ?? code;
  }
}
