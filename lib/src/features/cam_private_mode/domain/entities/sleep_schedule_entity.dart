import 'package:flutter/material.dart';

class SleepScheduleEntity {
  final String deviceId;
  final int channel;
  final TimeOfDay from;
  final TimeOfDay to;

  SleepScheduleEntity({required this.deviceId, required this.channel, required this.from, required this.to});
}
