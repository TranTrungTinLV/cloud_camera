import 'package:camera_app/src/features/cloud_storage/domain/entities/cloud_storage_entity.dart';

/// Repository interface cho Cloud Storage
abstract class CloudStorageRepository {
  /// Mở trang mua Cloud Storage
  Future<CloudStorageResultEntity> openPurchasePage({
    required String deviceId,
    required int homeId,
    String language = 'vi', // ✅ Changed default to Vietnamese
    String categoryCode = 'inspection',
  });

  /// Lắng nghe các event từ Cloud Storage
  Stream<CloudStorageEventEntity> get eventStream;

  /// Dispose các resource
  void dispose();
}
