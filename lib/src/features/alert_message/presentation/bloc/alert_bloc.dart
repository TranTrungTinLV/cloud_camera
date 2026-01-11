import 'dart:typed_data';

import 'package:bloc/bloc.dart';
import 'package:camera_app/src/features/alert_message/domain/entities/alert_types_entity.dart';
import 'package:camera_app/src/features/alert_message/domain/entities/message_entity.dart';
import 'package:camera_app/src/features/alert_message/domain/usecases/usecases.dart';
// ignore: unused_import
import 'package:flutter/widgets.dart';

part 'alert_event.dart';
part 'alert_state.dart';

List<TuyaMessage> _dedupeById(Iterable<TuyaMessage> list) {
  final seen = <String>{};
  final out = <TuyaMessage>[];
  for (final m in list) {
    if (seen.add(m.id)) out.add(m);
  }
  return out;
}

class AlertBloc extends Bloc<AlertEvent, AlertState> {
  final GetAlertDaysUseCase getDays;
  final GetAlertListForDayUseCase getAlerts;
  final GetAlertClassificationsUseCase getTypes;
  final GetAllMessagesUseCase getAllMessages;
  final GetMessagesByDeviceIdUseCase getMessagesByDeviceId;
  final GetMessagesByMsgSrcIdUseCase getMessagesByMsgSrcId;
  final GetDecryptedImageUsecase getDecryptedImage;
  final MarkMessageAsReadUseCase markMessageAsRead;
  final DeleteMessageByIdsUseCase deleteMessageByIds;
  final BulkDeleteMessagesUseCase bulkDeleteMessages;
  AlertBloc({
    required this.getDays,
    required this.getAlerts,
    required this.getTypes,
    required this.getAllMessages,
    required this.getMessagesByDeviceId,
    required this.getMessagesByMsgSrcId,
    required this.getDecryptedImage,
    required this.markMessageAsRead,
    required this.deleteMessageByIds,
    required this.bulkDeleteMessages,
  }) : super(AlertInitial()) {
    on<LoadAlertDaysEvent>(_onLoadDays);
    on<LoadAlertListForDayEvent>(_onLoadAlerts);
    on<LoadAlertTypesEvent>(_onLoadTypes);
    on<LoadAllMessagesEvent>(_onLoadAllMessages);
    on<LoadMessagesByIdEvent>(_onLoadMessagesByDeviceId);
    on<LoadMessagesByMsgSrcIdEvent>(_onLoadMessagesByMsgSrcId);
    on<SetFilterEvent>(_onFilterWarning);
    on<DecryptImageEvent>(_onDecryptImage);
    on<AppendNewMessagesByIdEvent>(_onAppendNewMessagesByIdEvent);
    on<AppendNewAllMessagesEvent>(_onAppendNewAllMessagesEvent);
    on<LoadOlderMessagesByIdEvent>(_onLoadOlderMessagesByIdEvent);
    on<MarkMessageAsReadEvent>(_onMarkAsRead);
    on<DeleteMessageByIdsEvent>(_onDeleteByIds);
    on<BulkDeleteMessagesEvent>(_onBulkDelete);
  }

  Future<void> _onLoadDays(LoadAlertDaysEvent e, Emitter<AlertState> emit) async {
    emit(AlertLoading());
    try {
      final days = await getDays(e.year, e.month, e.devId);
      emit(AlertDaysLoaded(days));
    } catch (err) {
      debugPrint("Error loading days: $err");
      emit(AlertError("alert_load_days_error"));
    }
  }

  Future<void> _onLoadAlerts(LoadAlertListForDayEvent e, Emitter<AlertState> emit) async {
    emit(AlertLoading());
    try {
      final alerts = await getAlerts(startTime: e.startTime, msgCodes: e.msgCodes, devId: e.devId);
      final normalized = alerts.map((m) => m.copyWith(isEncryption: true)).toList();
      emit(AlertListLoaded(normalized));
    } catch (err) {
      debugPrint("Error loading alerts: $err");
      emit(AlertError("alert_load_list_error"));
    }
  }

  Future<void> _onLoadTypes(LoadAlertTypesEvent e, Emitter<AlertState> emit) async {
    emit(AlertLoading());
    try {
      final types = await getTypes();
      emit(AlertTypesLoaded(types));
    } catch (err) {
      debugPrint("Error loading alert types: $err");
      emit(AlertError("alert_load_types_error"));
    }
  }

