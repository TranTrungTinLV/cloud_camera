/// -------------------------------------------------------------------------
/// 📁 device_addition_flow_bloc.dart
///
/// ✅ Mục đích:
/// BLoC quản lý trạng thái và logic cho luồng thêm thiết bị.
/// Xử lý các events và emit states tương ứng theo workflow.
/// -------------------------------------------------------------------------
library;

import 'dart:async';

import 'package:camera_app/src/features/add_device_camera/domain/usecases/create_home_management_usecase.dart';
import 'package:camera_app/src/features/add_device_camera/domain/usecases/get_token_homeID_usecase.dart';
import 'package:camera_app/src/features/add_device_camera/domain/usecases/start_config_wifi_device_usecase.dart';
import 'package:camera_app/src/features/add_device_camera/domain/usecases/start_qr_code_paring.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/usecases/device_addition_flow_use_case.dart';
import 'device_addition_flow_event.dart';
import 'device_addition_flow_state.dart';

class DeviceAdditionFlowBloc extends Bloc<DeviceAdditionFlowEvent, DeviceAdditionFlowState> {
  StreamSubscription<String>? _subscription;
  final DeviceAdditionFlowUseCase _deviceAdditionFlowUseCase;
  final CreateHomeManagementUsecase createHomeManagementUsecase;
  final GetTokenHomeIdUseCase getTokenHomeidUsecase;
  final StartConfigWifiDeviceUsecase startConfigWifiDeviceUsecase;
  final StartQrCodePairingUseCase startQrCodePairingUseCase;
  // Stream subscription để lắng nghe luồng
  // final ListenForPairingUseCase listenUseCase;
  // Lưu trữ parameters để retry
  String? lastSsid;
  String? lastPassword;
  String? pendingQrUrl;

  DeviceAdditionFlowBloc(
    this.createHomeManagementUsecase,
    this.startConfigWifiDeviceUsecase,
    this.startQrCodePairingUseCase,
    // this.listenUseCase,
    this.getTokenHomeidUsecase, {
    DeviceAdditionFlowUseCase? deviceAdditionFlowUseCase,
  }) : _deviceAdditionFlowUseCase = deviceAdditionFlowUseCase ?? DeviceAdditionFlowUseCase(),
       super(const DeviceAdditionFlowInitial()) {
    // Đăng ký event handlers

    on<CreateHomeManagementEvent>(_onCreateManagemented);
    on<GetTokened>(_onGetTokened);
    on<OnlyGetTokened>(_onOnlyGetTokened);
    on<ConfigWifiDeviced>(_onStartConfigWifi);
    on<ListenForPairingEvent>(_onListen);
    on<_PairingInternalSuccess>(_onSuccess);
    on<_PairingInternalFailure>(_onFailure);
    on<ScanQRPared>(_onStartParingQRDevice);
    // on<ScanQRPared>(_onOnlyGetTokened);
  }

  // ! createManagement
  Future<void> _onCreateManagemented(CreateHomeManagementEvent event, Emitter<DeviceAdditionFlowState> emit) async {
    emit(CreatedHomeManagementLoading());

    try {
      final homeId = await createHomeManagementUsecase(event.lat, event.lon, event.geoName);
      emit(CreatedHomeManagementSuccess(message: 'home_create_success', homeId: homeId));

      add(GetTokened(homeId));
      add(FetchDeviceListEvent(homeId));
      if (event.qrUrl != null && event.qrUrl!.isNotEmpty) {
        debugPrint("QR URL passed: ${event.qrUrl}");

        final subscription = EventChannel('tuya_device_pairing_event').receiveBroadcastStream().listen((eventMap) {
          if (eventMap is Map && eventMap['event'] == 'home_added' && eventMap['homeId'] == homeId) {
            debugPrint("Received home_added from SDK with homeId=$homeId");
            add(ScanQRPared(url: event.qrUrl!, homeId: homeId));
          }
        });

        Future.delayed(const Duration(seconds: 3), () {
          subscription.cancel();
          debugPrint("Timeout waiting for home_added, proceeding with pairing");
          add(ScanQRPared(url: event.qrUrl!, homeId: homeId));
        });
      } else {
        debugPrint("QR URL is null or empty, not calling ScanQRPared");
      }
    } catch (e, stack) {
      debugPrint("Error creating Home: $e");
      debugPrint("Stacktrace: $stack");
      emit(CreatedHomeManagementFailure(message: 'home_create_failed'));
    }
  }

