part of 'home_bloc.dart';

abstract class HomeState {}

class DeviceLoading extends HomeState {}

class DeviceLoaded extends HomeState {
  final List<TuyaCameraModel> devices;
  DeviceLoaded(this.devices);
}

class DeviceError extends HomeState {
  final String message;
  DeviceError(this.message);
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<TuyaCameraModel> devices;

  HomeLoaded(this.devices);
}

class HomeError extends HomeState {
  final String message;

  HomeError(this.message);
}
