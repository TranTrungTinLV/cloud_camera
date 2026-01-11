import 'package:equatable/equatable.dart';

abstract class DeviceTimeState extends Equatable {
  const DeviceTimeState();

  @override
  List<Object?> get props => [];
}

class DeviceTimeInitial extends DeviceTimeState {}

class DeviceTimeLoading extends DeviceTimeState {}

class DeviceTimeLoaded extends DeviceTimeState {
  final String formattedTime;
  final bool isDST;
  final String? deviceId;
  final int timezone;
  final String timezoneDisplay;

  const DeviceTimeLoaded({
    required this.formattedTime,
    required this.isDST,
    this.deviceId,
    required this.timezone,
    required this.timezoneDisplay,
  });

  @override
  List<Object?> get props => [formattedTime, isDST, deviceId, timezone, timezoneDisplay];

  DeviceTimeLoaded copyWith({
    String? formattedTime,
    bool? isDST,
    String? deviceId,
    int? timezone,
    String? timezoneDisplay,
  }) {
    return DeviceTimeLoaded(
      formattedTime: formattedTime ?? this.formattedTime,
      isDST: isDST ?? this.isDST,
      deviceId: deviceId ?? this.deviceId,
      timezone: timezone ?? this.timezone,
      timezoneDisplay: timezoneDisplay ?? this.timezoneDisplay,
    );
  }
}

class DeviceTimeSyncing extends DeviceTimeState {}

class DeviceTimeSyncSuccess extends DeviceTimeState {
  final String formattedTime;
  final int timezone;
  final String timezoneDisplay;

  const DeviceTimeSyncSuccess({required this.formattedTime, required this.timezone, required this.timezoneDisplay});

  @override
  List<Object?> get props => [formattedTime, timezone, timezoneDisplay];
}

class DeviceTimeSyncFailure extends DeviceTimeState {
  final String error;

  const DeviceTimeSyncFailure({required this.error});

  @override
  List<Object?> get props => [error];
}
