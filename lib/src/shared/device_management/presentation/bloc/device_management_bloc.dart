/// 📁 device_management_bloc.dart
///
/// ✅ Mục đích:
/// BLoC quản lý tất cả device management operations.
/// Thay thế DeviceService để theo đúng Clean Architecture pattern.
/// -------------------------------------------------------------------------
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/use_cases/use_cases.dart' as use_cases;
import 'device_management_event.dart';
import 'device_management_state.dart';

class DeviceManagementBloc extends Bloc<DeviceManagementEvent, DeviceManagementState> {
  final use_cases.AuthenticateDeviceUseCase _authenticateDeviceUseCase;
  final use_cases.EstablishP2PConnectionUseCase _establishP2PConnectionUseCase;
  final use_cases.AddDeviceToAccountUseCase _addDeviceToAccountUseCase;
  // final use_cases.GetDeviceListUseCase _getDeviceListUseCase;
  final use_cases.CheckDeviceOwnershipUseCase _checkDeviceOwnershipUseCase;
  final use_cases.SendDeviceInfoUseCase _sendDeviceInfoUseCase;
  final use_cases.GetContactsStateUseCase _getContactsStateUseCase;

  DeviceManagementBloc({
    required use_cases.AuthenticateDeviceUseCase authenticateDeviceUseCase,
    required use_cases.EstablishP2PConnectionUseCase establishP2PConnectionUseCase,
    required use_cases.AddDeviceToAccountUseCase addDeviceToAccountUseCase,
    // required use_cases.GetDeviceListUseCase getDeviceListUseCase,
    required use_cases.CheckDeviceOwnershipUseCase checkDeviceOwnershipUseCase,
    required use_cases.SendDeviceInfoUseCase sendDeviceInfoUseCase,
    required use_cases.GetContactsStateUseCase getContactsStateUseCase,
  }) : _authenticateDeviceUseCase = authenticateDeviceUseCase,
       _establishP2PConnectionUseCase = establishP2PConnectionUseCase,
       _addDeviceToAccountUseCase = addDeviceToAccountUseCase,
       //  _getDeviceListUseCase = getDeviceListUseCase,
       _checkDeviceOwnershipUseCase = checkDeviceOwnershipUseCase,
       _sendDeviceInfoUseCase = sendDeviceInfoUseCase,
       _getContactsStateUseCase = getContactsStateUseCase,
       super(const DeviceManagementInitial()) {
    // Đăng ký event handlers
    on<AuthenticateDeviceEvent>(_onAuthenticateDevice);
    on<EstablishP2PConnectionEvent>(_onEstablishP2PConnection);
    // on<GetDeviceListEvent>(_onGetDeviceList);
    on<CheckDeviceOwnershipEvent>(_onCheckDeviceOwnership);
    on<AddDeviceToAccountEvent>(_onAddDeviceToAccount);
    on<SendDeviceInfoEvent>(_onSendDeviceInfo);
    on<GetContactsStateEvent>(_onGetContactsState);
    on<ResetDeviceManagementEvent>(_onResetDeviceManagement);
  }

  /// Xử lý event xác thực thiết bị
  Future<void> _onAuthenticateDevice(AuthenticateDeviceEvent event, Emitter<DeviceManagementState> emit) async {
    try {
      debugPrint('Authenticating device: ${event.deviceId}');

      emit(const DeviceManagementLoading(operation: 'device_authenticating'));

      final result = await _authenticateDeviceUseCase(deviceId: event.deviceId, sessionId: event.sessionId);

      if (result.isSuccess) {
        debugPrint('Authentication success');
        emit(DeviceAuthenticationSuccess(authResult: result));
      } else {
        debugPrint('Authentication failed: ${result.message}');
        emit(DeviceManagementError(errorMessage: result.message, operation: 'authenticate'));
      }
    } catch (e) {
      debugPrint('Exception during authentication: $e');
      emit(DeviceManagementError(errorMessage: 'device_auth_error', operation: 'authenticate'));
    }
  }

  Future<void> _onEstablishP2PConnection(EstablishP2PConnectionEvent event, Emitter<DeviceManagementState> emit) async {
    try {
      debugPrint('Establishing P2P: ${event.deviceId}');

      emit(const DeviceManagementLoading(operation: 'device_p2p_connecting'));

      final success = await _establishP2PConnectionUseCase(
        deviceId: event.deviceId,
        ipAddress: event.ipAddress,
        port: event.port,
      );

      if (success) {
        debugPrint('P2P success');
        emit(P2PConnectionSuccess(deviceId: event.deviceId, ipAddress: event.ipAddress, port: event.port));
      } else {
        debugPrint('P2P failed');
        emit(const DeviceManagementError(errorMessage: 'device_p2p_failed', operation: 'p2p_connection'));
      }
    } catch (e) {
      debugPrint('Exception during P2P: $e');
      emit(DeviceManagementError(errorMessage: 'device_p2p_error', operation: 'p2p_connection'));
    }
  }

