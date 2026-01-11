import 'package:equatable/equatable.dart';

/// Entity đại diện cho thông tin Cloud Storage
class CloudStorageEntity extends Equatable {
  final String deviceId;
  final int homeId;
  final String language;
  final String categoryCode;

  const CloudStorageEntity({
    required this.deviceId,
    required this.homeId,
    this.language = 'vi',
    this.categoryCode = 'inspection',
  });

  @override
  List<Object?> get props => [deviceId, homeId, language, categoryCode];
}

/// Entity đại diện cho kết quả từ Cloud Storage
class CloudStorageResultEntity extends Equatable {
  final bool success;
  final String? message;
  final String? error;

  const CloudStorageResultEntity({required this.success, this.message, this.error});

  @override
  List<Object?> get props => [success, message, error];
}

/// Entity đại diện cho event từ Cloud Storage
class CloudStorageEventEntity extends Equatable {
  final String eventType;
  final String? deviceId;
  final String? message;

  const CloudStorageEventEntity({required this.eventType, this.deviceId, this.message});

  bool get isPurchasePageOpened => eventType == 'purchase_page_opened';
  bool get isError => eventType == 'error';

  @override
  List<Object?> get props => [eventType, deviceId, message];
}
