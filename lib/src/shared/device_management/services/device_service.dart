/// -------------------------------------------------------------------------
/// 📁 device_service.dart
///
/// ✅ Mục đích:
/// Service chia sẻ cho việc giao tiếp với thiết bị camera qua P2P connection.
/// Chứa các hàm chung được sử dụng bởi nhiều features khác nhau.
///
/// ✅ Chức năng:
/// - getContactsState: Thiết lập kết nối P2P với thiết bị
/// - sendDeviceInfo: Lấy thông tin cơ bản của thiết bị
/// - authV1: Thực hiện xác thực V1 với thiết bị
/// - authV2: Thực hiện xác thực V2 với thiết bị
/// - checkStatus: Kiểm tra trạng thái kết nối P2P
/// -------------------------------------------------------------------------
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

/// Service chia sẻ cho việc giao tiếp với thiết bị camera
class DeviceService {
  static final DeviceService _instance = DeviceService._internal();
  factory DeviceService() => _instance;
  DeviceService._internal();

  /// Thiết lập kết nối P2P với thiết bị bằng DID
  ///
  /// Tham số:
  /// - [did]: Device ID đã nhận được từ UDP response
  ///
  /// Trả về:
  /// - [bool]: true nếu kết nối thành công, false nếu thất bại
  Future<bool> getContactsState(String did) async {
    try {
      debugPrint('DeviceService: Thiết lập kết nối P2P với DID: $did');

      // TODO: Implement thực tế khi có SDK
      // Gọi API kết nối P2P với thiết bị
      await Future.delayed(const Duration(seconds: 2));

      // Fake data - trả về success
      debugPrint('DeviceService: Kết nối P2P thành công với DID: $did');
      return true;
    } catch (e) {
      debugPrint('DeviceService: Lỗi kết nối P2P: ${e.toString()}');
      return false;
    }
  }

  /// Kiểm tra trạng thái kết nối P2P với thiết bị
  ///
  /// Tham số:
  /// - [did]: Device ID cần kiểm tra
  ///
  /// Trả về:
  /// - [bool]: true nếu kết nối đang hoạt động, false nếu không
  Future<bool> checkStatus(String did) async {
    try {
      debugPrint('DeviceService: Kiểm tra trạng thái kết nối với DID: $did');

      // TODO: Implement thực tế khi có SDK
      await Future.delayed(const Duration(milliseconds: 500));

      // Fake data - trả về kết nối OK
      debugPrint('DeviceService: Trạng thái kết nối với DID $did: OK');
      return true;
    } catch (e) {
      debugPrint('DeviceService: Lỗi kiểm tra trạng thái: ${e.toString()}');
      return false;
    }
  }

  /// Lấy thông tin cơ bản của thiết bị
  ///
  /// Tham số:
  /// - [did]: Device ID của thiết bị
  ///
  /// Trả về:
  /// - [Map<String, dynamic>]: Thông tin thiết bị bao gồm model, version, capabilities...
  Future<Map<String, dynamic>> sendDeviceInfo(String did) async {
    try {
      debugPrint('DeviceService: Lấy thông tin thiết bị với DID: $did');

      // TODO: Implement thực tế khi có SDK
      await Future.delayed(const Duration(seconds: 1));

      // Fake data - thông tin thiết bị mẫu
      final deviceInfo = {
        'devId': did,
        'model': 'Camera-V2-Pro',
        'version': '2.1.5',
        'capabilities': ['ptz', 'motion_detection', 'night_vision'],
        'channels': 1,
        'resolution': '1920x1080',
        'manufacturer': 'TechCorp',
        'serial_number': 'TC${did.substring(0, 8)}',
      };

      debugPrint('DeviceService: Thông tin thiết bị: $deviceInfo');
      return deviceInfo;
    } catch (e) {
      debugPrint('DeviceService: Lỗi lấy thông tin thiết bị: ${e.toString()}');
      rethrow;
    }
  }

  /// Thực hiện xác thực V1 với thiết bị
  ///
  /// Tham số:
  /// - [did]: Device ID của thiết bị
  /// - [username]: Tên đăng nhập (thường là 'admin')
  /// - [password]: Mật khẩu thiết bị
  ///
  /// Trả về:
  /// - [Map<String, dynamic>]: Kết quả xác thực V1 bao gồm status, autoBind, deviceShared...
  Future<Map<String, dynamic>> authV1(String did, String username, String password) async {
    try {
      debugPrint('DeviceService: Thực hiện xác thực V1 với DID: $did, Username: $username');

      // TODO: Implement thực tế khi có SDK
      await Future.delayed(const Duration(seconds: 2));

      // Fake data - kết quả xác thực V1
      final authResult = {
        'status': 'success',
        'did': did,
        'autoBind': true,
        'deviceShared': false,
        'hasOwner': false,
        'sessionToken': 'auth_v1_token_${DateTime.now().millisecondsSinceEpoch}',
        'timestamp': DateTime.now().toIso8601String(),
      };

      debugPrint('DeviceService: Xác thực V1 thành công: $authResult');
      return authResult;
    } catch (e) {
      debugPrint('DeviceService: Lỗi xác thực V1: ${e.toString()}');
      rethrow;
    }
  }

