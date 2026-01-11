import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

class DeviceShareServiceRemoteDataSource {
  static const MethodChannel _channel = MethodChannel("device_share_link_channel");

  static Future<bool> checkLink(String code) async {
    try {
      final result = await _channel.invokeMethod("checkLink", {"code": code});
      return result == true;
    } on PlatformException catch (e) {
      debugPrint("Check link failed: ${e.message}");
      throw Exception("Check link failed: ${e.message}");
    }
  }

  static Future<Map<String, dynamic>> parseLink(String code) async {
    try {
      final result = await _channel.invokeMethod("parseLink", {"code": code});
      return Map<String, dynamic>.from(result);
    } on PlatformException catch (e) {
      throw Exception("Parse link failed: ${e.message}");
    }
  }

  static Future<bool> acceptShare(String code) async {
    try {
      final result = await _channel.invokeMethod("acceptShare", {"code": code});
      return result == true;
    } on PlatformException catch (e) {
      throw Exception("Accept share failed: ${e.message}");
    }
  }

  static Future<List<Map<String, dynamic>>> getShareReceivedUserList() async {
    final result = await _channel.invokeMethod("getShareReceivedUserList");
    if (result == null) return [];

    final list = (result as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();

    // 👇 Log toàn bộ dữ liệu
    debugPrint("🔎 getShareReceivedUserList → count=${list.length}");
    for (var i = 0; i < list.length; i++) {
      debugPrint(
        "Kết quả trả về: "
        "[$i] memberId=${list[i]['memberId']} "
        "homeId=${list[i]['homeId']} "
        "userName=${list[i]['userName']} "
        "remarkName=${list[i]['remarkName']} "
        "mobile=${list[i]['mobile']} "
        "userAccount=${list[i]['userAccount']}",
      );
    }

    return list;
  }

  static Future<Map<String, dynamic>> getSharerInfoDetail(int memberId) async {
    final result = await _channel.invokeMethod("getSharerInfoDetail", {"memberId": memberId});

    // Convert full map từ native
    final map = Map<String, dynamic>.from(result);

    // Nếu có field devices thì convert sang List<Map>
    if (map['devices'] is List) {
      map['devices'] = (map['devices'] as List).map((d) => Map<String, dynamic>.from(d as Map)).toList();
    }

    return map; // 👈 trả nguyên map với tất cả field
  }

  static Future<List<Map<String, dynamic>>> getReceivers(String resId) async {
    debugPrint("gọi getReceivers");
    final result = await _channel.invokeMethod("getReceivers", {
      "resId": resId,
      "resType": Platform.isIOS ? 'device' : 1,
    });
    
    if (result == null) return [];
    return (result as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  static Future<bool> removeReceiver({
    required int memberId,
    required String resId,
    required int resType, // 1 = device, 2 = group
  }) async {
    try {
      final result = await _channel.invokeMethod("removeReceiver", {
        "memberId": memberId,
        "resId": resId,
        "resType": resType,
      });

      debugPrint("removeReceiver → $result");
      return result == true;
    } on PlatformException catch (e) {
      debugPrint("❌ removeReceiver failed: ${e.message}");
      throw Exception("removeReceiver failed: ${e.message}");
    }
  }

  static Future<int> querySharedCount(String resId, int resType) async {
    debugPrint("gọi querySharedCount");
    try {
      final result = await _channel.invokeMethod("querySharedCount", {
        "resId": resId,
        "sharedType": resType, // 👈 dùng đúng resType
      });
      return (result as int?) ?? 0;
    } on PlatformException catch (e) {
      debugPrint("❌ querySharedCount failed: ${e.message}");
      throw Exception("querySharedCount failed: ${e.message}");
    }
  }

  static Future<bool> renameReceivedShareNickName({required int memberId, required String name}) async {
    try {
      final result = await _channel.invokeMethod("renameReceivedShareNickName", {"memberId": memberId, "name": name});
      return result == true;
    } on PlatformException catch (e) {
      debugPrint("❌ renameReceivedShareNickName failed: ${e.message}");
      throw Exception("renameReceivedShareNickName failed: ${e.message}");
    }
  }

  static Future<String> getSharerName({required String resId, required int resType}) async {
    try {
      final result = await _channel.invokeMethod("getSharerName", {"resId": resId, "resType": resType});
      return result as String? ?? "";
    } on PlatformException catch (e) {
      debugPrint("❌ getSharerName failed: ${e.message}");
      throw Exception("getSharerName failed: ${e.message}");
    }
  }

  static Future<bool> isSupportDeviceShare({required String resId, required int resType}) async {
    try {
      final result = await _channel.invokeMethod("isSupportDeviceShare", {"resId": resId, "resType": resType});
      return result == true;
    } on PlatformException catch (e) {
      debugPrint("❌ isSupportDeviceShare failed: ${e.message}");
      return false;
    }
  }
}
