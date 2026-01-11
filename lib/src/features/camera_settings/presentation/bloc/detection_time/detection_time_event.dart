import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

// Lớp cơ sở cho các sự kiện của màn hình cấu hình thời gian phát hiện
abstract class DetectionTimeEvent extends Equatable {
  const DetectionTimeEvent();

  @override
  List<Object?> get props => [];
}

// Sự kiện khi tải cài đặt thời gian phát hiện
class DetectionTimeLoaded extends DetectionTimeEvent {
  final String deviceId;

  const DetectionTimeLoaded(this.deviceId);

  @override
  List<Object> get props => [deviceId];
}

// Sự kiện khi bật/tắt chế độ ban đêm
class EveningModeToggled extends DetectionTimeEvent {
  final bool enabled;

  const EveningModeToggled(this.enabled);

  @override
  List<Object> get props => [enabled];
}

// Sự kiện khi bật/tắt chế độ ban ngày
class DayTimeModeToggled extends DetectionTimeEvent {
  final bool enabled;

  const DayTimeModeToggled(this.enabled);

  @override
  List<Object> get props => [enabled];
}

// Sự kiện khi cập nhật cài đặt thời gian tùy chỉnh
class CustomTimeUpdated extends DetectionTimeEvent {
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final List<String> selectedDays;

  const CustomTimeUpdated({required this.startTime, required this.endTime, required this.selectedDays});

  @override
  List<Object> get props => [startTime, endTime, selectedDays];
}

// Sự kiện khi lưu cài đặt thời gian phát hiện
class DetectionTimeSettingsSaved extends DetectionTimeEvent {
  final String deviceId;

  const DetectionTimeSettingsSaved(this.deviceId);

  @override
  List<Object> get props => [deviceId];
}
