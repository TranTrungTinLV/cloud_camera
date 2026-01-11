class DeviceTime {
  final String dateTimeFormat;
  final String timeFormat;
  final String systemTime;
  final bool dst;
  final String? deviceId;
  final int timezone; // Múi giờ theo giờ (VD: +7 cho Việt Nam)

  DeviceTime({
    required this.dateTimeFormat,
    required this.timeFormat,
    required this.systemTime,
    required this.dst,
    this.deviceId,
    required this.timezone,
  });

  DeviceTime copyWith({
    String? dateTimeFormat,
    String? timeFormat,
    String? systemTime,
    bool? dst,
    String? deviceId,
    int? timezone,
  }) {
    return DeviceTime(
      dateTimeFormat: dateTimeFormat ?? this.dateTimeFormat,
      timeFormat: timeFormat ?? this.timeFormat,
      systemTime: systemTime ?? this.systemTime,
      dst: dst ?? this.dst,
      deviceId: deviceId ?? this.deviceId,
      timezone: timezone ?? this.timezone,
    );
  }
}
