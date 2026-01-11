import 'dart:io';

import 'package:camera_app/src/features/camera_settings/domain/entities/wifi_signal_result.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../utils/tuya_data_converter.dart';
import 'tuya_home_datasource.dart';

abstract class TuyaCameraRemoteDataSource {
  /// Lấy thông tin chi tiết thiết bị từ Tuya SDK
  Future<TuyaCameraModel?> getDeviceById(String devId);

  /// Lấy danh sách tất cả thiết bị từ Tuya SDK
  Future<List<TuyaCameraModel>> getAllDevices();

  /// Xóa thiết bị qua Tuya SDK
  Future<bool> deleteDevice(String devId);

  /// Gửi lệnh DP code xuống native
  Future<bool> setDpValue(String deviceId, String dpCode, bool value);

  /// 🆕 Lấy đường dẫn thumbnail từ iOS
  Future<String?> getThumbnailPath(String deviceId);

  /// Cập nhật tên thiết bị camera qua native (method channel)
  Future<bool> updateNameDevice(String deviceId, String newName);

  Future<int?> getMotionSensitivity(String deviceId);
  Future<bool> setMotionSensitivity(String deviceId, int level);
  Future<bool> setDpJsonValue(Map<String, dynamic> dps, String deviceId);
  Future<String?> getDpJsonValue(String deviceId, String dpCode);

  /// Lấy cường độ tín hiệu WiFi của thiết bị
  Future<WifiSignalResult?> getWifiSignalStrength(String deviceId);

  /// Tạo group mới
  Future<Map<String, dynamic>> createGroup({
    required int homeId,
    required String productId,
    required String name,
    required List<String> deviceIds,
  });

  /// Cập nhật group (add/remove devices)
  Future<bool> updateGroup({required int groupId, required List<String> deviceIds});

  //
  Future<Map<String, dynamic>> addOrUpdateGroup({
    required int homeId,
    required String productId,
    required String name,
    required List<String> deviceIds,
  });

  //! BizBundle
  /// Lấy danh sách device có thể grouping BizBundle
  Future<Map<String, dynamic>> fetchDeviceListBiz({required int homeId, required String devId});

  /// Xoá group BizBundle
  Future<bool> dismissGroupBiz({required int homeId, required int groupId});

  /// Tạo mới hoặc update group theo BizBundle
  Future<Map<String, dynamic>> createOrUpdateGroupBiz({
    required int homeId,
    required String devId,
    required List<String> deviceIds,
  });

  /// Update group bằng BizBundle (theo groupId)
  Future<Map<String, dynamic>> updateGroupBiz({
    required int homeId,
    required int groupId,
    required List<String> deviceIds,
  });
}

class TuyaCameraRemoteDataSourceImpl implements TuyaCameraRemoteDataSource {
  static const MethodChannel _channel = MethodChannel('tuya_device_camera');
  static const MethodChannel _tuyaHomde = MethodChannel('tuya_home');

  final TuyaHomeDataSource homeDataSource;

  TuyaCameraRemoteDataSourceImpl({TuyaHomeDataSource? homeDataSource})
    : homeDataSource = homeDataSource ?? TuyaHomeDataSourceImpl();

