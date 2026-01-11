import 'package:equatable/equatable.dart';

abstract class NotificationsEvent extends Equatable {
  const NotificationsEvent();

  @override
  List<Object?> get props => [];
}

class GetPushStatusRequested extends NotificationsEvent {}

class SetPushStatusRequested extends NotificationsEvent {
  final bool enable;

  const SetPushStatusRequested(this.enable);

  @override
  List<Object?> get props => [enable];
}

class GetNotificationSettingsRequested extends NotificationsEvent {}
