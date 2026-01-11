import 'package:equatable/equatable.dart';

import '../../domain/entities/doorbell_call.dart';

/// Base class for doorbell events
abstract class DoorbellEvent extends Equatable {
  const DoorbellEvent();

  @override
  List<Object?> get props => [];
}

/// Start listening for doorbell calls
class StartListeningEvent extends DoorbellEvent {}

/// Stop listening for doorbell calls
class StopListeningEvent extends DoorbellEvent {}

/// A new doorbell call was received
class CallReceivedEvent extends DoorbellEvent {
  final DoorbellCall call;

  const CallReceivedEvent(this.call);

  @override
  List<Object?> get props => [call];
}

/// User tapped answer button
class AnswerCallEvent extends DoorbellEvent {
  final String messageId;

  const AnswerCallEvent(this.messageId);

  @override
  List<Object?> get props => [messageId];
}

/// User tapped decline button
class RefuseCallEvent extends DoorbellEvent {
  final String messageId;

  const RefuseCallEvent(this.messageId);

  @override
  List<Object?> get props => [messageId];
}

/// User tapped hangup button
class HangupCallEvent extends DoorbellEvent {
  final String messageId;

  const HangupCallEvent(this.messageId);

  @override
  List<Object?> get props => [messageId];
}

/// Call was answered (confirmation from native)
class CallAnsweredEvent extends DoorbellEvent {
  final String messageId;
  final String? deviceId;

  const CallAnsweredEvent(this.messageId, {this.deviceId});

  @override
  List<Object?> get props => [messageId, deviceId];
}

/// Call ended (hung up, refused, timeout, etc)
class CallEndedEvent extends DoorbellEvent {
  final String messageId;
  final CallStatus endReason;

  const CallEndedEvent(this.messageId, this.endReason);

  @override
  List<Object?> get props => [messageId, endReason];
}

/// Call was answered by another user
class CallAnsweredByOtherEvent extends DoorbellEvent {
  final String messageId;

  const CallAnsweredByOtherEvent(this.messageId);

  @override
  List<Object?> get props => [messageId];
}

/// Generate call from push notification
class GenerateCallFromPushEvent extends DoorbellEvent {
  final String deviceId;
  final String messageType;
  final String messageId;
  final int startTime;
  final String? cid;

  const GenerateCallFromPushEvent({
    required this.deviceId,
    required this.messageType,
    required this.messageId,
    required this.startTime,
    this.cid,
  });

  @override
  List<Object?> get props => [deviceId, messageType, messageId, startTime, cid];
}

/// Reset to idle state
class ResetDoorbellEvent extends DoorbellEvent {}
