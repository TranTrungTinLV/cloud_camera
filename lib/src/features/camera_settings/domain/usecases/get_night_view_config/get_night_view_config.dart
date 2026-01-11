// domain/usecases/get_night_view_config.dart

import 'package:camera_app/src/features/camera_settings/data/models/view_night_model.dart';

import '../../repositories/night_view_repository.dart';

class GetNightViewConfig {
  final NightViewRepository repo;
  GetNightViewConfig(this.repo);

  Future<ViewNightEntity> call(String deviceId, String channelId) {
    return repo.getNightView(deviceId, channelId);
  }
}