  /// Thực hiện xác thực V2 với thiết bị
  ///
  /// Tham số:
  /// - [did]: Device ID của thiết bị
  /// - [username]: Tên đăng nhập
  /// - [password]: Mật khẩu thiết bị
  /// - [secretString]: Chuỗi secret từ danh sách thiết bị hoặc binding process
  /// - [isOwner]: Có phải là chủ sở hữu hay không
  ///
  /// Trả về:
  /// - [Map<String, dynamic>]: Kết quả xác thực V2 cuối cùng
  Future<Map<String, dynamic>> authV2({
    required String did,
    required String username,
    required String password,
    required String secretString,
    required bool isOwner,
  }) async {
    try {
      debugPrint('DeviceService: Thực hiện xác thực V2 với DID: $did');
      debugPrint('DeviceService: SecretString: $secretString, IsOwner: $isOwner');

      // TODO: Implement thực tế khi có SDK
      await Future.delayed(const Duration(seconds: 2));

      // Fake data - kết quả xác thực V2 thành công
      final authResult = {
        'status': 'success',
        'did': did,
        'isOwner': isOwner,
        'accessLevel': isOwner ? 'full' : 'limited',
        'sessionToken': 'auth_v2_token_${DateTime.now().millisecondsSinceEpoch}',
        'validUntil': DateTime.now().add(const Duration(hours: 24)).toIso8601String(),
        'permissions': isOwner ? ['view', 'control', 'settings', 'share'] : ['view', 'control'],
      };

      debugPrint('DeviceService: Xác thực V2 thành công: $authResult');
      return authResult;
    } catch (e) {
      debugPrint('DeviceService: Lỗi xác thực V2: ${e.toString()}');
      rethrow;
    }
  }

  /// Lấy danh sách thiết bị từ server (safe/get-device-list)
  ///
  /// Tham số:
  /// - [userToken]: Token xác thực người dùng
  ///
  /// Trả về:
  /// - [List<Map<String, dynamic>>]: Danh sách thiết bị của người dùng
  Future<List<Map<String, dynamic>>> getDeviceList(String userToken) async {
    try {
      debugPrint('DeviceService: Lấy danh sách thiết bị từ server');

      // TODO: Implement thực tế khi có SDK
      await Future.delayed(const Duration(seconds: 1));

      // Fake data - danh sách thiết bị mẫu
      final deviceList = [
        {
          'did': 'DEVICE_001',
          'alias': 'Camera phòng khách',
          'encrypt': 'encrypt_key_001',
          'attr1': 'attr1_value_001',
          'status': 'online',
          'addedDate': DateTime.now().subtract(const Duration(days: 5)).toIso8601String(),
        },
        {
          'did': 'DEVICE_002',
          'alias': 'Camera ban công',
          'encrypt': 'encrypt_key_002',
          'attr1': 'attr1_value_002',
          'status': 'offline',
          'addedDate': DateTime.now().subtract(const Duration(days: 12)).toIso8601String(),
        },
      ];

      debugPrint('DeviceService: Danh sách thiết bị: ${deviceList.length} thiết bị');
      return deviceList;
    } catch (e) {
      debugPrint('DeviceService: Lỗi lấy danh sách thiết bị: ${e.toString()}');
      rethrow;
    }
  }

  /// Kiểm tra trạng thái chủ sở hữu thiết bị (safe/get-device-host-status)
  ///
  /// Tham số:
  /// - [did]: Device ID cần kiểm tra
  ///
  /// Trả về:
  /// - [Map<String, dynamic>]: Thông tin về chủ sở hữu thiết bị
  Future<Map<String, dynamic>> getDeviceHostStatus(String did) async {
    try {
      debugPrint('DeviceService: Kiểm tra trạng thái chủ sở hữu cho DID: $did');

      // TODO: Implement thực tế khi có SDK
      await Future.delayed(const Duration(milliseconds: 800));

      // Fake data - thiết bị chưa có chủ sở hữu
      final hostStatus = {
        'did': did,
        'hasOwner': false,
        'ownerInfo': null,
        'canAddToAccount': true,
        'bindingStatus': 'available',
      };

      debugPrint('DeviceService: Trạng thái chủ sở hữu: $hostStatus');
      return hostStatus;
    } catch (e) {
      debugPrint('DeviceService: Lỗi kiểm tra trạng thái chủ sở hữu: ${e.toString()}');
      rethrow;
    }
  }

  /// Thêm thiết bị vào danh sách của người dùng (safe/add-device)
  ///
  /// Tham số:
  /// - [did]: Device ID
  /// - [serialNumber]: Số serial thiết bị
  /// - [alias]: Tên gọi cho thiết bị
  /// - [userToken]: Token xác thực người dùng
  ///
  /// Trả về:
  /// - [bool]: true nếu thêm thành công
  Future<bool> addDeviceToUserAccount({
    required String did,
    required String serialNumber,
    required String alias,
    required String userToken,
  }) async {
    try {
      debugPrint('->> DeviceService: Thêm thiết bị vào tài khoản');
      debugPrint('->> DeviceService: DID: $did, SN: $serialNumber, Alias: $alias');

      // TODO: Implement thực tế khi có SDK
      await Future.delayed(const Duration(seconds: 2));

      debugPrint('DeviceService: Thêm thiết bị thành công với alias: $alias');
      return true;
    } catch (e) {
      debugPrint('DeviceService: Lỗi thêm thiết bị}');
      rethrow;
    }
  }
}
