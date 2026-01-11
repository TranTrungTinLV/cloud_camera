/// -------------------------------------------------------------------------
/// 📁 get_contacts_state_use_case.dart
///
/// ✅ Mục đích:
/// Use case để lấy trạng thái contacts từ server
/// -------------------------------------------------------------------------
library;

import '../repositories/device_repository.dart';

class GetContactsStateUseCase {
  final DeviceRepository _deviceRepository;

  GetContactsStateUseCase(this._deviceRepository);

  /// Lấy trạng thái contacts từ server
  Future<Map<String, dynamic>> call({required String sessionToken}) async {
    return await _deviceRepository.getContactsState(sessionToken: sessionToken);
  }
}
