/// -------------------------------------------------------------------------
/// 📁 device_addition_flow_use_case.dart
///
/// ✅ Mục đích:
/// Use case chính để quản lý toàn bộ luồng thêm thiết bị.
/// Bao gồm các bước: QR generation, UDP listening, P2P connection,
/// authentication, device verification và adding to account.
/// -------------------------------------------------------------------------
library;

import 'dart:async';
import 'dart:io';

import 'package:camera_app/src/shared/device_management/services/device_service.dart';
import 'package:flutter/foundation.dart';

import '../entities/device_addition_flow_entity.dart';
import '../entities/udp_response_entity.dart';
import 'generate_qr_config_use_case.dart';

class DeviceAdditionFlowUseCase {
  final DeviceService _deviceService;
  final GenerateQrConfigUseCase _generateQrConfigUseCase;

  // Stream controllers để theo dõi luồng
  final StreamController<DeviceAdditionFlowEntity> _flowController =
      StreamController<DeviceAdditionFlowEntity>.broadcast();

  // UDP Socket để lắng nghe broadcast
  RawDatagramSocket? _udpSocket;

  // Timer để timeout
  Timer? _timeoutTimer;

  DeviceAdditionFlowUseCase({
    DeviceService? deviceService,
    GenerateQrConfigUseCase? generateQrConfigUseCase,
  }) : _deviceService = deviceService ?? DeviceService(),
       _generateQrConfigUseCase = generateQrConfigUseCase ?? GenerateQrConfigUseCase();

  /// Stream để theo dõi trạng thái luồng thêm thiết bị
  Stream<DeviceAdditionFlowEntity> get flowStream => _flowController.stream;

  /// Bắt đầu luồng thêm thiết bị
  ///
  /// [ssid] - Tên WiFi
  /// [password] - Mật khẩu WiFi
  /// [deviceAlias] - Tên thiết bị do người dùng đặt
  /// [timeoutSeconds] - Thời gian timeout cho toàn bộ luồng (mặc định 300s)
  Future<void> startDeviceAdditionFlow({
    required String ssid,
    required String password,
    required String deviceAlias,
    int timeoutSeconds = 300,
  }) async {
    try {
      debugPrint('🚀 [Device Addition] Bắt đầu luồng thêm thiết bị');

      // Khởi tạo trạng thái ban đầu
      var flowState = DeviceAdditionFlowEntity(
        currentStep: DeviceAdditionStep.qrGeneration,
        startTime: DateTime.now(),
        deviceAlias: deviceAlias,
      );
      _flowController.add(flowState);

      // Thiết lập timeout cho toàn bộ luồng
      _timeoutTimer = Timer(Duration(seconds: timeoutSeconds), () {
        _handleError('Hết thời gian chờ cho luồng thêm thiết bị');
      });

      // Bước 1: Tạo QR configuration
      await _generateQrConfig(ssid, password);

    } catch (e) {
      _handleError('Lỗi khi bắt đầu luồng: $e');
    }
  }

  /// Bước 1: Tạo cấu hình QR
  Future<void> _generateQrConfig(String ssid, String password) async {
    try {
      debugPrint('📱 [Device Addition] Bước 1: Tạo QR configuration');

      final qrConfig = await _generateQrConfigUseCase.call(
        ssid: ssid,
        password: password,
      );

      final flowState = DeviceAdditionFlowEntity(
        currentStep: DeviceAdditionStep.waitingForDeviceScan,
        qrConfig: qrConfig.qrContent,
        authKey: qrConfig.key,
        startTime: DateTime.now(),
      );
      _flowController.add(flowState);

      // Chuyển sang bước lắng nghe UDP
      await _startUdpListener();

    } catch (e) {
      _handleError('Lỗi khi tạo QR config: $e');
    }
  }

