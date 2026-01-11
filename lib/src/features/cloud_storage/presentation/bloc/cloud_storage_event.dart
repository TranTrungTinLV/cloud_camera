import 'package:equatable/equatable.dart';

/// Base class cho tất cả Cloud Storage Events
abstract class CloudStorageEvent extends Equatable {
  const CloudStorageEvent();

  @override
  List<Object?> get props => [];
}

/// Event để mở trang mua Cloud Storage
class OpenPurchasePageEvent extends CloudStorageEvent {
  final String deviceId;
  final int homeId;
  final String language;
  final String categoryCode;

  const OpenPurchasePageEvent({
    required this.deviceId,
    required this.homeId,
    this.language = 'vi', // ✅ Changed default to Vietnamese
    this.categoryCode = 'inspection',
  });

  @override
  List<Object?> get props => [deviceId, homeId, language, categoryCode];
}

/// Event để bắt đầu lắng nghe Cloud Storage events
class StartListeningCloudStorageEventsEvent extends CloudStorageEvent {
  const StartListeningCloudStorageEventsEvent();
}

/// Event để dừng lắng nghe Cloud Storage events
class StopListeningCloudStorageEventsEvent extends CloudStorageEvent {
  const StopListeningCloudStorageEventsEvent();
}
