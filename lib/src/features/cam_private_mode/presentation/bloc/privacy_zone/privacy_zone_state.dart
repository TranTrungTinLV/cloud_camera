part of 'privacy_zone_bloc.dart';

abstract class PrivacyZoneState {}

class PrivacyZoneInitial extends PrivacyZoneState {}

class PrivacyZoneLoading extends PrivacyZoneState {}

class PrivacyZoneLoaded extends PrivacyZoneState {
  final PrivacyZone privacyZone;
  final String? message; // Optional message for success or error
  PrivacyZoneLoaded(this.privacyZone, {this.message});
}

class PrivacyZoneToggled extends PrivacyZoneState {
  final bool enabled;
  final String? message; // Optional message for success or error
  PrivacyZoneToggled(this.enabled, {this.message});
}

class PrivacyZoneError extends PrivacyZoneState {
  final String message;
  PrivacyZoneError(this.message);
}
