import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/datasources/doorbell_remote_datasource.dart';
import '../../data/models/doorbell_call_model.dart';
import '../../domain/entities/doorbell_call.dart';
import 'doorbell_event.dart';
import 'doorbell_state.dart';

/// BLoC for managing doorbell call state
class DoorbellBloc extends Bloc<DoorbellEvent, DoorbellState> {
  final DoorbellRemoteDataSource _dataSource;
  StreamSubscription<DoorbellEventModel>? _eventSubscription;
  DoorbellCall? _currentCall;

  DoorbellBloc({DoorbellRemoteDataSource? dataSource})
      : _dataSource = dataSource ?? DoorbellRemoteDataSource(),
        super(DoorbellIdleState()) {
    on<StartListeningEvent>(_onStartListening);
    on<StopListeningEvent>(_onStopListening);
    on<CallReceivedEvent>(_onCallReceived);
    on<AnswerCallEvent>(_onAnswerCall);
    on<RefuseCallEvent>(_onRefuseCall);
    on<HangupCallEvent>(_onHangupCall);
    on<CallAnsweredEvent>(_onCallAnswered);
    on<CallEndedEvent>(_onCallEnded);
    on<CallAnsweredByOtherEvent>(_onCallAnsweredByOther);
    on<GenerateCallFromPushEvent>(_onGenerateFromPush);
    on<ResetDoorbellEvent>(_onReset);
  }

  /// Current active call if any
  DoorbellCall? get currentCall => _currentCall;

  /// Start listening for doorbell events
  Future<void> _onStartListening(
    StartListeningEvent event,
    Emitter<DoorbellState> emit,
  ) async {
    debugPrint('🔔 DoorbellBloc: Starting to listen for calls');

    final success = await _dataSource.registerListener();
    if (!success) {
      emit(const DoorbellErrorState('Failed to register doorbell listener'));
      return;
    }

    // Subscribe to event stream
    _eventSubscription?.cancel();
    _eventSubscription = _dataSource.eventStream.listen(
      _handleNativeEvent,
      onError: (error) {
        debugPrint('❌ DoorbellBloc: Event stream error: $error');
      },
    );

    emit(DoorbellListeningState());
  }

  /// Stop listening for doorbell events
  Future<void> _onStopListening(
    StopListeningEvent event,
    Emitter<DoorbellState> emit,
  ) async {
    debugPrint('🔔 DoorbellBloc: Stopping listener');

    await _eventSubscription?.cancel();
    _eventSubscription = null;
    await _dataSource.unregisterListener();
    _currentCall = null;

    emit(DoorbellIdleState());
  }

  /// Handle incoming call
  void _onCallReceived(
    CallReceivedEvent event,
    Emitter<DoorbellState> emit,
  ) {
    debugPrint('🔔 DoorbellBloc: Call received: ${event.call.messageId}');
    _currentCall = event.call;
    emit(DoorbellIncomingCallState(event.call));
  }

  /// Answer a call
  Future<void> _onAnswerCall(
    AnswerCallEvent event,
    Emitter<DoorbellState> emit,
  ) async {
    debugPrint('🔔 DoorbellBloc: Answering call: ${event.messageId}');

    if (_currentCall != null) {
      emit(DoorbellAnsweringState(_currentCall!));
    }

    final result = await _dataSource.answerCall(event.messageId);

    if (result.success && result.deviceId != null) {
      _currentCall = _currentCall?.copyWith(status: CallStatus.answered);
      add(CallAnsweredEvent(event.messageId, deviceId: result.deviceId));
    } else {
      emit(DoorbellErrorState(result.error ?? 'Failed to answer call'));
    }
  }

  /// Refuse a call
  Future<void> _onRefuseCall(
    RefuseCallEvent event,
    Emitter<DoorbellState> emit,
  ) async {
    debugPrint('🔔 DoorbellBloc: Refusing call: ${event.messageId}');

    final success = await _dataSource.refuseCall(event.messageId);

    if (success) {
      _currentCall = null;
      emit(DoorbellCallEndedState(event.messageId, CallStatus.declined));

      // Return to listening state after short delay
      await Future.delayed(const Duration(seconds: 1));
      emit(DoorbellListeningState());
    } else {
      emit(const DoorbellErrorState('Failed to refuse call'));
    }
  }

