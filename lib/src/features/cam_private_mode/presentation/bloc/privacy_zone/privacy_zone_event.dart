part of 'privacy_zone_bloc.dart';

abstract class PrivacyZoneEvent {}

class LoadPrivacyZoneStatus extends PrivacyZoneEvent {
  final String deviceId;
  LoadPrivacyZoneStatus(this.deviceId);
}

class TogglePrivacyZoneEvent extends PrivacyZoneEvent {
  final String deviceId;
  final bool enable;
  TogglePrivacyZoneEvent(this.deviceId, this.enable);
}
