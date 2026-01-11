import 'package:camera_app/src/features/cloud_storage/domain/entities/cloud_storage_entity.dart';
import 'package:equatable/equatable.dart';

/// Base class cho tất cả Cloud Storage States
abstract class CloudStorageState extends Equatable {
  const CloudStorageState();

  @override
  List<Object?> get props => [];
}

/// State khởi tạo
class CloudStorageInitial extends CloudStorageState {}

/// State đang mở trang mua Cloud Storage
class OpeningPurchasePage extends CloudStorageState {}

/// State đã mở trang mua Cloud Storage thành công
class PurchasePageOpened extends CloudStorageState {
  final String? message;

  const PurchasePageOpened({this.message});

  @override
  List<Object?> get props => [message];
}

/// State lỗi khi mở trang mua Cloud Storage
class PurchasePageError extends CloudStorageState {
  final String errorMessage;

  const PurchasePageError(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}

/// State đang lắng nghe Cloud Storage events
class ListeningCloudStorageEvents extends CloudStorageState {}

/// State nhận được event từ Cloud Storage
class CloudStorageEventReceived extends CloudStorageState {
  final CloudStorageEventEntity event;

  const CloudStorageEventReceived(this.event);

  @override
  List<Object?> get props => [event];
}

/// State lỗi khi lắng nghe Cloud Storage events
class CloudStorageEventError extends CloudStorageState {
  final String errorMessage;

  const CloudStorageEventError(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}
