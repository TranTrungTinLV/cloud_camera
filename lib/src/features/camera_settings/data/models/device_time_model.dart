import 'package:camera_app/src/features/camera_settings/domain/entities/device_time.dart';

class DeviceTimeModel extends DeviceTime {
  DeviceTimeModel({
    required super.dateTimeFormat,
    required super.timeFormat,
    required super.systemTime,
    required super.dst,
    super.deviceId,
    required super.timezone,
  });

  // Chuyển đổi entity thành chuỗi XML cho API call
  String toXmlString() {
    return '''
<SystemTime>
  <DateTimeFormat>$dateTimeFormat</DateTimeFormat>
  <TimeFormat>$timeFormat</TimeFormat>
  <SystemTime>$systemTime</SystemTime>
  <DST>${dst ? '1' : '0'}</DST>
  <Timezone>$timezone</Timezone>
</SystemTime>
''';
  }

  // Factory constructor để tạo DeviceTimeModel với thời gian hiện tại
  factory DeviceTimeModel.withCurrentTime({bool dst = false, String? deviceId, int? customTimezone}) {
    final now = DateTime.now();

    // Sử dụng múi giờ tùy chỉnh hoặc múi giờ hiện tại của thiết bị
    final timezone = customTimezone ?? now.timeZoneOffset.inHours;

    final year = now.year.toString();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    final second = now.second.toString().padLeft(2, '0');

    // Định dạng múi giờ cho chuỗi thời gian
    final sign = timezone >= 0 ? '+' : '-';
    final tzFormatted = '$sign${timezone.abs().toString().padLeft(2, '0')}';

    // Định dạng: YYYYMMDD T hhmmss +zz
    final systemTime = '$year$month$day T $hour$minute$second $tzFormatted';

    return DeviceTimeModel(
      dateTimeFormat: 'YYYYMMDD T hhmmss +zz',
      timeFormat: '24hour',
      systemTime: systemTime,
      dst: dst,
      deviceId: deviceId,
      timezone: timezone,
    );
  }

  // Lấy chuỗi hiển thị múi giờ dưới dạng GMT
  String getTimezoneDisplay() {
    final sign = timezone >= 0 ? '+' : '-';
    return 'GMT $sign${timezone.abs().toString().padLeft(2, '0')}:00';
  }
}
