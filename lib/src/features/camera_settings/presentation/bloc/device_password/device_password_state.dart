part of 'device_password_bloc.dart';

abstract class DevicePasswordState {}

class PasswordInitial extends DevicePasswordState {}

class PasswordLoading extends DevicePasswordState {}

class PasswordSuccess extends DevicePasswordState {}

class PasswordFailure extends DevicePasswordState {
  final String message;
  PasswordFailure(this.message);
}
