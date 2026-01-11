import 'dart:typed_data';

import 'package:camera_app/src/features/alert_message/data/datasources/alert_message_remote_data_source.dart';
import 'package:camera_app/src/features/alert_message/domain/entities/alert_types_entity.dart';
import 'package:camera_app/src/features/alert_message/domain/entities/message_entity.dart';
import 'package:camera_app/src/features/alert_message/domain/repositories/alert_message_repository.dart';

class AlertMessageRepositoryImpl implements AlertMessageRepository {
  final AlertMessageRemoteDataSource remote;

  AlertMessageRepositoryImpl(this.remote);

  @override
  Future<List<String>> queryAlertDays(int year, int month, String devId) {
    return remote.queryAlertDays(year: year, month: month, devId: devId);
  }

  @override
  Future<List<AlertTypeEntity>> getAlertClassifications() {
    return remote.getAlertClassifications();
  }

  @override
  Future<List<TuyaMessage>> getAlertListForDay({
    required int startTime,
    List<String>? msgCodes,
    required String devId,
  }) {
    return remote.getAlertListForDay(startTime: startTime, msgCodes: msgCodes, devId: devId);
  }

  @override
  Future<List<TuyaMessage>> getAllMessages({int offset = 0, int limit = 30}) {
    return remote.getAllMessages(offset: offset, limit: limit);
  }

  @override
  Future<List<TuyaMessage>> getMessagesByDeviceId({int offset = 0, int limit = 30}) {
    return remote.getMessagesByDeviceId(offset: offset, limit: limit);
  }

  @override
  Future<List<TuyaMessage>> getMessagesByMsgSrcId({int offset = 0, int limit = 100, required String msgSrcId}) {
    return remote.getMessagesByMsgSrcId(offset: offset, limit: limit, msgSrcId: msgSrcId);
  }

  @override
  Future<Uint8List?> getDecryptedImage(String url) {
    return remote.getDecryptedImage(url);
  }

  @override
  Future<bool> markMessageAsRead(int msgType, String msgSrcId) {
    return remote.markMessageAsRead(msgType, msgSrcId);
  }

  @override
  Future<bool> deleteMessageByIds({required int msgType, List<String>? ids, List<String>? srcIds}) {
    return remote.deleteMessageByIds(msgType: msgType, ids: ids, srcIds: srcIds);
  }

  @override
  Future<bool> bulkDeleteMessages(List<String> ids) {
    return remote.bulkDeleteMessages(ids);
  }
}
