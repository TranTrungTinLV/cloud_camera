part of 'device_password_bloc.dart';

abstract class DevicePasswordEvent {}

class SubmitPasswordChange extends DevicePasswordEvent {
  final String did;
  final String oldPassword;
  final String newPassword;

  SubmitPasswordChange(this.did, this.oldPassword, this.newPassword);
}
