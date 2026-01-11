import 'dart:typed_data';

import 'package:camera_app/src/features/alert_message/domain/entities/alert_types_entity.dart';
import 'package:camera_app/src/features/alert_message/domain/entities/message_entity.dart';
import 'package:camera_app/src/features/alert_message/domain/repositories/alert_message_repository.dart';

class GetAlertDaysUseCase {
  final AlertMessageRepository repository;
  GetAlertDaysUseCase(this.repository);
  Future<List<String>> call(int year, int month, String devId) => repository.queryAlertDays(year, month, devId);
}

class GetAlertClassificationsUseCase {
  final AlertMessageRepository repository;
  GetAlertClassificationsUseCase(this.repository);
  Future<List<AlertTypeEntity>> call() => repository.getAlertClassifications();
}

class GetAlertListForDayUseCase {
  final AlertMessageRepository repository;
  GetAlertListForDayUseCase(this.repository);
  Future<List<TuyaMessage>> call({required int startTime, List<String>? msgCodes, required String devId}) =>
      repository.getAlertListForDay(startTime: startTime, msgCodes: msgCodes, devId: devId);
}

class GetAllMessagesUseCase {
  final AlertMessageRepository repo;
  GetAllMessagesUseCase(this.repo);
  Future<List<TuyaMessage>> call({int offset = 0, int limit = 30}) => repo.getAllMessages(offset: offset, limit: limit);
}

class GetMessagesByDeviceIdUseCase {
  final AlertMessageRepository repo;
  GetMessagesByDeviceIdUseCase(this.repo);
  Future<List<TuyaMessage>> call({int offset = 0, int limit = 30}) =>
      repo.getMessagesByDeviceId(offset: offset, limit: limit);
}

class GetMessagesByMsgSrcIdUseCase {
  final AlertMessageRepository repo;
  GetMessagesByMsgSrcIdUseCase(this.repo);
  Future<List<TuyaMessage>> call({int offset = 0, int limit = 100, required String msgSrcId}) =>
      repo.getMessagesByMsgSrcId(offset: offset, limit: limit, msgSrcId: msgSrcId);
}

class GetDecryptedImageUsecase {
  final AlertMessageRepository repository;
  GetDecryptedImageUsecase(this.repository);
  Future<Uint8List?> call(String url) => repository.getDecryptedImage(url);
}


// ========== NEW MESSAGE MANAGEMENT USECASES ==========

class MarkMessageAsReadUseCase {
  final AlertMessageRepository repo;
  MarkMessageAsReadUseCase(this.repo);

  Future<bool> call(int msgType, String msgSrcId) {
    return repo.markMessageAsRead(msgType, msgSrcId);
  }
}

class DeleteMessageByIdsUseCase {
  final AlertMessageRepository repo;
  DeleteMessageByIdsUseCase(this.repo);

  Future<bool> call({required int msgType, List<String>? ids, List<String>? srcIds}) {
    return repo.deleteMessageByIds(msgType: msgType, ids: ids, srcIds: srcIds);
  }
}

class BulkDeleteMessagesUseCase {
  final AlertMessageRepository repo;
  BulkDeleteMessagesUseCase(this.repo);

  Future<bool> call(List<String> ids) {
    return repo.bulkDeleteMessages(ids);
  }
}
