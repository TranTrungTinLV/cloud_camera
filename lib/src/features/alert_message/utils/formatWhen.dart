import 'package:camera_app/src/features/alert_message/domain/entities/message_entity.dart';

String _two(int n) => n.toString().padLeft(2, '0');
String formatWhen(TuyaMessage m) {
  DateTime? dt;
  if (m.time != 0) {
    final millis = (m.time < 1000000000000) ? m.time * 1000 : m.time;
    dt = DateTime.fromMillisecondsSinceEpoch(millis);
  }
  if (dt == null || dt.millisecondsSinceEpoch == 0) {
    return m.dateTime.isNotEmpty ? m.dateTime : '';
  }
  return "${_two(dt.hour)}:${_two(dt.minute)}:${_two(dt.second)}";
}
