import 'package:camera_app/src/features/tuya_camera/data/datasources/tuya_home_datasource.dart';

/// UseCase để lấy homeId hiện tại của user
class GetCurrentHomeIdUseCase {
  final TuyaHomeDataSource homeDataSource;

  GetCurrentHomeIdUseCase(this.homeDataSource);

  /// Lấy homeId hiện tại của user
  ///
  /// Returns [int?] homeId nếu tìm thấy, null nếu không có home nào
  Future<int?> call() async {
    try {
      final homeId = await homeDataSource.getCurrentHomeId();
      return homeId;
    } catch (e) {
      return null;
    }
  }
}