  Future<void> _onLoadAllMessages(LoadAllMessagesEvent e, Emitter<AlertState> emit) async {
    final isFirstPage = (e.offset == 0);
    if (isFirstPage) emit(AlertLoading());
    try {
      final page = await getAllMessages(offset: e.offset, limit: e.limit);
      if (!isFirstPage && state is MessagesLoaded) {
        final cur = (state as MessagesLoaded).messages;
        final merged = _dedupeById([...cur, ...page]);
        emit(MessagesLoaded([...merged]));
      } else {
        emit(MessagesLoaded([...page]));
      }
    } catch (err) {
      debugPrint("Error loading all messages: $err");
      emit(AlertError("alert_load_all_messages_error"));
    }
  }

  Future<void> _onLoadMessagesByDeviceId(LoadMessagesByIdEvent e, Emitter<AlertState> emit) async {
    emit(AlertLoading());
    try {
      final msgs = await getMessagesByDeviceId(offset: e.offset, limit: e.limit);
      emit(MessagesLoaded(msgs));
    } catch (err) {
      debugPrint("Error loading messages by device: $err");
      emit(AlertError("alert_load_messages_error"));
    }
  }

  Future<void> _onLoadMessagesByMsgSrcId(LoadMessagesByMsgSrcIdEvent e, Emitter<AlertState> emit) async {
    emit(AlertLoading());
    try {
      final msgs = await getMessagesByMsgSrcId(offset: e.offset, limit: e.limit, msgSrcId: e.msgSrcId);
      // Set isEncryption: true for all messages since alert images from this API are encrypted
      final normalized = msgs.map((m) => m.copyWith(isEncryption: true)).toList();
      emit(MessagesLoaded(normalized));
    } catch (err) {
      debugPrint("Error loading messages by msgSrcId: $err");
      emit(AlertError("alert_load_messages_by_src_error"));
    }
  }

  Future<void> _onFilterWarning(SetFilterEvent e, Emitter<AlertState> emit) async {
    emit(AlertLoading());
    try {
      List<TuyaMessage> msgs = [];
      if (e.startTime != null) {
        msgs = await getAlerts(
          startTime: e.startTime!,
          msgCodes: (e.code != null && e.code != 'all') ? [e.code!] : ['ipc_motion', 'ipc_human', 'ipc_bang'],
          devId: e.devId,
        );
      } else {
        msgs = await getAllMessages(offset: 0, limit: 30);
      }
      final filtered = (e.code == null || e.code == 'all') ? msgs : msgs.where((m) => m.msgCode == e.code).toList();
      // Set isEncryption: true for all filtered messages since alert images are encrypted
      final normalized = filtered.map((m) => m.copyWith(isEncryption: true)).toList();
      emit(normalized.isEmpty ? NoMessages() : MessagesLoaded(normalized));
      emit(Filtered(selectedCode: e.code ?? 'all', messages: normalized));
    } catch (err) {
      emit(AlertError("alert_filter_messages_error"));
    }
  }

  Future<void> _onDecryptImage(DecryptImageEvent e, Emitter<AlertState> emit) async {
    try {
      final bytes = await getDecryptedImage(e.url);
      if (bytes != null) {
        emit(ImageDecrypted(url: e.url, imageBytes: bytes));
      } else {
        emit(DecryptImageError("alert_decrypt_image_failed"));
      }
    } catch (err) {
      debugPrint("Error decrypting image: $err");
      emit(DecryptImageError("alert_decrypt_image_error"));
    }
  }

  Future<void> _onAppendNewMessagesByIdEvent(AppendNewMessagesByIdEvent e, Emitter<AlertState> emit) async {
    final cur = state;
    if (cur is! MessagesLoaded) return;
    try {
      final latestBatch = await getMessagesByDeviceId(offset: 0, limit: e.limit);
      final idx = latestBatch.indexWhere((x) => x.id == e.currentTopId);
      final newOnes = (idx == -1) ? latestBatch : latestBatch.take(idx).toList();
      if (newOnes.isEmpty) return;
      final merged = [...newOnes, ...cur.messages];
      emit(MessagesLoaded([...merged]));
    } catch (_) {}
  }

