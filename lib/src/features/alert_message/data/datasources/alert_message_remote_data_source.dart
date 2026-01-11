import 'package:camera_app/src/features/alert_message/domain/entities/alert_types_entity.dart';
import 'package:camera_app/src/features/alert_message/domain/entities/message_entity.dart';
import 'package:flutter/services.dart';

abstract class AlertMessageRemoteDataSource {
  Future<List<String>> queryAlertDays({required int year, required int month, required String devId});
  Future<List<AlertTypeEntity>> getAlertClassifications();
  Future<List<TuyaMessage>> getAlertListForDay({required int startTime, List<String>? msgCodes, required String devId});
  Future<List<TuyaMessage>> getAllMessages({int offset = 0, int limit = 30});
  Future<List<TuyaMessage>> getMessagesByDeviceId({int offset = 0, int limit = 30});
  Future<List<TuyaMessage>> getMessagesByMsgSrcId({int offset = 0, int limit = 100, required String msgSrcId});
  Future<Uint8List?> getDecryptedImage(String url);

  Future<bool> markMessageAsRead(int msgType, String msgSrcId);

  Future<bool> deleteMessageByIds({required int msgType, List<String>? ids, List<String>? srcIds});
  Future<bool> bulkDeleteMessages(List<String> ids);
}

class AlertMessageRemoteDataSourceImpl implements AlertMessageRemoteDataSource {
  static const MethodChannel _channel = MethodChannel('tuya_alert_message');

  @override
  Future<List<String>> queryAlertDays({required int year, required int month, required String devId}) async {
    final result = await _channel.invokeMethod('queryAlertDays', {'year': year, 'month': month, 'devId': devId});

    if (result is List) {
      return result.map((e) => e.toString().padLeft(2, '0')).toList();
    }
    return [];
  }

  @override
  Future<List<AlertTypeEntity>> getAlertClassifications() async {
    final result = await _channel.invokeMethod<List<dynamic>>('getAlertClassifications');
    final raw = result?.cast<Map>() ?? [];

    return raw.map((e) {
      final describe = e['describe']?.toString() ?? 'Unknown';
      final codes = List<String>.from(e['msgCodes'] ?? []);
      return AlertTypeEntity(describe: describe, msgCodes: codes);
    }).toList();
  }

  @override
  Future<List<TuyaMessage>> getAlertListForDay({
    required int startTime,
    List<String>? msgCodes,
    required String devId,
  }) async {
    final result = await _channel.invokeMethod<List<dynamic>>('getAlertListForDay', {
      'startTime': startTime,
      'msgCodes': msgCodes,
      'devId': devId,
    });

    return (result ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .map(TuyaMessage.fromMap)
        .toList();
  }

  @override
  Future<List<TuyaMessage>> getAllMessages({int offset = 0, int limit = 30}) async {
    final res = await _channel.invokeMethod<List<dynamic>>('getAllMessages', {'offset': offset, 'limit': limit});

    return (res ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .map(TuyaMessage.fromMap)
        .toList();
  }

  @override
  Future<List<TuyaMessage>> getMessagesByDeviceId({int offset = 0, int limit = 30}) async {
    final res = await _channel.invokeMethod<List<dynamic>>('getMessagesByDeviceId', {'offset': offset, 'limit': limit});
    return (res ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .map(TuyaMessage.fromMap)
        .toList();
  }

  @override
  Future<List<TuyaMessage>> getMessagesByMsgSrcId({int offset = 0, int limit = 100, required String msgSrcId}) async {
    final res = await _channel.invokeMethod<List<dynamic>>('getMessagesByMsgSrcId', {
      'offset': offset,
      'limit': limit,
      'msgSrcId': msgSrcId,
    });
    return (res ?? const [])
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .map(TuyaMessage.fromMap)
        .toList();
  }

  @override
  Future<Uint8List?> getDecryptedImage(String url) async {
    try {
      final result = await _channel.invokeMethod<Uint8List>('downloadEncryptedImage', {'url': url});
      return result;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<bool> markMessageAsRead(int msgType, String msgSrcId) async {
    final res = await _channel.invokeMethod<bool>('markMessageAsRead', {'msgType': msgType, 'msgSrcId': msgSrcId});
    return res ?? false;
  }

  @override
  Future<bool> deleteMessageByIds({required int msgType, List<String>? ids, List<String>? srcIds}) async {
    final res = await _channel.invokeMethod<bool>('deleteMessageByIds', {
      'msgType': msgType,
      'ids': ids,
      'srcIds': srcIds,
    });
    return res ?? false;
  }

  @override
  Future<bool> bulkDeleteMessages(List<String> ids) async {
    final res = await _channel.invokeMethod<bool>('bulkDeleteMessages', {'ids': ids});
    return res ?? false;
  }
}
