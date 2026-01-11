import 'package:camera_app/src/features/cloud_storage/domain/entities/cloud_storage_entity.dart';
import 'package:camera_app/src/features/cloud_storage/domain/repositories/cloud_storage_repository.dart';

/// Use Case để lắng nghe các event từ Cloud Storage
class ListenCloudStorageEventsUseCase {
  final CloudStorageRepository repository;

  ListenCloudStorageEventsUseCase(this.repository);

  /// Lấy stream các event từ Cloud Storage
  ///
  /// Returns Stream<CloudStorageEventEntity>
  Stream<CloudStorageEventEntity> call() {
    return repository.eventStream;
  }
}
