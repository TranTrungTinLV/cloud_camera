import 'package:camera_app/generated/l10n.dart';
import 'package:flutter/material.dart';

String? mapBLEdeviceType(BuildContext context, String deviceType) {
  final s = S.of(context)!;

  return switch (true) {
    _ when deviceType.contains('200') || deviceType.contains('300') || deviceType.contains('400') =>
      s.ble_type_bluetooth,
    _ when deviceType.contains('301') || deviceType.contains('401') => s.ble_type_combo,
    _ when deviceType.contains('304') => s.ble_type_combo_bt_pairing_no_wifi,
    _ when deviceType.contains('404') => s.ble_type_combo_bt_pairing_wifi_unstable,
    _ => '${s.unknown} $deviceType',
  };
}
