import 'package:camera_app/src/features/camera_settings/data/datasources/night_view_data_source.dart';
import 'package:camera_app/src/features/camera_settings/domain/entities/anti_flicker_entity.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/night_view_repository.dart';

import '../models/view_night_model.dart';

class NightViewRepositoryImpl implements NightViewRepository {
  final NightViewDataSource dataSource;

  NightViewRepositoryImpl(this.dataSource);

  @override
  Future<ViewNightEntity> getNightView(String deviceId, String channelId) async {
    final map = await dataSource.getConfig(deviceId, channelId);
    return ViewNightModel.fromMap(map);
  }

  @override
  Future<bool> updateNightView(String deviceId, String channelId, ViewNightEntity data) async {
    return dataSource.updateConfig(
      deviceId,
      channelId,
      ViewNightModel(
        deviceCode: data.deviceCode,
        enabled: data.enabled,
        title: data.title,
        description: data.description!,
        faceClarityEnabled: data.faceClarityEnabled,
      ).toMap(),
    );
  }

  @override
  Future<AntiFlickerEntity> getAntiFlicker(String deviceId) {
    return dataSource.getAntiFlicker(deviceId);
  }

  @override
  Future<void> setAntiFlicker(String deviceId, String frequency) {
    return dataSource.setAntiFlicker(deviceId, frequency);
  }
}
