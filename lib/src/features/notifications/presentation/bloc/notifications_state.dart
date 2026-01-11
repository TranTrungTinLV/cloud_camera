import 'package:equatable/equatable.dart';

import '../../domain/entities/notification_settings.dart';

abstract class NotificationsState extends Equatable {
  const NotificationsState();

  @override
  List<Object?> get props => [];
}

class NotificationsInitial extends NotificationsState {}

class NotificationsLoading extends NotificationsState {}

class GetPushStatusSuccess extends NotificationsState {
  final bool isPushEnabled;

  const GetPushStatusSuccess(this.isPushEnabled);

  @override
  List<Object?> get props => [isPushEnabled];
}

class SetPushStatusSuccess extends NotificationsState {
  final bool isPushEnabled;

  const SetPushStatusSuccess(this.isPushEnabled);

  @override
  List<Object?> get props => [isPushEnabled];
}

class GetNotificationSettingsSuccess extends NotificationsState {
  final NotificationSettings settings;

  const GetNotificationSettingsSuccess(this.settings);

  @override
  List<Object?> get props => [settings];
}

class NotificationsFailure extends NotificationsState {
  final String message;

  const NotificationsFailure(this.message);

  @override
  List<Object?> get props => [message];
}
