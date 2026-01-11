import 'package:equatable/equatable.dart';

import '../../domain/entities/doorbell_call.dart';

/// Base class for doorbell states
abstract class DoorbellState extends Equatable {
  const DoorbellState();

  @override
  List<Object?> get props => [];
}

/// Initial idle state - not listening for calls
class DoorbellIdleState extends DoorbellState {}

/// Listening for calls but no active call
class DoorbellListeningState extends DoorbellState {}

/// Incoming call is ringing
class DoorbellIncomingCallState extends DoorbellState {
  final DoorbellCall call;

  const DoorbellIncomingCallState(this.call);

  @override
  List<Object?> get props => [call];
}

/// Call is being answered (processing)
class DoorbellAnsweringState extends DoorbellState {
  final DoorbellCall call;

  const DoorbellAnsweringState(this.call);

  @override
  List<Object?> get props => [call];
}

/// Call is active (answered and connected)
class DoorbellActiveCallState extends DoorbellState {
  final DoorbellCall call;
  final String deviceId;

  const DoorbellActiveCallState(this.call, this.deviceId);

  @override
  List<Object?> get props => [call, deviceId];
}

/// Call has ended
class DoorbellCallEndedState extends DoorbellState {
  final String messageId;
  final CallStatus endReason;

  const DoorbellCallEndedState(this.messageId, this.endReason);

  @override
  List<Object?> get props => [messageId, endReason];

  /// Check if call was answered by someone else
  bool get wasAnsweredByOther => endReason == CallStatus.answeredByOther;

  /// Check if call timed out
  bool get wasTimeout => endReason == CallStatus.timeout;

  /// Check if call was declined
  bool get wasDeclined => endReason == CallStatus.declined;

  /// Check if call was hung up normally
  bool get wasHungUp => endReason == CallStatus.hungUp;
}

/// Error state
class DoorbellErrorState extends DoorbellState {
  final String message;

  const DoorbellErrorState(this.message);

  @override
  List<Object?> get props => [message];
}
