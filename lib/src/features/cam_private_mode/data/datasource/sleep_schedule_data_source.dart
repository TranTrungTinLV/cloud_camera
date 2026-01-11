import 'package:flutter/material.dart';

abstract class SleepRemoteDataSource {
  Future<void> scheduleSleep(String deviceId, int channel, TimeOfDay from, TimeOfDay to);
  Future<void> sendSleepScheduleXml(String deviceId, String xml);
  Future<void> saveCustomSleepSchedule(String deviceId, String start, String end, List<String> days);
}
