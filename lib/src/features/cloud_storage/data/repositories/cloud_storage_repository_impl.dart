import 'package:camera_app/src/features/cloud_storage/data/datasources/cloud_storage_datasource.dart';
import 'package:camera_app/src/features/cloud_storage/data/models/cloud_storage_model.dart';
import 'package:camera_app/src/features/cloud_storage/domain/entities/cloud_storage_entity.dart';
import 'package:camera_app/src/features/cloud_storage/domain/repositories/cloud_storage_repository.dart';

/// Implementation của CloudStorageRepository
class CloudStorageRepositoryImpl implements CloudStorageRepository {
  final CloudStorageDataSource dataSource;

  CloudStorageRepositoryImpl(this.dataSource);

  @override
  Future<CloudStorageResultEntity> openPurchasePage({
    required String deviceId,
    required int homeId,
    String language = 'vi', // ✅ Changed default to Vietnamese
    String categoryCode = 'inspection',
  }) async {
    final request = CloudStorageModel(
      deviceId: deviceId,
      homeId: homeId,
      language: language,
      categoryCode: categoryCode,
    );

    final result = await dataSource.openPurchasePage(request);
    return result.toEntity();
  }

  @override
  Stream<CloudStorageEventEntity> get eventStream {
    return dataSource.eventStream.map((model) => model.toEntity());
  }

  @override
  void dispose() {
    dataSource.dispose();
  }
}