  @override
  Future<TuyaCameraModel?> getDeviceById(String devId) async {
    final result = await _tuyaHomde.invokeMethod('getDeviceById', {'devId': devId});
    try {
      if (result is Map) {
        // ✅ Log toàn bộ raw data trả về từ native
        // try {
        //   final prettyJson = const JsonEncoder.withIndent('  ').convert(result);
        //   debugPrint("📝 Pretty JSON:\n$prettyJson", wrapWidth: 8000);
        // } catch (_) {}
        Map<String, dynamic> mapString;
        mapString = TuyaDataConverter.safeMapConversion(result);

        // 🆕 Lấy thumbnail path cho device này
        final thumbnailPath = await getThumbnailPath(devId);
        if (thumbnailPath != null) {
          mapString['thumbnailPath'] = thumbnailPath;
        }
        final deviceModel = TuyaCameraModel.fromMap(mapString);
        return deviceModel;
      } else {
        debugPrint("⚠️ Native returned null for devId: $devId");
        return null;
      }
    } on PlatformException catch (e) {
      debugPrint("🔥 PlatformException Tuya result ID $e");
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<TuyaCameraModel>> getAllDevices() async {
    try {
      final result = await _tuyaHomde.invokeMethod('queryHomeList');
      final List<dynamic> homeList = List<dynamic>.from(result);

      final List<TuyaCameraModel> allCameras = [];
      final processedDevIds = <String>{};

      for (final home in homeList) {
        final homeMap = Map<String, dynamic>.from(home as Map);
        final deviceList = homeMap['deviceList'] as List<dynamic>? ?? [];
        final sharedDeviceList = homeMap['sharedDeviceList'] as List<dynamic>? ?? [];

        final allDevices = [...deviceList, ...sharedDeviceList];

        for (final device in allDevices) {
          final cameraMap = Map<String, dynamic>.from(device as Map);
          final deviceId = cameraMap['devId'] as String;

          // Skip nếu devId đã tồn tại
          if (processedDevIds.contains(deviceId)) {
            continue;
          }

          cameraMap['homeId'] = homeMap['homeId'];

          // Get thumbnail path asynchronously
          final thumbnailPath = await getThumbnailPath(deviceId);

          if (thumbnailPath != null) {
            cameraMap['thumbnailPath'] = thumbnailPath;
          }

          allCameras.add(TuyaCameraModel.fromMap(cameraMap));

          // Đánh dấu devId đã được xử lý
          processedDevIds.add(deviceId);
        }
      }

      return allCameras;
    } on PlatformException catch (e) {
      debugPrint('❌ [TuyaCameraRemoteDataSource] Platform error getting all devices: ${e.code} - ${e.message}');
      return [];
    } catch (e) {
      debugPrint('❌ [TuyaCameraRemoteDataSource] Error getting all devices: $e');
      return [];
    }
  }

  @override
  Future<bool> deleteDevice(String devId) async {
    try {
      final result = await _channel.invokeMethod('deleteDevice', {'devId': devId});
      debugPrint("🔍 [TuyaCameraRemoteDataSource] Gọi native method: deleteDevice với devId: $result");
      final success = result as bool? ?? false;

      return success;
    } on PlatformException catch (e) {
      return false;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> setDpValue(String deviceId, String dpCode, bool value) async {
    debugPrint("value là: $value");
    try {
      final result =
          Platform.isIOS
              ? await _channel.invokeMethod('setDpValue', {
                'deviceId': deviceId,
                'dpCode': int.parse(dpCode),
                'value': value,
              })
              : await MethodChannel(
                'tuya_audio_talk_control',
              ).invokeMethod('setDpValue', {'deviceId': deviceId, 'dpCode': dpCode, 'enabled': value});
      return result == true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<String?> getThumbnailPath(String deviceId) async {
    try {
      final result = await _channel.invokeMethod('getThumbnailPath', {'deviceId': deviceId});

      if (result is String && result.isNotEmpty) {
        return result;
      } else {
        return null;
      }
    } on PlatformException catch (e) {
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> updateNameDevice(String deviceId, String newName) async {
    try {
      final result =
          Platform.isIOS
              ? await _channel.invokeMethod('updateNameDevice', {'deviceId': deviceId, 'newName': newName})
              : await MethodChannel(
                'tuya_home',
              ).invokeMethod('updateNameDevice', {'deviceId': deviceId, 'newName': newName});
      return result == true;
    } on PlatformException catch (e) {
      return false;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<int?> getMotionSensitivity(String deviceId) async {
    try {
      final level = await MethodChannel('tuya_audio_talk_control').invokeMethod<int>('getMotionSensitivity', {
        'deviceId': deviceId, // nếu native không cần thì cũng không sao
      });
      debugPrint('[RemoteDataSource] getMotionSensitivity trả về raw: $level');
      final clamped = level?.clamp(0, 2);
      debugPrint('[RemoteDataSource] Sau clamp: $clamped');
      return clamped;
    } catch (e, s) {
      debugPrint('[RemoteDataSource] Lỗi getMotionSensitivity: $e\n$s');
      return null;
    }
  }

  @override
  Future<bool> setMotionSensitivity(String deviceId, int level) async {
    try {
      final ok = await MethodChannel(
        'tuya_audio_talk_control',
      ).invokeMethod<bool>('setMotionSensitivity', {'deviceId': deviceId, 'level': level});
      debugPrint('[RemoteDataSource] setMotionSensitivity result: $ok');
      return ok == true;
    } catch (e, s) {
      debugPrint('[RemoteDataSource] Lỗi setMotionSensitivity: $e\n$s');
      return false;
    }
  }

  @override
  Future<bool> setDpJsonValue(Map<String, dynamic> dps, String deviceId) async {
    try {
      final result = await MethodChannel(
        'tuya_audio_talk_control',
      ).invokeMethod('setDpJsonValue', {'dps': dps, 'deviceId': deviceId});
      return result == true;
    } catch (e) {
      debugPrint('[RemoteDataSource] ❌ setDpJsonValue error: $e');
      return false;
    }
  }

  @override
  Future<String?> getDpJsonValue(String deviceId, String dpCode) async {
    try {
      final result = await MethodChannel(
        'tuya_audio_talk_control',
      ).invokeMethod<String>('getDpJsonValue', {'deviceId': deviceId, 'dpCode': dpCode});
      return result;
    } catch (e) {
      debugPrint('[RemoteDataSource] ❌ $deviceId - $dpCode');
      debugPrint('[RemoteDataSource] ❌ getDpJsonValue error: $e');
      return null;
    }
  }

  @override
  Future<WifiSignalResult?> getWifiSignalStrength(String deviceId) async {
    try {
      final result = await _channel.invokeMethod('getWifiSignalStrength', {'deviceId': deviceId});

      if (result is Map) {
        final map = Map<String, dynamic>.from(result);
        final success = map['success'] == true;
        final signal = (map['signalStrength'] as String?)?.trim();
        final ssid = (map['ssid'] as String?)?.toString();

        if (success) {
          return WifiSignalResult(success: true, signalStrength: signal, ssid: ssid);
        } else {
          return WifiSignalResult(success: false, error: map['error']?.toString(), ssid: ssid);
        }
      }
      return null;
    } catch (e) {
      debugPrint("❌ [RemoteDataSource] getWifiSignalStrength error: $e");
      return null;
    }
  }

  // ================================================== GROUPS ==================================================
  @override
  Future<Map<String, dynamic>> createGroup({
    required int homeId,
    required String productId,
    required String name,
    required List<String> deviceIds,
  }) async {
    try {
      final result = await _channel.invokeMethod("createGroup", {
        "homeId": homeId,
        "productId": productId,
        "name": name,
        "deviceIds": deviceIds,
      });

      if (result == null) {
        throw Exception("Tạo group thất bại: result=null");
      }

      return Map<String, dynamic>.from(result);
    } catch (e) {
      throw Exception("Lỗi khi tạo group: $e");
    }
  }

  @override
  Future<Map<String, dynamic>> addOrUpdateGroup({
    required int homeId,
    required String productId,
    required String name,
    required List<String> deviceIds,
  }) async {
    debugPrint("gọi addOrUpdateGroup với devices: $deviceIds");
    final result = await _tuyaHomde.invokeMethod("addOrUpdateGroup", {
      "homeId": homeId,
      "productId": productId,
      "name": name,
      "deviceIds": deviceIds,
    });
    return Map<String, dynamic>.from(result);
  }

  @override
  Future<bool> updateGroup({required int groupId, required List<String> deviceIds}) async {
    try {
      final result = await _channel.invokeMethod("updateGroup", {"groupId": groupId, "deviceIds": deviceIds});

      return result == true || (result is Map && result["success"] == true);
    } catch (e) {
      throw Exception("Lỗi khi update group: $e");
    }
  }

  // !================================================= BIZ BUNDLE ==================================================
  @override
  Future<Map<String, dynamic>> fetchDeviceListBiz({required int homeId, required String devId}) async {
    try {
      final result = await _tuyaHomde.invokeMethod("fetchDeviceListBiz", {"homeId": homeId, "devId": devId});
      if (result == null) throw Exception("fetchDeviceListBiz trả về null");
      return Map<String, dynamic>.from(result);
    } catch (e) {
      throw Exception("❌ fetchDeviceListBiz error: $e");
    }
  }

  @override
  Future<bool> dismissGroupBiz({required int homeId, required int groupId}) async {
    try {
      final result = await _tuyaHomde.invokeMethod("dismissGroupBiz", {"homeId": homeId, "groupId": groupId});
      return result == true || (result is Map && result["success"] == true);
    } catch (e) {
      throw Exception("❌ dismissGroupBiz error: $e");
    }
  }

  @override
  Future<Map<String, dynamic>> createOrUpdateGroupBiz({
    required int homeId,
    required String devId,
    required List<String> deviceIds,
  }) async {
    debugPrint("gọi createOrUpdateGroupBiz với devices: $deviceIds");
    try {
      final result = await _tuyaHomde.invokeMethod("createOrUpdateGroupBiz", {
        "homeId": homeId,
        "devId": devId,
        "deviceIds": deviceIds,
      });
      if (result == null) throw Exception("createOrUpdateGroupBiz trả về null");
      return Map<String, dynamic>.from(result);
    } catch (e) {
      throw Exception("❌ createOrUpdateGroupBiz error: $e");
    }
  }

  @override
  Future<Map<String, dynamic>> updateGroupBiz({
    required int homeId,
    required int groupId,
    required List<String> deviceIds,
  }) async {
    try {
      final result = await _tuyaHomde.invokeMethod("updateGroupBiz", {
        "homeId": homeId,
        "groupId": groupId,
        "deviceIds": deviceIds,
      });
      if (result == null) throw Exception("updateGroupBiz trả về null");
      return Map<String, dynamic>.from(result);
    } catch (e) {
      throw Exception("❌ updateGroupBiz error: $e");
    }
  }
}
