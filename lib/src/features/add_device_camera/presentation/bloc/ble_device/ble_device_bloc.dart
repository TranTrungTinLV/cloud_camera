import 'dart:async';

import 'package:camera_app/src/features/add_device_camera/data/datasources/ble_device_datasource.dart';
import 'package:camera_app/src/features/add_device_camera/domain/entities/ble_device.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'ble_device_event.dart';
import 'ble_device_state.dart';

/// Bloc quản lý thiết bị BLE
/// Hỗ trợ đầy đủ các tính năng theo Tuya SDK:
/// - Scan devices
/// - Get device info từ cloud
/// - Combo pairing (BLE + WiFi)
/// - Pure BLE pairing
/// - Connection management
class BleDeviceBloc extends Bloc<BleDeviceEvent, BleDeviceState> {
  final BleDeviceDataSource _dataSource;

  StreamSubscription? _scanSub;
  StreamSubscription? _pairingResultSub;
  bool _pairingInProgress = false;

  // Lưu trữ danh sách thiết bị đã scan
  final List<BleDevice> _scannedDevices = [];

  BleDeviceBloc({
    required BleDeviceDataSource dataSource,
    Stream<Map<String, dynamic>>? pairingResultStream,
  }) : _dataSource = dataSource, super(BleDeviceInitial()) {
    // Register event handlers
    on<StartScanBleDevices>(_onStartScan);
    on<StopScanBleDevices>(_onStopScan);
    on<ConnectToBleDevice>(_onConnectDevice);
    on<ConnectPureBleDevice>(_onConnectPureBleDevice);
    on<BleDeviceDiscovered>(_onDevicesDiscovered);
    on<BleDevicePairingResult>(_onPairingResult);
    on<GetDeviceInfoEvent>(_onGetDeviceInfo);
    on<ConnectOfflineDeviceEvent>(_onConnectOfflineDevice);
    on<DisconnectDeviceEvent>(_onDisconnectDevice);
    on<CheckDeviceOnlineEvent>(_onCheckDeviceOnline);

    // Listen pairing result từ native
    if (pairingResultStream != null) {
      _pairingResultSub = pairingResultStream.listen((result) {
        add(BleDevicePairingResult(result));
      });
    }
  }

  // ========== SCANNING ==========

  Future<void> _onStartScan(StartScanBleDevices event, Emitter<BleDeviceState> emit) async {
    _scannedDevices.clear();
    emit(BleDeviceScanning());

    try {
      await for (final device in _dataSource.scanDevices(timeout: event.timeout)) {
        if (emit.isDone) return;

        // Thêm device vào list nếu chưa có
        final existingIndex = _scannedDevices.indexWhere((d) => d.uuid == device.uuid);
        if (existingIndex >= 0) {
          _scannedDevices[existingIndex] = device;
        } else {
          _scannedDevices.add(device);
        }

        _emitScanIfIdle(emit, List.from(_scannedDevices));
      }
    } catch (e) {
      if (emit.isDone) return;
      emit(BleDeviceScanFailure(e.toString()));
    }
  }

  void _emitScanIfIdle(Emitter<BleDeviceState> emit, List<BleDevice> devices) {
    // Ưu tiên: Connecting/ConnectSuccess/Failure > Scan
    final s = state;
    final highPriority = s is BleDeviceConnecting ||
                         s is BleDeviceConnectSuccess ||
                         s is BleDeviceConnectFailure ||
                         s is BleDeviceReconnecting;
    if (_pairingInProgress || highPriority) return;
    emit(BleDeviceScanSuccess(devices));
  }

  Future<void> _onStopScan(StopScanBleDevices event, Emitter<BleDeviceState> emit) async {
    await _dataSource.stopScan();
    await _scanSub?.cancel();
    emit(BleDeviceInitial());
  }

  Future<void> _onDevicesDiscovered(BleDeviceDiscovered event, Emitter<BleDeviceState> emit) async {
    emit(BleDeviceScanSuccess(event.devices));
  }

  // ========== GET DEVICE INFO ==========