  /// Bước 2: Lắng nghe UDP broadcast từ thiết bị
  Future<void> _startUdpListener() async {
    try {
      debugPrint('📡 [Device Addition] Bước 2: Lắng nghe UDP broadcast');

      _flowController.add(DeviceAdditionFlowEntity(
        currentStep: DeviceAdditionStep.listeningForUdpBroadcast,
        startTime: DateTime.now(),
      ));

      // Mở UDP socket để lắng nghe
      _udpSocket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 12345);
      _udpSocket!.listen((RawSocketEvent event) {
        if (event == RawSocketEvent.read) {
          final datagram = _udpSocket!.receive();
          if (datagram != null) {
            _handleUdpMessage(datagram);
          }
        }
      });

      // Giả lập nhận được UDP message sau 3 giây
      Timer(const Duration(seconds: 3), () {
        _simulateUdpResponse();
      });

    } catch (e) {
      _handleError('Lỗi khi lắng nghe UDP: $e');
    }
  }

  /// Xử lý UDP message nhận được
  void _handleUdpMessage(Datagram datagram) {
    try {
      final message = String.fromCharCodes(datagram.data);
      debugPrint('📡 [Device Addition] Nhận UDP message: $message');

      // Parse UDP response
      final udpResponse = _parseUdpResponse(message);

      _flowController.add(DeviceAdditionFlowEntity(
        currentStep: DeviceAdditionStep.establishingP2pConnection,
        deviceId: udpResponse.did,
        deviceName: udpResponse.deviceName,
        deviceIpAddress: udpResponse.ipAddress,
        devicePort: udpResponse.port,
        startTime: DateTime.now(),
      ));

      // Chuyển sang bước thiết lập P2P connection
      _establishP2pConnection(udpResponse);

    } catch (e) {
      _handleError('Lỗi khi xử lý UDP message: $e');
    }
  }

  /// Giả lập UDP response (vì chưa có thiết bị thật)
  void _simulateUdpResponse() {
    debugPrint('🎭 [Device Addition] Giả lập UDP response');

    final udpResponse = UdpResponseEntity(
      sessionId: 'SESSION_${DateTime.now().millisecondsSinceEpoch}',
      deviceId: 'CAM_${DateTime.now().millisecondsSinceEpoch}',
      did: 'CAM_${DateTime.now().millisecondsSinceEpoch}',
      deviceName: 'Smart Camera 001',
      ipAddress: '192.168.1.150',
      port: 8080,
      timestamp: DateTime.now(),
      isSuccess: true,
      message: 'Fake UDP response for testing',
    );

    _flowController.add(DeviceAdditionFlowEntity(
      currentStep: DeviceAdditionStep.establishingP2pConnection,
      deviceId: udpResponse.did,
      deviceName: udpResponse.deviceName,
      deviceIpAddress: udpResponse.ipAddress,
      devicePort: udpResponse.port,
      startTime: DateTime.now(),
    ));

    _establishP2pConnection(udpResponse);
  }

  /// Parse UDP response message
  UdpResponseEntity _parseUdpResponse(String message) {
    // Format: DID=xxx&NAME=xxx&IP=xxx&PORT=xxx
    final parts = message.split('&');
    String? did, deviceName, ipAddress;
    int? port;

    for (final part in parts) {
      final keyValue = part.split('=');
      if (keyValue.length == 2) {
        switch (keyValue[0]) {
          case 'DID':
            did = keyValue[1];
            break;
          case 'NAME':
            deviceName = keyValue[1];
            break;
          case 'IP':
            ipAddress = keyValue[1];
            break;
          case 'PORT':
            port = int.tryParse(keyValue[1]);
            break;
        }
      }
    }

    return UdpResponseEntity(
      sessionId: 'SESSION_${DateTime.now().millisecondsSinceEpoch}',
      deviceId: did ?? 'UNKNOWN',
      did: did ?? 'UNKNOWN',
      deviceName: deviceName ?? 'Unknown Device',
      ipAddress: ipAddress ?? '192.168.1.1',
      port: port ?? 8080,
      timestamp: DateTime.now(),
      isSuccess: true,
      message: 'UDP response parsed successfully',
    );
  }

  /// Bước 3: Thiết lập kết nối P2P
  Future<void> _establishP2pConnection(UdpResponseEntity udpResponse) async {
    try {
      debugPrint('🔗 [Device Addition] Bước 3: Thiết lập P2P connection');

      final contactsResult = await _deviceService.getContactsState(
        udpResponse.did,
      );

      if (contactsResult) {
        debugPrint('✅ [Device Addition] P2P connection thành công');
        await _performAuthenticationV1(udpResponse);
      } else {
        _handleError('Không thể thiết lập P2P connection');
      }

    } catch (e) {
      _handleError('Lỗi khi thiết lập P2P: $e');
    }
  }

  /// Bước 4: Thực hiện authentication V1
  Future<void> _performAuthenticationV1(UdpResponseEntity udpResponse) async {
    try {
      debugPrint('🔐 [Device Addition] Bước 4: Authentication V1');

      _flowController.add(DeviceAdditionFlowEntity(
        currentStep: DeviceAdditionStep.authenticationV1,
        deviceId: udpResponse.did,
        deviceName: udpResponse.deviceName,
        deviceIpAddress: udpResponse.ipAddress,
        devicePort: udpResponse.port,
        startTime: DateTime.now(),
      ));

      final authV1Result = await _deviceService.authV1(
        udpResponse.did,
        'admin', // username mặc định
        '', // password trống
      );

      if (authV1Result['status'] == 'success') {
        debugPrint('✅ [Device Addition] Auth V1 thành công');

        // Kiểm tra xem có cần Auth V2 không
        final needAuthV2 = authV1Result['needAuthV2'] ?? false;
        if (needAuthV2) {
          await _performAuthenticationV2(udpResponse);
        } else {
          await _checkDeviceOwnership(udpResponse);
        }
      } else {
        _handleError('Authentication V1 thất bại');
      }

    } catch (e) {
      _handleError('Lỗi trong Auth V1: $e');
    }
  }

  /// Bước 5: Thực hiện authentication V2 (nếu cần)
  Future<void> _performAuthenticationV2(UdpResponseEntity udpResponse) async {
    try {
      debugPrint('🔐 [Device Addition] Bước 5: Authentication V2');

      _flowController.add(DeviceAdditionFlowEntity(
        currentStep: DeviceAdditionStep.authenticationV2,
        deviceId: udpResponse.did,
        deviceName: udpResponse.deviceName,
        deviceIpAddress: udpResponse.ipAddress,
        devicePort: udpResponse.port,
        startTime: DateTime.now(),
      ));

      // Tạo secret string ngẫu nhiên
      final secretString = 'SECRET_${DateTime.now().millisecondsSinceEpoch}';

      final authV2Result = await _deviceService.authV2(
        did: udpResponse.did,
        username: 'admin',
        password: '',
        secretString: secretString,
        isOwner: true,
      );

      if (authV2Result['status'] == 'success') {
        debugPrint('✅ [Device Addition] Auth V2 thành công');
        await _checkDeviceOwnership(udpResponse);
      } else {
        _handleError('Authentication V2 thất bại');
      }

    } catch (e) {
      _handleError('Lỗi trong Auth V2: $e');
    }
  }

  /// Bước 6: Kiểm tra quyền sở hữu thiết bị
  Future<void> _checkDeviceOwnership(UdpResponseEntity udpResponse) async {
    try {
      debugPrint('👤 [Device Addition] Bước 6: Kiểm tra quyền sở hữu');

      _flowController.add(DeviceAdditionFlowEntity(
        currentStep: DeviceAdditionStep.checkingDeviceOwnership,
        deviceId: udpResponse.did,
        deviceName: udpResponse.deviceName,
        deviceIpAddress: udpResponse.ipAddress,
        devicePort: udpResponse.port,
        startTime: DateTime.now(),
      ));

      // Lấy danh sách thiết bị từ server
      await _deviceService.getDeviceList('fake_user_token');

      // Kiểm tra trạng thái host của thiết bị
      final hostStatusResult = await _deviceService.getDeviceHostStatus(udpResponse.did);

      final isOwned = hostStatusResult['hasOwner'] ?? false;
      final canBindUnbind = hostStatusResult['canAddToAccount'] ?? false;

      if (isOwned) {
        _handleError('Thiết bị đã thuộc sở hữu của người dùng khác');
        return;
      }

      // Chuyển sang bước thêm vào tài khoản
      await _addDeviceToAccount(udpResponse, canBindUnbind);

    } catch (e) {
      _handleError('Lỗi khi kiểm tra ownership: $e');
    }
  }

  /// Bước 7: Thêm thiết bị vào tài khoản
  Future<void> _addDeviceToAccount(UdpResponseEntity udpResponse, bool canBindUnbind) async {
    try {
      debugPrint('➕ [Device Addition] Bước 7: Thêm thiết bị vào tài khoản');

      _flowController.add(DeviceAdditionFlowEntity(
        currentStep: DeviceAdditionStep.addingToUserAccount,
        deviceId: udpResponse.did,
        deviceName: udpResponse.deviceName,
        deviceIpAddress: udpResponse.ipAddress,
        devicePort: udpResponse.port,
        canBindUnbind: canBindUnbind,
        startTime: DateTime.now(),
      ));

      final addResult = await _deviceService.addDeviceToUserAccount(
        did: udpResponse.did,
        serialNumber: 'SN_${udpResponse.did.substring(0, 8)}',
        alias: 'Camera Device', // alias mặc định
        userToken: 'fake_user_token',
      );

      if (addResult) {
        debugPrint('✅ [Device Addition] Hoàn thành luồng thêm thiết bị');

        _flowController.add(DeviceAdditionFlowEntity(
          currentStep: DeviceAdditionStep.completed,
          deviceId: udpResponse.did,
          deviceName: udpResponse.deviceName,
          deviceIpAddress: udpResponse.ipAddress,
          devicePort: udpResponse.port,
          canBindUnbind: canBindUnbind,
          startTime: DateTime.now(),
        ));

        _cleanup();
      } else {
        _handleError('Không thể thêm thiết bị vào tài khoản');
      }

    } catch (e) {
      _handleError('Lỗi khi thêm thiết bị: $e');
    }
  }

  /// Xử lý lỗi
  void _handleError(String errorMessage) {
    debugPrint('❌ [Device Addition] $errorMessage');

    _flowController.add(DeviceAdditionFlowEntity(
      currentStep: DeviceAdditionStep.error,
      errorMessage: errorMessage,
      startTime: DateTime.now(),
    ));

    _cleanup();
  }

  /// Dọn dẹp resources
  void _cleanup() {
    _timeoutTimer?.cancel();
    _udpSocket?.close();
  }

  /// Hủy luồng
  void dispose() {
    _cleanup();
    _flowController.close();
  }
}