  Future<void> _onAppendNewAllMessagesEvent(AppendNewAllMessagesEvent e, Emitter<AlertState> emit) async {
    final cur = state;
    if (cur is! MessagesLoaded || cur.messages.isEmpty) return;
    try {
      final latest = await getAllMessages(offset: 0, limit: e.limit);
      final idx = latest.indexWhere((x) => x.id == e.currentTopId);
      final newOnes = (idx == -1) ? latest : latest.take(idx).toList();
      if (newOnes.isEmpty) return;
      final merged = _dedupeById([...newOnes, ...cur.messages]);
      emit(MessagesLoaded([...merged]));
    } catch (_) {}
  }

  Future<void> _onLoadOlderMessagesByIdEvent(LoadOlderMessagesByIdEvent e, Emitter<AlertState> emit) async {
    final cur = state;
    if (cur is! MessagesLoaded) return;
    try {
      final older = await getMessagesByDeviceId(offset: e.offset, limit: e.limit);
      if (older.isEmpty) return;
      emit(MessagesLoaded([...cur.messages, ...older]));
    } catch (_) {}
  }

  Future<void> _onMarkAsRead(MarkMessageAsReadEvent e, Emitter<AlertState> emit) async {
    try {
      final ok = await markMessageAsRead(e.msgType, e.msgSrcId);
      if (ok) {
        emit(MessageActionSuccess("alert_mark_read_success"));
      } else {
        emit(MessageActionError("alert_mark_read_failed"));
      }
    } catch (err) {
      debugPrint("Error marking as read: $err");
      emit(MessageActionError("alert_mark_read_error"));
    }
  }

  Future<void> _onDeleteByIds(DeleteMessageByIdsEvent e, Emitter<AlertState> emit) async {
    final currentState = state;
    debugPrint("🗑️ DELETE: Start - ids: ${e.ids}, srcIds: ${e.srcIds}");
    emit(AlertLoading());
    try {
      final ok = await deleteMessageByIds(msgType: e.msgType, ids: e.ids, srcIds: e.srcIds);
      debugPrint("🗑️ DELETE: API result = $ok");
      if (ok) {
        if (currentState is MessagesLoaded) {
          final updatedMessages =
              currentState.messages.where((msg) {
                final matchesId = e.ids != null && e.ids!.contains(msg.id);
                final matchesSrcId = e.srcIds != null && e.srcIds!.contains(msg.msgSrcId);
                return !(matchesId || matchesSrcId);
              }).toList();
          debugPrint("🗑️ DELETE: Updated list size: ${currentState.messages.length} -> ${updatedMessages.length}");
          emit(MessagesLoaded(updatedMessages));
        }
        emit(MessageActionSuccess("alert_delete_success"));
      } else {
        debugPrint("🗑️ DELETE: Failed, restoring state");
        if (currentState is MessagesLoaded) {
          emit(MessagesLoaded(currentState.messages));
        }
        emit(MessageActionError("alert_delete_failed"));
      }
    } catch (err) {
      debugPrint("🗑️ DELETE: Exception = $err");
      if (currentState is MessagesLoaded) {
        emit(MessagesLoaded(currentState.messages));
      }
      emit(MessageActionError("alert_delete_error"));
    }
  }

  Future<void> _onBulkDelete(BulkDeleteMessagesEvent e, Emitter<AlertState> emit) async {
    final currentState = state;
    emit(AlertLoading());

    try {
      final ok = await bulkDeleteMessages(e.ids);
      if (ok) {
        if (currentState is MessagesLoaded) {
          final updatedMessages = currentState.messages.where((msg) => !e.ids.contains(msg.id)).toList();
          emit(MessagesLoaded(updatedMessages));
        }
        emit(MessageActionSuccess("alert_bulk_delete_success"));
      } else {
        if (currentState is MessagesLoaded) {
          emit(MessagesLoaded(currentState.messages));
        }
        emit(MessageActionError("alert_bulk_delete_failed"));
      }
    } catch (err) {
      debugPrint("Error bulk deleting: $err");
      if (currentState is MessagesLoaded) {
        emit(MessagesLoaded(currentState.messages));
      }
      emit(MessageActionError("alert_bulk_delete_error"));
    }
  }
}
