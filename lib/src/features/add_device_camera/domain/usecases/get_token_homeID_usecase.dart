import '../repositories/wifi_config_repository.dart';

/// UseCase lấy token pairing từ Tuya cloud
class GetTokenHomeIdUseCase {
  final WiFiConfigRepository repository;

  GetTokenHomeIdUseCase(this.repository);

  /// Lấy token pairing từ Tuya cloud với homeId
  /// Sử dụng method có sẵn trong WiFiConfigRepository
  Future<String> call(int homeId) async {
    if (homeId <= 0) {
      throw ArgumentError('HomeId phải lớn hơn 0');
    }

    return await repository.getToken(homeId);
  }
}
