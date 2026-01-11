import 'dart:typed_data';

import 'package:camera_app/src/features/alert_message/domain/entities/alert_types_entity.dart';
import 'package:camera_app/src/features/alert_message/domain/entities/message_entity.dart';

abstract class AlertMessageRepository {
  Future<List<String>> queryAlertDays(int year, int month, String devId);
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
