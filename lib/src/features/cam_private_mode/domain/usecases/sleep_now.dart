import 'package:camera_app/src/features/cam_private_mode/domain/entities/sleep_now.dart';
import 'package:camera_app/src/features/cam_private_mode/domain/repositories/sleep_schedule_repository.dart';

class CheckPrivacySupport {
  bool _mockEnabled = false; // trạng thái bật/tắt giả

  Future<PrivacyZone> call(String deviceId) async {
    await Future.delayed(Duration(milliseconds: 300));
    return PrivacyZone(isSupported: true, isEnabled: _mockEnabled);
  }

  void setMockEnabled(bool value) {
    _mockEnabled = value;
  }
}

class TogglePrivacyZone {
  final SleepRepository repository;
  final CheckPrivacySupport checkPrivacySupport; // cần inject thêm

  TogglePrivacyZone(this.repository, this.checkPrivacySupport);

  Future<void> call(String deviceId, bool enable) async {
    await repository.togglePrivacyZone(deviceId, enable);
    checkPrivacySupport.setMockEnabled(enable); // 👉 set giá trị giả
  }
}
