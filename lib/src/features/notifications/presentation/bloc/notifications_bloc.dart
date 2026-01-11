import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/notifications_repository.dart';
import '../../domain/usecases/get_push_status.dart';
import '../../domain/usecases/set_push_status.dart';
import 'notifications_event.dart';
import 'notifications_state.dart';

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final NotificationsRepository _repository;
  final GetPushStatus _getPushStatus;
  final SetPushStatus _setPushStatus;

  NotificationsBloc({required NotificationsRepository repository})
    : _repository = repository,
      _getPushStatus = GetPushStatus(repository),
      _setPushStatus = SetPushStatus(repository),
      super(NotificationsInitial()) {
    on<GetPushStatusRequested>(_onGetPushStatusRequested);
    on<SetPushStatusRequested>(_onSetPushStatusRequested);
    on<GetNotificationSettingsRequested>(_onGetNotificationSettingsRequested);
    
  }

  Future<void> _onGetPushStatusRequested(GetPushStatusRequested event, Emitter<NotificationsState> emit) async {
    emit(NotificationsLoading());
    try {
      final bool isPushEnabled = await _getPushStatus();
      emit(GetPushStatusSuccess(isPushEnabled));
    } catch (e) {
      emit(NotificationsFailure(e.toString()));
    }
  }

  Future<void> _onSetPushStatusRequested(SetPushStatusRequested event, Emitter<NotificationsState> emit) async {
    emit(NotificationsLoading());
    try {
      await _setPushStatus(event.enable);
      emit(SetPushStatusSuccess(event.enable));
    } catch (e) {
      emit(NotificationsFailure(e.toString()));
    }
  }

  Future<void> _onGetNotificationSettingsRequested(
    GetNotificationSettingsRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    emit(NotificationsLoading());
    try {
      final settings = await _repository.getNotificationSettings();
      emit(GetNotificationSettingsSuccess(settings));
    } catch (e) {
      emit(NotificationsFailure(e.toString()));
    }
  }
}
