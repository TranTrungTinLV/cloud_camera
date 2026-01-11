/// -------------------------------------------------------------------------
/// 📁 File: home_remote_data_source.dart
///
/// ✅ Mục đích:
/// Datasource thao tác với Tuya Home SDK - Version đơn giản
///
/// ✅ Flow tổng thể:
/// - Gọi 2 method iOS native: createHome và getHomeList
/// - Parse kết quả và trả về models tương ứng
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract class HomeRemoteDataSource {
  /// Tạo home mới
  Future<int> createHome({
    required String homeName,
    required String geoName,
    List<String> rooms = const [],
    double latitude = 0.0,
    double longitude = 0.0,
  });

  /// Lấy danh sách homes
  Future<List<TuyaCameraModel>> getHomeList();
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final MethodChannel _channel = const MethodChannel('tuya_home');

  @override
  Future<int> createHome({
    required String homeName,
    required String geoName,
    List<String> rooms = const [],
    double latitude = 0.0,
    double longitude = 0.0,
  }) async {
    try {
      final result = await _channel.invokeMethod<Map<dynamic, dynamic>>("createHome", {
        "homeName": homeName,
        "geoName": geoName,
        "rooms": rooms,
        "latitude": latitude,
        "longitude": longitude,
      });

      if (result == null) throw Exception("Create home returned null");

      final success = result['success'] as bool? ?? false;
      if (!success) throw Exception("Failed to create home");

      final homeId = result['homeId'];
      if (homeId is int) {
        return homeId;
      } else if (homeId is num) {
        return homeId.toInt();
      } else {
        throw Exception("Invalid homeId type: $homeId");
      }
    } catch (e, stack) {
      debugPrintStack(stackTrace: stack);
      rethrow;
    }
  }

  @override
  Future<List<TuyaCameraModel>> getHomeList() async {
    try {
      final result = await _channel.invokeMethod<Map<dynamic, dynamic>>("getHomeList");

      if (result == null) throw Exception("Get home list returned null");

      final success = result['success'] as bool? ?? false;
      if (!success) throw Exception("Failed to get home list");

      final homes = result['homes'] as List<dynamic>? ?? [];
      return homes.map((e) => TuyaCameraModel.fromMap(Map<String, dynamic>.from(e as Map))).toList();
    } catch (e, stack) {
      debugPrintStack(stackTrace: stack);
      rethrow;
    }
  }
}
