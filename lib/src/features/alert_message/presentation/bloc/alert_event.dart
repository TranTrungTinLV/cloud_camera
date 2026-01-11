part of 'alert_bloc.dart';

abstract class AlertEvent {}

class LoadAlertDaysEvent extends AlertEvent {
  final int year;
  final int month;
  final String devId;
  LoadAlertDaysEvent({required this.year, required this.month, required this.devId});
}

class LoadAlertListForDayEvent extends AlertEvent {
  final int startTime;
  final List<String>? msgCodes;
  final String devId;
  LoadAlertListForDayEvent({required this.startTime, this.msgCodes, required this.devId});
}

class LoadAlertTypesEvent extends AlertEvent {}

class LoadAllMessagesEvent extends AlertEvent {
  final int offset;
  final int limit;
  LoadAllMessagesEvent({this.offset = 0, this.limit = 30});
}

class LoadMessagesByIdEvent extends AlertEvent {
  final String deviceId;
  final int offset;
  final int limit;
  final int? year;
  final int? month;
  final int? day;
  final int? startTime;
  final int? endTime;

  LoadMessagesByIdEvent({
    required this.deviceId,
    this.offset = 0,
    this.limit = 30,
    this.year,
    this.month,
    this.day,
    this.startTime,
    this.endTime,
  });
}

class LoadMessagesByMsgSrcIdEvent extends AlertEvent {
  final String msgSrcId;
  final int offset;
  final int limit;

  LoadMessagesByMsgSrcIdEvent({
    required this.msgSrcId,
    this.offset = 0,
    this.limit = 100,
  });
}

class AppendNewMessagesByIdEvent extends AlertEvent {
  final String deviceId;
  final String currentTopId;
  final int limit;
  AppendNewMessagesByIdEvent({required this.deviceId, required this.currentTopId, this.limit = 10});
}

class LoadOlderMessagesByIdEvent extends AlertEvent {
  final int offset;
  final int limit;
  final String msgSrcId;
  LoadOlderMessagesByIdEvent({required this.offset, this.limit = 30, required this.msgSrcId});
}

class AppendNewAllMessagesEvent extends AlertEvent {
  final String currentTopId;
  final int limit;
  AppendNewAllMessagesEvent({required this.currentTopId, this.limit = 10});
}

class SetFilterEvent extends AlertEvent {
  final String devId;
  final String? code; // 'all' or specific
  final int? startTime; // null = today
  SetFilterEvent({required this.devId, this.code, this.startTime});
}

class DecryptImageEvent extends AlertEvent {
  final String url;
  DecryptImageEvent(this.url);
}

// ========== MESSAGE MANAGEMENT EVENTS ==========
class MarkMessageAsReadEvent extends AlertEvent {
  final int msgType;
  final String msgSrcId;
  MarkMessageAsReadEvent({required this.msgType, required this.msgSrcId});
}

class DeleteMessageByIdsEvent extends AlertEvent {
  final int msgType;
  final List<String>? ids;
  final List<String>? srcIds;
  DeleteMessageByIdsEvent({required this.msgType, this.ids, this.srcIds});
}

class BulkDeleteMessagesEvent extends AlertEvent {
  final List<String> ids;
  BulkDeleteMessagesEvent({required this.ids});
}
