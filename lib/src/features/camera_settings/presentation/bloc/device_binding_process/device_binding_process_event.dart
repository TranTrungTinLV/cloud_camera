part of 'device_binding_process_bloc.dart';

sealed class DeviceBindingEvent {}

class StartBinding extends DeviceBindingEvent {
  final DeviceBindingEntity device;
  StartBinding(this.device);
}

class ShareDeviceToGuestEvent extends DeviceBindingEvent {
  final String email;
  final String deviceId;
  final String sn;
  final String encrypt;
  final List<String> permissions;

  ShareDeviceToGuestEvent({
    required this.email,
    required this.deviceId,
    required this.sn,
    required this.encrypt,
    required this.permissions,
  });
}

class UpdateUserPermissionEvent extends DeviceBindingEvent {
  final String deviceId;
  final String userEmail;
  final List<String> permissions;

  UpdateUserPermissionEvent({required this.deviceId, required this.userEmail, required this.permissions});
}
