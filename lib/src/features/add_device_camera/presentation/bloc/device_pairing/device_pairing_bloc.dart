import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/device_pairing_entity.dart';
import '../../../domain/usecases/listen_pairing_result_usecase.dart';
import '../../../domain/usecases/process_qr_data_usecase.dart';
import '../../../domain/usecases/start_device_pairing_usecase.dart';
import '../../../domain/usecases/stop_device_pairing_usecase.dart';
import 'device_pairing_event.dart';
import 'device_pairing_state.dart';

/// Bloc quản lý state cho device pairing
class DevicePairingBloc extends Bloc<DevicePairingEvent, DevicePairingState> {
  final ProcessQrDataUseCase processQrDataUseCase;
  final StartDevicePairingUseCase startDevicePairingUseCase;
  final ListenPairingResultUseCase listenPairingResultUseCase;
  final StopDevicePairingUseCase stopDevicePairingUseCase;

  StreamSubscription? _pairingSubscription;
  Timer? _timeoutTimer;
  bool _isSuccess = false;

  DevicePairingBloc({
    required this.processQrDataUseCase,
    required this.startDevicePairingUseCase,
    required this.listenPairingResultUseCase,
    required this.stopDevicePairingUseCase,
  }) : super(const DevicePairingInitial()) {
    on<ProcessQrDataEvent>(_onProcessQrData);
    on<StartPairingEvent>(_onStartPairing);
    on<StopPairingEvent>(_onStopPairing);
    on<PairingTimeoutEvent>(_onPairingTimeout);
    // Thêm internal events
    on<_InternalPairingSuccessEvent>(_onInternalPairingSuccess);
    on<_InternalPairingFailureEvent>(_onInternalPairingFailure);
  }

  /// Xử lý event ProcessQrDataEvent
  Future<void> _onProcessQrData(ProcessQrDataEvent event, Emitter<DevicePairingState> emit) async {
    try {
      emit(const ProcessingQrData());

      final qrConfig = processQrDataUseCase(event.rawQrData);

      if (!qrConfig.isValid) {
        emit(const QrDataProcessError(errorMessage: 'pairing_qr_invalid'));
        return;
      }

      emit(QrDataProcessed(qrConfig: qrConfig));
      add(const StartPairingEvent());
    } catch (e) {
      debugPrint('Error processing QR data: $e');
      emit(QrDataProcessError(errorMessage: 'pairing_qr_process_error'));
    }
  }

  Future<void> _onStartPairing(StartPairingEvent event, Emitter<DevicePairingState> emit) async {
    final currentState = state;
    if (currentState is! QrDataProcessed) {
      emit(const DevicePairingFailure(errorMessage: 'pairing_no_qr_data'));
      return;
    }

    try {
      final qrConfig = currentState.qrConfig;
      _isSuccess = false;
      emit(
        DevicePairingInProgress(
          qrConfig: qrConfig,
          status: PairingStatus.waiting,
          statusMessage: 'pairing_waiting_device',
        ),
      );
      _listenPairingResult(qrConfig);
      final success = await startDevicePairingUseCase(qrConfig, timeout: event.timeout);
      if (emit.isDone) {
        debugPrint('Emit done after start pairing');
        return;
      }
      if (!success) {
        emit(DevicePairingFailure(errorMessage: 'pairing_init_failed', qrConfig: qrConfig));
        return;
      }
      _setupTimeoutTimer(event.timeout);
    } catch (e) {
      debugPrint('Error starting pairing: $e');
      emit(DevicePairingFailure(errorMessage: 'pairing_start_error', qrConfig: currentState.qrConfig));
    }
  }