  Future<String> _onOnlyGetTokened(OnlyGetTokened event, Emitter<DeviceAdditionFlowState> emit) async {
    emit(GetTokenLoading());
    try {
      final token = await getTokenHomeidUsecase(event.homeId);
      emit(GetTokenSuccess(message: 'token_get_success', token: token));
      return token;
    } catch (e) {
      debugPrint("Error getting token: $e");
      emit(GetTokenFailure(message: 'token_get_failed'));
      rethrow;
    }
  }

  Future<String> _onGetTokened(GetTokened event, Emitter<DeviceAdditionFlowState> emit) async {
    emit(GetTokenLoading());
    try {
      final token = await getTokenHomeidUsecase(event.homeId);
      emit(GetTokenSuccess(message: 'token_get_success', token: token));
      emit(ReadyForPairComboDevice(homeId: event.homeId, token: token));
      add(ConfigWifiDeviced(lastSsid, lastPassword, token, 120));
      return token;
    } catch (e) {
      debugPrint("Error getting token: $e");
      emit(GetTokenFailure(message: 'token_get_failed'));
      rethrow;
    }
  }

  Future<void> _onStartConfigWifi(ConfigWifiDeviced event, Emitter<DeviceAdditionFlowState> emit) async {
    emit(ConfigureWifiDeviceLoading());

    try {
      final base64 = await startConfigWifiDeviceUsecase(event.ssid, event.password, event.token, event.timeout);
      emit(ConfigureWifiDeviceSuccess(message: "wifi_config_success", base64Qr: base64));
      emit(PairingListening());
    } catch (e) {
      debugPrint("Error configuring WiFi: $e");
      emit(ConfigureWifiDeviceFailure(message: "wifi_config_failed"));
    }
  }

  Future<void> _onStartParingQRDevice(ScanQRPared event, Emitter<DeviceAdditionFlowState> emit) async {
    emit(PairingScanQRListening());
    debugPrint("Pairing with QR: ${event.url}, homeId: ${event.homeId}");
    try {
      await startQrCodePairingUseCase.call(event.url, event.homeId);
    } catch (e) {
      debugPrint("Error scanning QR and starting pairing: $e");
      emit(PairingScanQRFailure("qr_pairing_failed"));
    }
  }

  // !
  void _onListen(ListenForPairingEvent event, Emitter<DeviceAdditionFlowState> emit) {
    emit(PairingListening());

    // _subscription = listenUseCase().listen(
    //   (devId) async {
    //     debugPrint("🎯 BLoC received devId from stream: $devId");
    //     await Future.delayed(const Duration(milliseconds: 500));
    //     add(_PairingInternalSuccess(devId));
    //   },
    //   onError: (error) {
    //     debugPrint("❌ Error in pairing stream: $error");
    //     add(_PairingInternalFailure(error.toString()));
    //   },
    // );
  }

  void _onSuccess(_PairingInternalSuccess event, Emitter<DeviceAdditionFlowState> emit) {
    emit(PairingSuccess(event.devId));
  }

  void _onFailure(_PairingInternalFailure event, Emitter<DeviceAdditionFlowState> emit) {
    emit(PairingFailure(event.message));
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}

class _PairingInternalSuccess extends DeviceAdditionFlowEvent {
  final String devId;
  const _PairingInternalSuccess(this.devId);
}

class _PairingInternalFailure extends DeviceAdditionFlowEvent {
  final String message;
  const _PairingInternalFailure(this.message);
}
