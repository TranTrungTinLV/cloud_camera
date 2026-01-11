import 'dart:async';

import 'package:camera_app/src/features/cloud_storage/domain/usecases/listen_cloud_storage_events_usecase.dart';
import 'package:camera_app/src/features/cloud_storage/domain/usecases/open_purchase_page_usecase.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cloud_storage_event.dart';
import 'cloud_storage_state.dart';

/// Bloc để quản lý Cloud Storage
class CloudStorageBloc extends Bloc<CloudStorageEvent, CloudStorageState> {
  final OpenPurchasePageUseCase openPurchasePageUseCase;
  final ListenCloudStorageEventsUseCase listenCloudStorageEventsUseCase;

  StreamSubscription? _eventSubscription;

  CloudStorageBloc({required this.openPurchasePageUseCase, required this.listenCloudStorageEventsUseCase})
    : super(CloudStorageInitial()) {
    on<OpenPurchasePageEvent>(_onOpenPurchasePage);
    on<StartListeningCloudStorageEventsEvent>(_onStartListening);
    on<StopListeningCloudStorageEventsEvent>(_onStopListening);
    on<_CloudStorageEventReceivedEvent>(_onEventReceived);
    on<_CloudStorageEventErrorEvent>(_onEventError);
  }

  /// Handler cho internal event received
  void _onEventReceived(_CloudStorageEventReceivedEvent event, Emitter<CloudStorageState> emit) {
    emit(CloudStorageEventReceived(event.event));
  }

  /// Handler cho internal event error
  void _onEventError(_CloudStorageEventErrorEvent event, Emitter<CloudStorageState> emit) {
    emit(CloudStorageEventError(event.error));
  }

  /// Handler cho OpenPurchasePageEvent
  Future<void> _onOpenPurchasePage(OpenPurchasePageEvent event, Emitter<CloudStorageState> emit) async {
    try {
      debugPrint("🛒 Opening purchase page for device: ${event.deviceId}, home: ${event.homeId}");
      debugPrint("🔍 Event parameters:");
      debugPrint("  - deviceId: ${event.deviceId}");
      debugPrint("  - homeId: ${event.homeId}");
      debugPrint("  - language: ${event.language}");
      debugPrint("  - categoryCode: ${event.categoryCode}");
      emit(OpeningPurchasePage());

      final result = await openPurchasePageUseCase(
        deviceId: event.deviceId,
        homeId: event.homeId,
        language: event.language,
        categoryCode: event.categoryCode,
      );

      if (result.success) {
        debugPrint("✅ Purchase page opened successfully");
        emit(PurchasePageOpened(message: result.message));
      } else {
        debugPrint("❌ Failed to open purchase page: ${result.error}");
        emit(PurchasePageError(result.error ?? 'Unknown error'));
      }
    } catch (e) {
      debugPrint("❌ Exception while opening purchase page: $e");
      emit(PurchasePageError('Unexpected error: $e'));
    }
  }

  /// Handler cho StartListeningCloudStorageEventsEvent
  Future<void> _onStartListening(StartListeningCloudStorageEventsEvent event, Emitter<CloudStorageState> emit) async {
    try {
      debugPrint("👂 Started listening to cloud storage events");
      emit(ListeningCloudStorageEvents());

      await _eventSubscription?.cancel();

      _eventSubscription = listenCloudStorageEventsUseCase().listen(
        (cloudEvent) {
          debugPrint("📨 Received cloud storage event: ${cloudEvent.eventType}");
          add(_CloudStorageEventReceivedEvent(cloudEvent));
        },
        onError: (error) {
          debugPrint("❌ Cloud storage event error: $error");
          add(_CloudStorageEventErrorEvent(error.toString()));
        },
      );
    } catch (e) {
      debugPrint("❌ Exception while starting listener: $e");
      emit(CloudStorageEventError('Failed to start listening: $e'));
    }
  }

  /// Handler cho StopListeningCloudStorageEventsEvent
  Future<void> _onStopListening(StopListeningCloudStorageEventsEvent event, Emitter<CloudStorageState> emit) async {
    debugPrint("🛑 Stopped listening to cloud storage events");
    await _eventSubscription?.cancel();
    _eventSubscription = null;
    emit(CloudStorageInitial());
  }

  @override
  Future<void> close() {
    _eventSubscription?.cancel();
    return super.close();
  }
}

// Internal events (không public)
class _CloudStorageEventReceivedEvent extends CloudStorageEvent {
  final dynamic event;
  const _CloudStorageEventReceivedEvent(this.event);
}

class _CloudStorageEventErrorEvent extends CloudStorageEvent {
  final String error;
  const _CloudStorageEventErrorEvent(this.error);
}
