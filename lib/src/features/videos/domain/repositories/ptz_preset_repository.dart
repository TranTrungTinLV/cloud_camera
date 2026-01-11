import 'package:camera_app/src/features/videos/domain/entities/preset_item.dart';

abstract class PTZPresetRepository {
  Future<void> setPreset(String did, int channel, String name);
  Future<void> gotoPreset(String did, int channel, PresetItem item);
  Future<List<Map<String, dynamic>>> getPresetList(String did, int channel);
  Future<void> deletePreset(String did, List<PresetItem> items);
  Future<void> renamePreset(String did, PresetItem item, String newName);
  Future<void> stopCruise();
  Future<bool> isSupportCollectionPoint(String did);
}
