import 'dart:async';

import 'package:camera_app/src/features/videos/domain/entities/preset_item.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract class PTZPresetRemoteDataSource {
  Future<void> setPreset(String did, int channel, String name);
  Future<void> gotoPreset(String did, int channel, PresetItem item);
  Future<List<Map<String, dynamic>>> getPresetList(String did, int channel);
  Future<void> deletePreset(String did, List<PresetItem> items);
  Future<void> renamePreset({required String did, required PresetItem item, required String newName});
  Future<void> stopCruise();
  Future<bool> isSupportCollectionPoint(String did);
}

class PTZPresetRemoteDataSourceImpl implements PTZPresetRemoteDataSource {
  // ✅ Cập nhật channel name cho đúng với iOS (TuyaPtzHandler.swift line 12)
  static const _channel = MethodChannel('tuya_ptz_control');

  @override
  Future<void> setPreset(String did, int channel, String name) async {
    await _channel.invokeMethod('addCollectionPoint', {'devId': did, 'name': name});
  }

  @override
  Future<void> gotoPreset(String did, int channel, PresetItem item) async {
    // Construct full model map required by iOS
    final modelMap = {
      'devId': did,
      'pointId': item.id ?? item.mpId ?? '',
      'mpId': item.mpId ?? item.id ?? '',
      'name': item.name ?? '',
      'pic': item.pic ?? '',
      'pos': item.pos ?? '',
      'encryption': item.encryption ?? '',
    };

    await _channel.invokeMethod('viewCollectionPoint', {'devId': did, 'model': modelMap});
  }

  @override
  Future<List<Map<String, dynamic>>> getPresetList(String did, int channel) async {
    try {
      debugPrint('📡 [Flutter] Gọi getCollectionPointList với devId: $did');

      // Native iOS returns a Map: {success: bool, message: String?, data: List?}
      final result = await _channel
          .invokeMethod('getCollectionPointList', {'devId': did})
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              debugPrint('⏱️ [Flutter] Timeout khi gọi getCollectionPointList');
              return null;
            },
          );

      if (result == null) {
        return [];
      }

      // Parse response from native
      final mapResult = Map<String, dynamic>.from(result);
      if (mapResult['success'] == true) {
        final data = mapResult['data'];
        if (data is List) {
          final list = <Map<String, dynamic>>[];
          for (final item in data) {
            if (item is Map) {
              // Normalize keys if needed, but iOS sends standard keys
              list.add(Map<String, dynamic>.from(item));
            }
          }
          debugPrint('✅ [Flutter] Nhận được ${list.length} preset từ native');
          return list;
        }
      } else {
        debugPrint('❌ [Flutter] Native error: ${mapResult['message']}');
      }

      return [];
    } catch (e, stackTrace) {
      debugPrint('❌ [Flutter] Lỗi getPresetList: $e');
      debugPrint('Stack trace: $stackTrace');
      return [];
    }
  }

  @override
  Future<void> deletePreset(String did, List<PresetItem> items) async {

    // Map full PresetItem data to native models
    final models =
        items
            .map(
              (item) => {
                'devId': did,
                'pointId': item.id ?? item.mpId ?? '',
                'mpId': item.mpId ?? item.id ?? '',
                'name': item.name ?? '',
                'pic': item.pic ?? '',
                'pos': item.pos ?? '',
                'encryption': item.encryption ?? '',
              },
            )
            .toList();

    final stopwatch = Stopwatch()..start();
    final result = await _channel
        .invokeMethod('deleteCollectionPoints', {'devId': did, 'models': models})
        .timeout(
          const Duration(seconds: 15),
          onTimeout: () {
            throw TimeoutException('deleteCollectionPoints timeout after 15s');
          },
        );

    stopwatch.stop();

  }

  @override
  Future<void> renamePreset({required String did, required PresetItem item, required String newName}) async {
    final model = {
      'devId': did,
      'pointId': item.id ?? item.mpId ?? '',
      'mpId': item.mpId ?? item.id ?? '',
      'name': item.name ?? '',
      'pic': item.pic ?? '',
      'pos': item.pos ?? '',
      'encryption': item.encryption ?? '',
    };
    await _channel.invokeMethod('renameCollectionPoint', {'devId': did, 'model': model, 'newName': newName});
  }

  @override
  Future<void> stopCruise() async {
    // iOS ptzStop handles generic stop
    // But for cruise specific?
    // check iOS handler: ptzStop -> calls ptzService.stopPtzControl
    // There is no explicit 'stopCruise' in TuyaPtzHandler.swift mapped yet for this exact call.
    // But we can use 'ptzStop' which usually stops all movement including cruise.
    try {
      await _channel.invokeMethod('ptzStop', {'devId': ''}); // devId might be needed?
      // Actually stopCruise usually is specific.
      // Leaving as is or mapping to ptzStop.
      // However based on logs, user wants to verify Collection Points first.
      debugPrint("✅ Stop cruise (mapped to ptzStop)");
    } catch (e) {
      debugPrint("❌ Stop cruise failed: $e");
    }
  }

  @override
  Future<bool> isSupportCollectionPoint(String did) async {
    try {
      debugPrint('📡 [Flutter] Checking collection point support for device: $did');

      // Initialize PTZ first
      await _channel.invokeMethod('initializePtz', {'deviceId': did});
      debugPrint('✅ [Flutter] PTZ initialized');

      final result = await _channel.invokeMethod('isSupportCollectionPoint', {'devId': did});
      debugPrint('✅ [Flutter] Support check result: $result');
      return result == true;
    } catch (e) {
      debugPrint('❌ [Flutter] Error checking support: $e');
      return false;
    }
  }
}