  Future<void> _onGetDeviceInfo(GetDeviceInfoEvent event, Emitter<BleDeviceState> emit) async {
    try {
      final info = await _dataSource.getDeviceInfo(
        productId: event.device.productId,
        uuid: event.device.uuid,
        mac: event.device.mac,
      );

      // Cập nhật device với thông tin mới
      final updatedDevice = event.device.copyWith(
        name: info['name'] as String?,
        iconUrl: info['icon'] as String?,
      );

      // Cập nhật trong list đã scan
      final index = _scannedDevices.indexWhere((d) => d.uuid == event.device.uuid);
      if (index >= 0) {
        _scannedDevices[index] = updatedDevice;
      }

      emit(BleDeviceInfoLoaded(updatedDevice));
    } catch (e) {
      debugPrint('Failed to get device info: $e');
      // Không emit error, chỉ log - UI vẫn hiển thị device với thông tin cơ bản
    }
  }

  // ========== COMBO PAIRING (BLE + WiFi) ==========

  Future<void> _onConnectDevice(ConnectToBleDevice event, Emitter<BleDeviceState> emit) async {
    _pairingInProgress = true;
    emit(BleDeviceConnecting(event.device));

    try {
      await _dataSource.connectDevice(event.params);
      // Kết quả sẽ nhận qua pairingResultStream
    } catch (e) {
      _pairingInProgress = false;
      emit(BleDeviceConnectFailure(e.toString()));
    }
  }

  // ========== PURE BLE PAIRING ==========

  Future<void> _onConnectPureBleDevice(ConnectPureBleDevice event, Emitter<BleDeviceState> emit) async {
    _pairingInProgress = true;
    emit(BleDeviceConnecting(event.device));

    try {
      await _dataSource.connectPureBleDevice(
        uuid: event.device.uuid,
        productId: event.device.productId,
        address: event.device.address,
        deviceType: event.device.deviceType,
        flag: event.device.flag,
        homeId: event.homeId,
        timeout: event.timeout,
      );
      // Kết quả sẽ nhận qua pairingResultStream
    } catch (e) {
      _pairingInProgress = false;
      emit(BleDeviceConnectFailure(e.toString()));
    }
  }

  // ========== PAIRING RESULT ==========

  Future<void> _onPairingResult(BleDevicePairingResult e, Emitter<BleDeviceState> emit) async {
    _pairingInProgress = false;

    final success = e.result['success'] == true;
    if (success) {
      emit(BleDeviceConnectSuccess(e.result));
    } else {
      final errorCode = e.result['errorCode'] as int?;
      final errorMessage = e.result['errorMessage'] as String? ?? 'ble_connect_failed';
      final errorDetail = e.result['errorDetail'] as String?;

      emit(BleDeviceConnectFailure(
        errorMessage,
        errorCode: errorCode,
        errorDetail: errorDetail,
      ));

      // Sau khi emit failure, quay lại hiển thị danh sách thiết bị đã scan
      // để user có thể thử lại hoặc chọn thiết bị khác
      await Future.delayed(const Duration(milliseconds: 100));
      if (_scannedDevices.isNotEmpty) {
        emit(BleDeviceScanSuccess(List.from(_scannedDevices)));
      }
    }
  }

  // ========== CONNECTION MANAGEMENT ==========

  Future<void> _onConnectOfflineDevice(ConnectOfflineDeviceEvent event, Emitter<BleDeviceState> emit) async {
    emit(BleDeviceReconnecting(event.devId));

    try {
      final success = await _dataSource.connectBleDevice(
        devId: event.devId,
        timeout: event.timeout,
        forceConnect: event.forceConnect,
      );

      if (success) {
        emit(BleDeviceReconnectSuccess(event.devId));
      } else {
        emit(BleDeviceReconnectFailure(event.devId, 'Failed to connect'));
      }
    } catch (e) {
      emit(BleDeviceReconnectFailure(event.devId, e.toString()));
    }
  }

  Future<void> _onDisconnectDevice(DisconnectDeviceEvent event, Emitter<BleDeviceState> emit) async {
    try {
      await _dataSource.disconnectBleDevice(event.devId);
    } catch (e) {
      debugPrint('Failed to disconnect device: $e');
    }
  }

  Future<void> _onCheckDeviceOnline(CheckDeviceOnlineEvent event, Emitter<BleDeviceState> emit) async {
    try {
      final isBleLocal = await _dataSource.isBleLocalOnline(event.devId);
      final isCloud = await _dataSource.isDeviceOnline(event.devId);

      emit(BleDeviceOnlineStatus(
        devId: event.devId,
        isBleLocalOnline: isBleLocal,
        isCloudOnline: isCloud,
      ));
    } catch (e) {
      debugPrint('Failed to check device online status: $e');
    }
  }

  @override
  Future<void> close() {
    _scanSub?.cancel();
    _pairingResultSub?.cancel();
    return super.close();
  }
}
