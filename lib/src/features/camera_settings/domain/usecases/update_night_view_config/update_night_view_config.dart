import 'package:camera_app/src/features/camera_settings/data/models/view_night_model.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/night_view_repository.dart';

class UpdateNightViewConfig {
  final NightViewRepository repo;
  UpdateNightViewConfig(this.repo);

  Future<bool> call(String deviceId, String channelId, ViewNightEntity data) {
    return repo.updateNightView(deviceId, channelId, data);
  }
}
