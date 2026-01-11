import 'package:camera_app/src/features/camera_settings/data/models/view_night_model.dart';
import 'package:camera_app/src/features/camera_settings/domain/entities/anti_flicker_entity.dart';

abstract class NightViewRepository {
  Future<ViewNightEntity> getNightView(String deviceId, String channelId);
  Future<bool> updateNightView(String deviceId, String channelId, ViewNightEntity data);
  Future<AntiFlickerEntity> getAntiFlicker(String deviceId);
  Future<void> setAntiFlicker(String deviceId, String frequency);
}
