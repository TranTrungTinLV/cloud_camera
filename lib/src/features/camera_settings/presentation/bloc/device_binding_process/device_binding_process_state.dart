part of 'device_binding_process_bloc.dart';

sealed class DeviceBindingState {}

class DeviceBindingInitial extends DeviceBindingState {}

class DeviceBindingLoading extends DeviceBindingState {}

class DeviceBindingSuccess extends DeviceBindingState {
  final String? message;
  DeviceBindingSuccess({this.message});
}

class DeviceBindingError extends DeviceBindingState {
  final String message;
  DeviceBindingError(this.message);
}
