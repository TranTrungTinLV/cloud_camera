import 'package:camera_app/src/features/cloud_storage/domain/entities/cloud_storage_entity.dart';
import 'package:camera_app/src/features/cloud_storage/domain/repositories/cloud_storage_repository.dart';

/// Use Case để mở trang mua Cloud Storage
class OpenPurchasePageUseCase {
  final CloudStorageRepository repository;

  OpenPurchasePageUseCase(this.repository);

  /// Thực thi use case
  ///
  /// Parameters:
  /// - [deviceId]: ID của thiết bị camera
  /// - [homeId]: ID của home hiện tại
  /// - [language]: Ngôn ngữ (mặc định 'vi')
  /// - [categoryCode]: Mã danh mục dịch vụ (mặc định 'inspection')
  ///
  /// Returns [CloudStorageResultEntity] với thông tin kết quả
  Future<CloudStorageResultEntity> call({
    required String deviceId,
    required int homeId,
    String language = 'vi', // ✅ Changed default to Vietnamese
    String categoryCode = 'inspection',
  }) async {
    return await repository.openPurchasePage(
      deviceId: deviceId,
      homeId: homeId,
      language: language,
      categoryCode: categoryCode,
    );
  }
}