  /// Hang up a call
  Future<void> _onHangupCall(
    HangupCallEvent event,
    Emitter<DoorbellState> emit,
  ) async {
    debugPrint('🔔 DoorbellBloc: Hanging up call: ${event.messageId}');

    final success = await _dataSource.hangupCall(event.messageId);

    if (success) {
      _currentCall = null;
      emit(DoorbellCallEndedState(event.messageId, CallStatus.hungUp));

      // Return to listening state after short delay
      await Future.delayed(const Duration(seconds: 1));
      emit(DoorbellListeningState());
    } else {
      emit(const DoorbellErrorState('Failed to hang up call'));
    }
  }

  /// Handle call answered confirmation
  void _onCallAnswered(
    CallAnsweredEvent event,
    Emitter<DoorbellState> emit,
  ) {
    debugPrint('🔔 DoorbellBloc: Call answered confirmed: ${event.messageId}');

    if (_currentCall != null && event.deviceId != null) {
      emit(DoorbellActiveCallState(_currentCall!, event.deviceId!));
    }
  }

  /// Handle call ended
  void _onCallEnded(
    CallEndedEvent event,
    Emitter<DoorbellState> emit,
  ) {
    debugPrint('🔔 DoorbellBloc: Call ended: ${event.messageId}, reason: ${event.endReason}');
    _currentCall = null;
    emit(DoorbellCallEndedState(event.messageId, event.endReason));
  }

  /// Handle call answered by other user
  void _onCallAnsweredByOther(
    CallAnsweredByOtherEvent event,
    Emitter<DoorbellState> emit,
  ) {
    debugPrint('🔔 DoorbellBloc: Call answered by other: ${event.messageId}');
    _currentCall = null;
    emit(DoorbellCallEndedState(event.messageId, CallStatus.answeredByOther));
  }

  /// Generate call from push notification
  Future<void> _onGenerateFromPush(
    GenerateCallFromPushEvent event,
    Emitter<DoorbellState> emit,
  ) async {
    debugPrint('🔔 DoorbellBloc: Generating call from push: ${event.messageId}');

    final success = await _dataSource.generateFromPush(
      deviceId: event.deviceId,
      messageType: event.messageType,
      messageId: event.messageId,
      startTime: event.startTime,
      cid: event.cid,
    );

    if (!success) {
      emit(const DoorbellErrorState('Failed to process push notification'));
    }
    // If successful, we'll receive callReceived event from native
  }

  /// Reset to idle state
  void _onReset(ResetDoorbellEvent event, Emitter<DoorbellState> emit) {
    _currentCall = null;
    emit(DoorbellIdleState());
  }

  /// Handle events from native EventChannel
  void _handleNativeEvent(DoorbellEventModel event) {
    debugPrint('🔔 DoorbellBloc: Native event: ${event.eventType}');

    switch (event.eventType) {
      case DoorbellEventType.callReceived:
        final call = event.callModel;
        if (call != null) {
          add(CallReceivedEvent(call.toEntity()));
        }
        break;

      case DoorbellEventType.callAnswered:
        final messageId = event.messageId;
        if (messageId != null) {
          add(CallAnsweredEvent(messageId, deviceId: event.data['deviceId'] as String?));
        }
        break;

      case DoorbellEventType.callRefused:
        final messageId = event.messageId;
        if (messageId != null) {
          add(CallEndedEvent(messageId, CallStatus.declined));
        }
        break;

      case DoorbellEventType.callHungUp:
        final messageId = event.messageId;
        if (messageId != null) {
          add(CallEndedEvent(messageId, CallStatus.hungUp));
        }
        break;

      case DoorbellEventType.callCanceled:
        final messageId = event.messageId;
        if (messageId != null) {
          final status = event.isTimeout ? CallStatus.timeout : CallStatus.canceled;
          add(CallEndedEvent(messageId, status));
        }
        break;

      case DoorbellEventType.callAnsweredByOther:
        final messageId = event.messageId;
        if (messageId != null) {
          add(CallAnsweredByOtherEvent(messageId));
        }
        break;
    }
  }

  @override
  Future<void> close() {
    _eventSubscription?.cancel();
    return super.close();
  }
}