  /// Lắng nghe kết quả pairing từ native
  void _listenPairingResult(var qrConfig) {
    _pairingSubscription = listenPairingResultUseCase().listen(
      (pairingResult) {
        if (pairingResult.status == PairingStatus.success && !_isSuccess) {
          debugPrint('Pairing success, sending internal event');
          add(
            _InternalPairingSuccessEvent(
              pairingResult.deviceId,
              deviceName: pairingResult.deviceName,
              iconUrl: pairingResult.iconUrl ?? '',
            ),
          );
        } else if (pairingResult.status == PairingStatus.failed && !_isSuccess) {
          debugPrint('Pairing failed, sending internal failure event');
          add(_InternalPairingFailureEvent(pairingResult.errorMessage ?? 'pairing_connect_failed', qrConfig));
        }
      },
      onError: (error) {
        if (!_isSuccess) {
          debugPrint('Pairing error: $error');
          add(_InternalPairingFailureEvent('pairing_error', qrConfig));
        }
      },
    );
  }

  Future<void> _onInternalPairingSuccess(_InternalPairingSuccessEvent event, Emitter<DevicePairingState> emit) async {
    if (!_isSuccess && !emit.isDone) {
      _isSuccess = true;
      _cancelTimeoutTimer();
      emit(DevicePairingSuccess(deviceId: event.deviceId, deviceName: event.deviceName, iconUrl: event.iconUrl));
      debugPrint('Emitted pairing success');
    }
  }

  /// Xử lý internal failure event
  Future<void> _onInternalPairingFailure(_InternalPairingFailureEvent event, Emitter<DevicePairingState> emit) async {
    if (!_isSuccess && !emit.isDone) {
      _cancelTimeoutTimer();
      emit(DevicePairingFailure(errorMessage: event.errorMessage, qrConfig: event.qrConfig));
    }
  }

  /// Setup timer cho timeout
  void _setupTimeoutTimer(int timeoutSeconds) {
    _timeoutTimer = Timer(Duration(seconds: timeoutSeconds), () {
      add(const PairingTimeoutEvent());
    });
  }

  /// Xử lý event StopPairingEvent
  Future<void> _onStopPairing(StopPairingEvent event, Emitter<DevicePairingState> emit) async {
    try {
      await stopDevicePairingUseCase();

      _cancelTimeoutTimer();
      _isSuccess = false; // Reset success state
      debugPrint('🛑 Stopped pairing process');
    } catch (e) {
      debugPrint('❌ Error stopping pairing: $e');
    }
  }

  Future<void> _onPairingTimeout(PairingTimeoutEvent event, Emitter<DevicePairingState> emit) async {
    final currentState = state;
    if (currentState is DevicePairingInProgress) {
      if (_isSuccess || emit.isDone) {
        debugPrint('Bloc already emitted success or done, skipping timeout');
        return;
      }

      _cancelTimeoutTimer();
      debugPrint('Pairing timeout - emitting failure');

      if (!emit.isDone && !_isSuccess) {
        emit(DevicePairingFailure(errorMessage: 'pairing_timeout', qrConfig: currentState.qrConfig));
      }

      try {
        await stopDevicePairingUseCase();
      } catch (e) {
        debugPrint('Error stopping pairing on timeout: $e');
      }
    }
  }

  /// Cancel timeout timer
  void _cancelTimeoutTimer() {
    _timeoutTimer?.cancel();
    _timeoutTimer = null;
  }

  @override
  Future<void> close() {
    _cancelTimeoutTimer();
    _pairingSubscription?.cancel();
    return super.close();
  }
}

/// Internal events để xử lý kết quả pairing
class _InternalPairingSuccessEvent extends DevicePairingEvent {
  final String deviceId;
  final String deviceName;
  final String iconUrl;
  const _InternalPairingSuccessEvent(this.deviceId, {this.deviceName = '', this.iconUrl = ''});

  @override
  List<Object?> get props => [deviceId, deviceName, iconUrl];
}

class _InternalPairingFailureEvent extends DevicePairingEvent {
  final String errorMessage;
  final dynamic qrConfig;
  const _InternalPairingFailureEvent(this.errorMessage, this.qrConfig);

  @override
  List<Object?> get props => [errorMessage, qrConfig];
}
