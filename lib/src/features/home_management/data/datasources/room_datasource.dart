import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/home_entity.dart';
import '../../domain/entities/room_entity.dart';
import '../models/home_model.dart';
import '../models/room_model.dart';

class RoomDatasource {
  final MethodChannel channel;
  RoomDatasource(this.channel);

  Future<(HomeEntity?, List<RoomEntity>)> getHomeAndRoomList() async {
    try {
      final result = await channel.invokeMethod('getRoomCurrentHome');
      final data = result['data'] as Map?;
      final home = data?['home'] as Map?;
      final rooms = data?['rooms'] as List? ?? [];
      final homeEntity = home != null ? HomeModel.fromJson(Map<String, dynamic>.from(home)).toEntity() : null;
      final roomEntities =
          rooms.map((e) => RoomModel.fromJson(Map<String, dynamic>.from(e as Map)).toEntity()).toList();
      return (homeEntity, roomEntities);
    } on PlatformException catch (e) {
      debugPrint('⚠️ getRoomCurrentHome failed: $e');
      // Trả về fallback thay vì throw -> tránh UI đỏ
      return (null, <RoomEntity>[]);
    }
  }

  Future<RoomEntity?> addRoomToCurrentHome(String roomName) async {
    final result = await channel.invokeMethod('addRoomToCurrentHome', {'roomName': roomName});
    debugPrint("📥 addRoom result: $result");
    if (result['success'] == true && result['room'] != null) {
      return RoomModel.fromJson(Map<String, dynamic>.from(result['room'])).toEntity();
    }
    return null;
  }

  Future<void> removeRoomFromHome(int roomId) async {
    final result = await channel.invokeMethod('removeRoomFromHome', {'roomId': roomId});
    if (result['success'] != true) {
      throw Exception(result['error'] ?? 'Failed to remove room');
    }
  }

  /// Lấy danh sách thiết bị trong phòng và chưa thuộc phòng (gọi native)
  Future<(List<TuyaCameraEntity>, List<TuyaCameraEntity>)> getDevicesOfRoom(int homeId, int roomId) async {
    final result = await channel.invokeMethod('getDevicesOfRoom', {'homeId': homeId, 'roomId': roomId});
    if (result['success'] == true) {
      final inRoom =
          (result['devicesInRoom'] as List).map((e) => TuyaCameraModel.fromMap(Map<String, dynamic>.from(e))).toList();
      final notInRoom =
          (result['devicesNotInRoom'] as List)
              .map((e) => TuyaCameraModel.fromMap(Map<String, dynamic>.from(e)))
              .toList();

      return (inRoom, notInRoom);
    }
    throw Exception(result['error'] ?? 'Lỗi lấy danh sách thiết bị phòng');
  }

  /// Thêm thiết bị vào phòng
  Future<void> addDeviceToRoom(int roomId, String devId, String homeId) async {
    final result = await channel.invokeMethod('addDeviceToRoom', {'roomId': roomId, 'devId': devId, 'homeId': homeId});
    if (result['success'] == true) {
      return;
    } else {
      throw Exception(result['error'] ?? 'Failed to add device to room');
    }
  }

  /// Xoá thiết bị khỏi phòng
  Future<void> removeDeviceFromRoom(int roomId, String devId, String homeId) async {
    final result = await channel.invokeMethod('removeDeviceFromRoom', {
      'roomId': roomId,
      'devId': devId,
      'homeId': homeId,
    });
    if (result['success'] == true) {
      return;
    } else {
      throw Exception(result['error'] ?? 'Failed to remove device from room');
    }
  }

  /// Cập nhật tên phòng
  Future<void> updateRoomName(int roomId, String homeId, String newRoomName) async {
    final result = await channel.invokeMethod('updateRoomName', {
      'roomId': roomId,
      'homeId': homeId,
      'roomName': newRoomName,
    });
    if (result['success'] == true) {
      // Cập nhật thành công, có thể trả về thông tin phòng mới nếu cần
      return;
    } else {
      throw Exception(result['error'] ?? 'Failed to update room name');
    }
  }
}
