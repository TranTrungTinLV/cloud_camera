part of 'alert_bloc.dart';

abstract class AlertState {}

class AlertInitial extends AlertState {}

class AlertLoading extends AlertState {}

class AlertLAllLoading extends AlertState {}

class AlertDaysLoaded extends AlertState {
  final List<String> days;
  AlertDaysLoaded(this.days);
}

class AlertListLoaded extends AlertState {
  final List<TuyaMessage> alerts;
  AlertListLoaded(this.alerts);
}

class AlertError extends AlertState {
  final String message;
  AlertError(this.message);
}

class AlertAllError extends AlertState {
  final String message;
  AlertAllError(this.message);
}

class AlertTypesLoaded extends AlertState {
  final List<AlertTypeEntity> alertTypes;
  AlertTypesLoaded(this.alertTypes);
}

class MessagesLoaded extends AlertState {
  final List<TuyaMessage> messages;
  
  MessagesLoaded(this.messages);
}

class MessagesAllLoaded extends AlertState {
  final List<TuyaMessage> messages;
  MessagesAllLoaded(this.messages);
}

class Filtered extends AlertState {
  final List<TuyaMessage> messages;
  final String? selectedCode;
  Filtered({this.selectedCode, required this.messages});
}

class NoMessages extends AlertState {}

class ImageDecrypted extends AlertState {
  final String url;
  final Uint8List imageBytes;
  ImageDecrypted({required this.url, required this.imageBytes});
}

class DecryptImageError extends AlertState {
  final String message;
  DecryptImageError(this.message);
}

// ========== MESSAGE MANAGEMENT STATES ==========
class MessageActionSuccess extends AlertState {
  final String message;
  MessageActionSuccess(this.message);
}

class MessageActionError extends AlertState {
  final String message;
  MessageActionError(this.message);
}