  // /// Xử lý event lấy danh sách thiết bị
  // Future<void> _onGetDeviceList(GetDeviceListEvent event, Emitter<DeviceManagementState> emit) async {
  //   try {
  //     debugPrint('📱 [DeviceManagementBloc] Lấy danh sách thiết bị');

  //     emit(const DeviceManagementLoading(operation: 'Đang lấy danh sách thiết bị...'));

  //     final devices = await _getDeviceListUseCase(sessionToken: event.sessionToken);

  //     debugPrint('✅ [DeviceManagementBloc] Lấy được ${devices.length} thiết bị');
  //     emit(DeviceListSuccess(devices: devices));
  //   } catch (e) {
  //     debugPrint('❌ [DeviceManagementBloc] Exception lấy device list: $e');
  //     emit(DeviceManagementError(errorMessage: 'Lỗi lấy danh sách thiết bị: $e', operation: 'get_device_list'));
  //   }
  // }

  Future<void> _onCheckDeviceOwnership(CheckDeviceOwnershipEvent event, Emitter<DeviceManagementState> emit) async {
    try {
      debugPrint('Checking ownership: ${event.deviceId}');

      emit(const DeviceManagementLoading(operation: 'device_checking_ownership'));

      final isOwner = await _checkDeviceOwnershipUseCase(sessionToken: event.sessionToken, deviceId: event.deviceId);

      debugPrint('Ownership check: $isOwner');
      emit(DeviceOwnershipCheckSuccess(deviceId: event.deviceId, isOwner: isOwner));
    } catch (e) {
      debugPrint('Exception checking ownership: $e');
      emit(DeviceManagementError(errorMessage: 'device_ownership_error', operation: 'check_ownership'));
    }
  }

  Future<void> _onAddDeviceToAccount(AddDeviceToAccountEvent event, Emitter<DeviceManagementState> emit) async {
    try {
      debugPrint('Adding device: ${event.deviceId}');

      emit(const DeviceManagementLoading(operation: 'device_adding_to_account'));

      final success = await _addDeviceToAccountUseCase(
        sessionToken: event.sessionToken,
        deviceId: event.deviceId,
        deviceAlias: event.deviceAlias,
      );

      if (success) {
        debugPrint('Add device success');
        emit(AddDeviceSuccess(deviceId: event.deviceId, deviceAlias: event.deviceAlias));
      } else {
        debugPrint('Add device failed');
        emit(const DeviceManagementError(errorMessage: 'device_add_failed', operation: 'add_device'));
      }
    } catch (e) {
      emit(DeviceManagementError(errorMessage: 'device_add_error'));
    }
  }

  Future<void> _onSendDeviceInfo(SendDeviceInfoEvent event, Emitter<DeviceManagementState> emit) async {
    try {
      debugPrint('Sending device info: ${event.deviceId}');

      emit(const DeviceManagementLoading(operation: 'device_sending_info'));

      final result = await _sendDeviceInfoUseCase(
        sessionToken: event.sessionToken,
        deviceId: event.deviceId,
        deviceInfo: event.deviceInfo,
      );

      debugPrint('Send device info completed');
      emit(SendDeviceInfoSuccess(result: result));
    } catch (e) {
      debugPrint('Exception sending device info: $e');
      emit(DeviceManagementError(errorMessage: 'device_send_info_error', operation: 'send_device_info'));
    }
  }

  Future<void> _onGetContactsState(GetContactsStateEvent event, Emitter<DeviceManagementState> emit) async {
    try {
      debugPrint('Getting contacts state');

      emit(const DeviceManagementLoading(operation: 'device_getting_contacts'));

      final contactsState = await _getContactsStateUseCase(sessionToken: event.sessionToken);

      debugPrint('Get contacts state success');
      emit(ContactsStateSuccess(contactsState: contactsState));
    } catch (e) {
      debugPrint('Exception getting contacts: $e');
      emit(DeviceManagementError(errorMessage: 'device_contacts_error', operation: 'get_contacts'));
    }
  }

  Future<void> _onResetDeviceManagement(ResetDeviceManagementEvent event, Emitter<DeviceManagementState> emit) async {
    debugPrint('Reset to initial state');
    emit(const DeviceManagementInitial());
  }
}
